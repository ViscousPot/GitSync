import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/action_run.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_features_sidebar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/actions_page.dart';

String actionStatusLabel(BuildContext context, ActionRunStatus status) => switch (status) {
  ActionRunStatus.success => context.t.actionFilterSuccess,
  ActionRunStatus.failure => context.t.actionFilterFailed,
  ActionRunStatus.pending => context.t.actionPending,
  ActionRunStatus.cancelled => context.t.actionCancelled,
  ActionRunStatus.skipped => context.t.actionSkipped,
  ActionRunStatus.inProgress => context.t.actionRunning,
};

Color actionStatusColour(BuildContext context, ActionRunStatus status) => switch (status) {
  ActionRunStatus.success => context.colours.tertiaryPositive,
  ActionRunStatus.failure => context.colours.tertiaryNegative,
  ActionRunStatus.pending => context.colours.secondaryLight,
  ActionRunStatus.cancelled => context.colours.secondaryLight,
  ActionRunStatus.skipped => context.colours.secondaryLight,
  ActionRunStatus.inProgress => context.colours.tertiaryWarning,
};

FaIconData actionStatusIcon(ActionRunStatus status) => switch (status) {
  ActionRunStatus.success => FontAwesomeIcons.solidCircleCheck,
  ActionRunStatus.failure => FontAwesomeIcons.solidCircleXmark,
  ActionRunStatus.pending => FontAwesomeIcons.solidCircle,
  ActionRunStatus.cancelled => FontAwesomeIcons.solidCircleStop,
  ActionRunStatus.skipped => FontAwesomeIcons.circleMinus,
  ActionRunStatus.inProgress => FontAwesomeIcons.circleNotch,
};

ActionRunStatus actionStatusFromStrings(String? status, String? conclusion) => switch (conclusion) {
  'success' => ActionRunStatus.success,
  'failure' => ActionRunStatus.failure,
  'cancelled' => ActionRunStatus.cancelled,
  'skipped' => ActionRunStatus.skipped,
  _ => status == 'in_progress' ? ActionRunStatus.inProgress : ActionRunStatus.pending,
};

String? formatActionDuration(Duration? duration) {
  if (duration == null) return null;
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;
  if (hours > 0) return '${hours}h ${minutes}m';
  if (minutes > 0) return '${minutes}m ${seconds}s';
  return '${seconds}s';
}

class ActionRunDetailPage extends ConsumerStatefulWidget {
  const ActionRunDetailPage({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    required this.run,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final ActionRun run;

  @override
  ConsumerState<ActionRunDetailPage> createState() => _ActionRunDetailPageState();
}

class _ActionRunDetailPageState extends ConsumerState<ActionRunDetailPage> {
  ActionRunDetail? _detail;
  bool _loading = true;
  bool _error = false;
  bool _busy = false;
  final Set<int> _expandedJobs = {};
  final Map<int, String?> _logs = {};
  final Set<int> _loadingLogs = {};
  late ActionRun _run;

  @override
  void initState() {
    super.initState();
    _run = widget.run;
    _fetchDetail();
  }

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  Future<void> _fetchDetail({bool silent = false}) async {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = false;
      });
    }
    final detail = await manager.getActionRunDetail(widget.accessToken, owner, repo, _run.id);
    if (!mounted) return;
    setState(() {
      _detail = detail;
      _loading = false;
      _error = detail == null;
      if (detail != null && _expandedJobs.isEmpty && detail.jobs.isNotEmpty) {
        final activeIndex = detail.jobs.indexWhere((j) => j.status != 'completed');
        _expandedJobs.add(activeIndex >= 0 ? activeIndex : 0);
      }
    });
    if (detail != null) {
      for (final job in detail.jobs) {
        if (job.status != 'completed') _loadLogs(job.id);
      }
    }
  }

  Future<void> _loadLogs(int jobId) async {
    if (_logs.containsKey(jobId) || _loadingLogs.contains(jobId)) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) return;
    _loadingLogs.add(jobId);
    final logs = await manager.getActionJobLogs(widget.accessToken, owner, repo, jobId);
    if (!mounted) return;
    setState(() {
      _loadingLogs.remove(jobId);
      _logs[jobId] = logs;
    });
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _cancelRun() async {
    if (_busy) return;
    setState(() => _busy = true);
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) return;
    final (ok, error) = await manager.cancelActionRun(widget.accessToken, owner, repo, _run.id);
    if (!mounted) return;
    setState(() => _busy = false);
    Fluttertoast.showToast(
      msg: ok
          ? context.t.actionCancelSuccess
          : (error != null && error.isNotEmpty ? '${context.t.actionCancelFailed}: $error' : context.t.actionCancelFailed),
      toastLength: ok ? Toast.LENGTH_SHORT : Toast.LENGTH_LONG,
      gravity: null,
    );
    if (ok) {
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.actions, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    }
  }

  Future<void> _rerunRun({required bool failedOnly}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) return;
    final (ok, error) = await manager.rerunActionRun(widget.accessToken, owner, repo, _run.id, failedOnly: failedOnly);
    if (!mounted) return;
    setState(() => _busy = false);
    Fluttertoast.showToast(
      msg: ok
          ? context.t.actionRerunSuccess
          : (error != null && error.isNotEmpty ? '${context.t.actionRerunFailed}: $error' : context.t.actionRerunFailed),
      toastLength: ok ? Toast.LENGTH_SHORT : Toast.LENGTH_LONG,
      gravity: null,
    );
    if (ok) {
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.actions, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    }
  }

  Widget _infoRow(BuildContext context, String label, Widget value) => Padding(
    padding: EdgeInsets.symmetric(vertical: spaceXXS),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 92,
          child: Text(
            label.toUpperCase(),
            style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: value),
        ),
      ],
    ),
  );

  Widget _jobCard(BuildContext context, ActionJob job) {
    final open = _expandedJobs.contains(job.id);
    final status = actionStatusFromStrings(job.status, job.conclusion);
    final colour = actionStatusColour(context, status);
    final duration = formatActionDuration(job.startedAt != null && job.completedAt != null ? job.completedAt!.difference(job.startedAt!) : null);
    final logs = _logs[job.id];
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXS),
      child: Material(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  if (open) {
                    _expandedJobs.remove(job.id);
                  } else {
                    _expandedJobs.add(job.id);
                  }
                });
                if (!open && job.status != 'completed') _loadLogs(job.id);
              },
              child: Padding(
                padding: EdgeInsets.all(spaceSM),
                child: Row(
                  children: [
                    FaIcon(actionStatusIcon(status), size: textMD, color: colour),
                    SizedBox(width: spaceSM),
                    Expanded(
                      child: Text(
                        job.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w900),
                      ),
                    ),
                    if (duration != null)
                      Text(
                        duration,
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                      ),
                    SizedBox(width: spaceXS),
                    FaIcon(open ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.tertiaryLight),
                  ],
                ),
              ),
            ),
            if (open)
              Padding(
                padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final step in job.steps) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: spaceXXXS),
                        child: Row(
                          children: [
                            SizedBox(width: textMD + spaceSM),
                            Builder(
                              builder: (context) {
                                final stepStatus = actionStatusFromStrings(step.status, step.conclusion);
                                return FaIcon(actionStatusIcon(stepStatus), size: textSM, color: actionStatusColour(context, stepStatus));
                              },
                            ),
                            SizedBox(width: spaceXS),
                            Expanded(
                              child: Text(
                                step.name,
                                style: TextStyle(
                                  color: step.status == 'queued' ? context.colours.tertiaryLight : context.colours.primaryLight,
                                  fontSize: textSM,
                                ),
                              ),
                            ),
                            if (step.startedAt != null && step.completedAt != null)
                              Text(
                                formatActionDuration(step.completedAt!.difference(step.startedAt!)) ?? '',
                                style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS),
                              ),
                          ],
                        ),
                      ),
                      if (step.status == 'in_progress' && logs != null && logs.trim().isNotEmpty)
                        Container(
                          margin: EdgeInsets.only(left: textMD + spaceSM, top: spaceXXXS, bottom: spaceXXXS),
                          padding: EdgeInsets.all(spaceXS),
                          decoration: BoxDecoration(color: context.colours.primaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                          child: Builder(
                            builder: (context) {
                              final lines = logs.trimRight().split('\n');
                              final visible = lines.length > 30 ? lines.sublist(lines.length - 30) : lines;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < visible.length; i++)
                                    Text(
                                      '${lines.length - visible.length + i + 1}  ${visible[i]}',
                                      style: TextStyle(fontFamily: 'RobotoMono', fontSize: textXXS, color: context.colours.secondaryLight),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context, ActionRun run) {
    final running = run.status == ActionRunStatus.inProgress || run.status == ActionRunStatus.pending;
    Widget button(String label, FaIconData icon, Color bg, Color fg, VoidCallback? onPressed) => Expanded(
      child: TextButton.icon(
        onPressed: _busy ? null : onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(bg),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceXS)),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        icon: FaIcon(icon, size: textSM, color: fg),
        label: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: fg, fontSize: textSM, fontWeight: FontWeight.w900),
        ),
      ),
    );
    return Container(
      padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceSM),
      decoration: BoxDecoration(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.vertical(top: cornerRadiusLG),
      ),
      child: Row(
        children: running
            ? [button(context.t.actionCancelRun, FontAwesomeIcons.ban, context.colours.secondaryNegative, context.colours.primaryLight, _cancelRun)]
            : [
                button(
                  context.t.actionRerunFailedLabel,
                  FontAwesomeIcons.arrowRotateRight,
                  context.colours.tertiaryDark,
                  context.colours.primaryLight,
                  () => _rerunRun(failedOnly: true),
                ),
                SizedBox(width: spaceXS),
                button(
                  context.t.actionRerunAll,
                  FontAwesomeIcons.arrowsRotate,
                  context.colours.tertiaryDark,
                  context.colours.primaryLight,
                  () => _rerunRun(failedOnly: false),
                ),
              ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.orientationOf(context) != Orientation.landscape) {
      return Scaffold(backgroundColor: context.colours.primaryDark, appBar: _buildAppBar(context), body: _buildBody(context));
    }
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: _buildAppBar(context),
      body: oauthFeatureSplitBody(
        context: context,
        sidebar: ActionsList(
          gitProvider: widget.gitProvider,
          remoteWebUrl: widget.remoteWebUrl,
          accessToken: widget.accessToken,
          githubAppOauth: widget.githubAppOauth,
          embedded: true,
          selectedRunId: _run.id,
          onSelect: (run) {
            setState(() {
              _run = run;
              _detail = null;
              _loading = true;
              _error = false;
              _expandedJobs.clear();
              _logs.clear();
              _loadingLogs.clear();
            });
            _fetchDetail();
          },
        ),
        body: _buildBody(context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final detail = _detail;
    final run = detail?.run ?? _run;
    return AppBar(
      backgroundColor: context.colours.primaryDark,
      surfaceTintColor: Colors.transparent,
      leading: oauthBackButton(context),
      title: Text(
        sprintf(context.t.actionRunTitle, [run.number]),
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
      ),
      actions: [
        IconButton(
          tooltip: context.t.openInBrowser,
          onPressed: () => _openUrl(run.url),
          icon: FaIcon(FontAwesomeIcons.arrowUpRightFromSquare, size: textMD, color: context.colours.secondaryLight),
        ),
        IconButton(
          tooltip: context.t.retry,
          onPressed: _fetchDetail,
          icon: FaIcon(FontAwesomeIcons.arrowsRotate, size: textMD, color: context.colours.secondaryLight),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    final detail = _detail;
    final run = detail?.run ?? _run;
    return SafeArea(
      top: false,
      child: _loading
          ? Center(
              child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
            )
          : (_error || detail == null)
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.t.actionsNotFound.toUpperCase(),
                    style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG),
                  ),
                  SizedBox(height: spaceSM),
                  TextButton(
                    onPressed: _fetchDetail,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Text(
                      context.t.retry.toUpperCase(),
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(left: spaceMD, right: spaceMD, bottom: spaceLG),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OAuthStatusPill(
                          label: actionStatusLabel(context, run.status),
                          icon: actionStatusIcon(run.status),
                          colour: actionStatusColour(context, run.status),
                        ),
                      ),
                      SizedBox(height: spaceXS),
                      Text(
                        run.name,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceXXS),
                      Wrap(
                        spacing: spaceXS,
                        runSpacing: spaceXXXS,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (run.branch != null && run.branch!.isNotEmpty) UiPill(run.branch!, icon: FontAwesomeIcons.codeBranch),
                          if (run.headSha != null && run.headSha!.isNotEmpty)
                            UiPill(run.headSha!.length >= 7 ? run.headSha!.substring(0, 7) : run.headSha!),
                        ],
                      ),
                      SizedBox(height: spaceXXXS),
                      Text(
                        sprintf(context.t.actionRunMeta, [run.event, run.authorUsername, prRelativeTime(run.createdAt)]),
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceSM),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
                        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
                        child: Column(
                          children: [
                            if (formatActionDuration(run.duration) != null)
                              _infoRow(
                                context,
                                context.t.actionDuration,
                                Text(
                                  formatActionDuration(run.duration)!,
                                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
                                ),
                              ),
                            _infoRow(
                              context,
                              context.t.jobs,
                              Text(
                                sprintf(context.t.actionJobsComplete, [detail.jobs.where((j) => j.status == 'completed').length, detail.jobs.length]),
                                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
                              ),
                            ),
                            if (run.workflowPath != null && run.workflowPath!.isNotEmpty)
                              _infoRow(
                                context,
                                context.t.actionWorkflow,
                                Text(
                                  run.workflowPath!,
                                  style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textSM),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: spaceMD),
                      Text(
                        context.t.jobs.toUpperCase(),
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: spaceXS),
                      for (final job in detail.jobs) _jobCard(context, job),
                    ],
                  ),
                ),
                _bottomBar(context, run),
              ],
            ),
    );
  }
}

Route createActionRunDetailPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
  required ActionRun run,
  bool instant = false,
}) {
  return oauthFeaturePageRoute(
    settings: const RouteSettings(name: "action_run_detail_page"),
    pageBuilder: (context) => ActionRunDetailPage(gitProvider: gitProvider, remoteWebUrl: remoteWebUrl, accessToken: accessToken, githubAppOauth: githubAppOauth, run: run),
    instant: instant,
  );
}
