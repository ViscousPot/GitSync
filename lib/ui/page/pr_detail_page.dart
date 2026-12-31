import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/reactions.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/issue_detail.dart';
import 'package:GitSync/type/pr_detail.dart';
import 'package:GitSync/type/pull_request.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/ui/component/item_commit.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_features_sidebar.dart';
import 'package:GitSync/ui/component/post_footer_indicator.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/page/oauth_features_page.dart';

class PrDetailPage extends ConsumerStatefulWidget {
  const PrDetailPage({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    required this.prNumber,
    required this.prTitle,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final int prNumber;
  final String prTitle;

  @override
  ConsumerState<PrDetailPage> createState() => _PrDetailPageState();
}

class _PrDetailPageState extends ConsumerState<PrDetailPage> {
  PrDetail? _detail;
  bool _loading = true;
  bool _error = false;
  int _tab = 0;
  final Set<int> _expandedFiles = {};
  final ScrollController _scrollController = ScrollController();
  bool _fetchingRemoteCommits = false;
  bool _remoteFetchAttempted = false;
  int _currentNumber = 0;

  @override
  void initState() {
    super.initState();
    _currentNumber = widget.prNumber;
    _fetchDetail();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
    final detail = await manager.getPrDetail(widget.accessToken, owner, repo, _currentNumber);
    if (!mounted) return;
    setState(() {
      _detail = detail;
      _loading = false;
      _error = detail == null;
      if (detail != null && _expandedFiles.isEmpty && detail.changedFiles.isNotEmpty) {
        _expandedFiles.add(0);
      }
    });
  }

  Future<void> _ensureRemoteCommits({bool force = false}) async {
    if (_fetchingRemoteCommits || (_remoteFetchAttempted && !force)) return;
    _remoteFetchAttempted = true;
    _fetchingRemoteCommits = true;
    try {
      await GitManager.fetchRemote();
    } catch (_) {
    } finally {
      _fetchingRemoteCommits = false;
    }
  }

  void _selectTab(int index) {
    setState(() => _tab = index);
    if (index == 1) unawaited(_ensureRemoteCommits());
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<bool> _submitComment(String rawBody) async {
    final t = context.t;
    final body = rawBody.trim();
    if (body.isEmpty) return false;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) return false;
    final footer = ref.read(postFooterProvider).valueOrNull ?? '';
    final bodyWithFooter = footer.trim().isEmpty ? body : '$body\n$footer';
    final comment = await manager.addIssueComment(widget.accessToken, owner, repo, _currentNumber, bodyWithFooter);
    if (!mounted) return false;
    if (comment == null) {
      Fluttertoast.showToast(msg: t.prCommentFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
      return false;
    }
    setState(() {
      final newItem = PrTimelineItem(type: PrTimelineItemType.comment, comment: comment, createdAt: comment.createdAt);
      _detail = _detail?.copyWith(timelineItems: [..._detail!.timelineItems, newItem]);
    });
    OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.pullRequests, widget.remoteWebUrl);
    Fluttertoast.showToast(msg: t.prCommentAdded, toastLength: Toast.LENGTH_SHORT, gravity: null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: animMedium, curve: Curves.easeOut);
      }
    });
    return true;
  }

  Future<void> _openCommentComposer() async {
    final detail = _detail;
    if (detail == null) return;
    await showUiSheet<void>(
      context,
      builder: (_) => _CommentComposerSheet(onSubmit: _submitComment, onAiDraft: _commentAiDraft),
    );
  }

  Future<String?> _commentAiDraft() async {
    final detail = _detail;
    if (detail == null) return null;
    final labels = detail.labels.map((l) => l.name).join(', ');
    final recentComments = detail.timelineItems.where((item) => item.type == PrTimelineItemType.comment && item.comment != null).toList();
    final lastComments = recentComments.length > 5 ? recentComments.sublist(recentComments.length - 5) : recentComments;
    final commentText = lastComments.map((item) => '@${item.comment!.authorUsername}: ${item.comment!.body}').join('\n');
    final patchText = StringBuffer();
    for (final file in detail.changedFiles) {
      if (patchText.length > 3000) break;
      patchText.writeln(file.filename);
      if (file.patch != null) {
        final remaining = 3000 - patchText.length;
        patchText.writeln(file.patch!.length > remaining ? file.patch!.substring(0, remaining) : file.patch);
      }
    }
    final prompt =
        'PR: ${detail.title} [${detail.state.name}]\n'
        '${detail.headBranch} → ${detail.baseBranch}\n'
        '+${detail.additions}/-${detail.deletions} across ${detail.changedFileCount} files\n'
        'Labels: $labels\n\n'
        'Changed files:\n$patchText\n\n'
        'Body:\n${detail.body}\n\n'
        'Recent comments:\n$commentText';
    final result = await aiComplete(systemPrompt: "Draft a helpful comment for this pull request. Be concise and relevant.", userPrompt: prompt);
    return result?.trim();
  }

  Future<void> _toggleReaction(String targetId, String reaction, bool isComment, bool hasReacted) async {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) return;
    final success = hasReacted
        ? await manager.removeReaction(widget.accessToken, owner, repo, _currentNumber, targetId, reaction, isComment)
        : await manager.addReaction(widget.accessToken, owner, repo, _currentNumber, targetId, reaction, isComment);
    if (!mounted) return;
    if (success) {
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(msg: context.t.prReactionFailed, toastLength: Toast.LENGTH_SHORT, gravity: null);
    }
  }

  Future<void> _showAddReactionSheet(String targetId, bool isComment) async {
    final reaction = await showUiSheet<String>(
      context,
      builder: (sheetContext) => UiSheetFrame(
        title: sheetContext.t.issueAddReaction,
        child: Wrap(
          spacing: spaceSM,
          runSpacing: spaceSM,
          children: standardReactions.entries
              .map(
                (entry) => TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(entry.key),
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(sheetContext.colours.secondaryDark),
                    padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
                    minimumSize: WidgetStatePropertyAll(Size.zero),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                  ),
                  child: Text(entry.value, style: TextStyle(fontSize: textXL)),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (reaction == null || !mounted) return;
    await _toggleReaction(targetId, reaction, isComment, false);
  }

  Future<void> _setDraftState(bool draft) async {
    final detail = _detail;
    final manager = _manager;
    if (detail == null || manager == null) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final ok = await manager.updatePrDraftState(widget.accessToken, owner, repo, detail.id, draft);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: draft ? context.t.prDraftSuccess : context.t.prReadySuccess, toastLength: Toast.LENGTH_SHORT, gravity: null);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.pullRequests, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(msg: context.t.prDraftFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Future<void> _setClosed(bool close) async {
    final detail = _detail;
    final manager = _manager;
    if (detail == null || manager == null) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final ok = await manager.updatePrState(widget.accessToken, owner, repo, _currentNumber, detail.id, close);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: close ? context.t.prClosedSuccess : context.t.prReopenedSuccess, toastLength: Toast.LENGTH_SHORT, gravity: null);
      if (close && detail.state == PrState.open) {
        ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.pullRequests, -1);
      } else if (!close && detail.state == PrState.closed) {
        ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.pullRequests, 1);
      }
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.pullRequests, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(msg: context.t.prUpdateFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Future<void> _editPullRequest() async {
    final detail = _detail;
    final manager = _manager;
    if (detail == null || manager == null) return;
    final result = await showUiSheet<_PrEditValues>(
      context,
      builder: (_) => _EditPrSheet(title: detail.title, body: detail.body),
    );
    if (result == null || !mounted) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final ok = await manager.updatePullRequest(widget.accessToken, owner, repo, _currentNumber, title: result.title, body: result.body);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: context.t.prUpdated, toastLength: Toast.LENGTH_SHORT, gravity: null);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.pullRequests, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(msg: context.t.prUpdateFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Future<void> _mergePullRequest() async {
    final detail = _detail;
    final manager = _manager;
    if (detail == null || manager == null) return;
    final method = await showUiSheet<String>(
      context,
      builder: (_) => _MergeSheet(detail: detail, prNumber: _currentNumber),
    );
    if (method == null || !mounted) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final (ok, error) = await manager.mergePullRequest(widget.accessToken, owner, repo, _currentNumber, method: method);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: context.t.prMergedSuccess, toastLength: Toast.LENGTH_SHORT, gravity: null);
      if (detail.state == PrState.open) {
        ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.pullRequests, -1);
      }
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.pullRequests, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(
        msg: error != null && error.isNotEmpty ? '${context.t.prMergeFailed}: $error' : context.t.prMergeFailed,
        toastLength: Toast.LENGTH_LONG,
        gravity: null,
      );
    }
  }

  Future<void> _submitReview(String event) async {
    final detail = _detail;
    final manager = _manager;
    if (detail == null || manager == null) return;
    final body = await showUiSheet<String>(context, builder: (_) => _ReviewSheet(event: event));
    if (body == null || !mounted) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final (ok, error) = await manager.submitPrReview(widget.accessToken, owner, repo, _currentNumber, event, body: body);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: context.t.prReviewSuccess, toastLength: Toast.LENGTH_SHORT, gravity: null);
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(
        msg: error != null && error.isNotEmpty ? '${context.t.prReviewFailed}: $error' : context.t.prReviewFailed,
        toastLength: Toast.LENGTH_LONG,
        gravity: null,
      );
    }
  }

  void _onAction(String action) {
    switch (action) {
      case 'open':
        _openUrl(widget.gitProvider.pullRequestUrl(widget.remoteWebUrl, _currentNumber));
      case 'edit':
        _editPullRequest();
      case 'close':
        _setClosed(true);
      case 'reopen':
        _setClosed(false);
      case 'draft':
        _setDraftState(true);
      case 'ready':
        _setDraftState(false);
      case 'approve':
        _submitReview('APPROVE');
      case 'request_changes':
        _submitReview('REQUEST_CHANGES');
      case 'refresh':
        _fetchDetail();
    }
  }

  PopupMenuItem<String> _menuItem(BuildContext context, String value, FaIconData icon, String label, {Color? colour}) => PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        FaIcon(icon, size: textSM, color: colour ?? context.colours.primaryLight),
        SizedBox(width: spaceSM),
        Text(
          label,
          style: TextStyle(color: colour ?? context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );

  Widget _appBarActions(BuildContext context) {
    final detail = _detail;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.t.openInBrowser,
          onPressed: () => _openUrl(widget.gitProvider.pullRequestUrl(widget.remoteWebUrl, _currentNumber)),
          icon: FaIcon(FontAwesomeIcons.arrowUpRightFromSquare, size: textMD, color: context.colours.secondaryLight),
        ),
        PopupMenuButton<String>(
          color: context.colours.secondaryDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
          position: PopupMenuPosition.under,
          icon: FaIcon(FontAwesomeIcons.ellipsisVertical, size: textMD, color: context.colours.secondaryLight),
          onSelected: _onAction,
          itemBuilder: (context) => [
            _menuItem(context, 'open', FontAwesomeIcons.arrowUpRightFromSquare, context.t.openInBrowser),
            if (detail != null) ...[
              _menuItem(context, 'edit', FontAwesomeIcons.pen, context.t.prEdit),
              if (detail.state == PrState.open) ...[
                if (detail.isDraft)
                  _menuItem(context, 'ready', FontAwesomeIcons.solidCircleCheck, context.t.prReadyForReview)
                else
                  _menuItem(context, 'draft', FontAwesomeIcons.codePullRequest, context.t.prConvertToDraft),
                _menuItem(context, 'approve', FontAwesomeIcons.userCheck, context.t.prApprove),
                _menuItem(context, 'request_changes', FontAwesomeIcons.commentSlash, context.t.prRequestChanges),
                _menuItem(context, 'close', FontAwesomeIcons.solidCircleXmark, context.t.prClose, colour: context.colours.tertiaryNegative),
              ] else if (detail.state == PrState.closed)
                _menuItem(context, 'reopen', FontAwesomeIcons.arrowRotateLeft, context.t.prReopen),
            ],
            _menuItem(context, 'refresh', FontAwesomeIcons.arrowsRotate, context.t.retry),
          ],
        ),
      ],
    );
  }

  List<Widget> _summaryStats(BuildContext context, PrDetail detail) {
    final totalChecks = detail.checkRuns.length;
    final passedChecks = detail.checkRuns.where((c) => c.conclusion == 'success').length;
    final checkColor = switch (detail.overallCheckStatus) {
      CheckStatus.success => context.colours.tertiaryPositive,
      CheckStatus.failure => context.colours.tertiaryNegative,
      CheckStatus.pending => context.colours.tertiaryWarning,
      CheckStatus.none => context.colours.secondaryLight,
    };
    final checkIcon = switch (detail.overallCheckStatus) {
      CheckStatus.success => FontAwesomeIcons.solidCircleCheck,
      CheckStatus.failure => FontAwesomeIcons.solidCircleXmark,
      CheckStatus.pending => FontAwesomeIcons.solidClock,
      CheckStatus.none => FontAwesomeIcons.circleMinus,
    };
    final checkLabel = totalChecks == 0 ? context.t.prChecksNotFound : sprintf(context.t.prChecksCount, [passedChecks, totalChecks]);

    final (reviewColor, reviewIcon, reviewLabel) = switch (detail.reviewDecision) {
      PrReviewDecision.approved => (context.colours.tertiaryPositive, FontAwesomeIcons.userCheck, context.t.prApproved),
      PrReviewDecision.changesRequested => (context.colours.tertiaryNegative, FontAwesomeIcons.userXmark, context.t.prChangesRequested),
      PrReviewDecision.reviewRequired => (context.colours.tertiaryWarning, FontAwesomeIcons.userClock, context.t.prReviewRequired),
      PrReviewDecision.none => (context.colours.secondaryLight, FontAwesomeIcons.users, context.t.prNoReviews),
    };

    final (mergeColor, mergeIcon, mergeLabel) = detail.state == PrState.merged
        ? (context.colours.tertiaryInfo, FontAwesomeIcons.codeMerge, context.t.prMerged)
        : switch (detail.mergeable) {
            PrMergeable.mergeable => (context.colours.tertiaryPositive, FontAwesomeIcons.codeMerge, context.t.prNoConflicts),
            PrMergeable.conflicting => (context.colours.tertiaryNegative, FontAwesomeIcons.triangleExclamation, context.t.prHasConflicts),
            PrMergeable.unknown => (context.colours.secondaryLight, FontAwesomeIcons.codeMerge, context.t.prUnknown),
          };

    Widget stat(FaIconData icon, Color colour, String label) => Expanded(
      child: Column(
        children: [
          FaIcon(icon, size: textMD, color: colour),
          SizedBox(height: spaceXXXS),
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );

    return [
      Container(
        padding: EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceXS),
        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
        child: Row(
          children: [stat(checkIcon, checkColor, checkLabel), stat(reviewIcon, reviewColor, reviewLabel), stat(mergeIcon, mergeColor, mergeLabel)],
        ),
      ),
    ];
  }

  Widget _segmentedTabs(BuildContext context, PrDetail detail) {
    final items = [
      (0, FontAwesomeIcons.solidComments, '${context.t.prChat} ${detail.timelineItems.where((i) => i.type == PrTimelineItemType.comment).length}'),
      (1, FontAwesomeIcons.codeCommit, '${context.t.prCommits} ${detail.commits.length}'),
      (2, FontAwesomeIcons.listCheck, '${context.t.prChecks} ${detail.checkRuns.length}'),
      (3, FontAwesomeIcons.solidFileLines, '${context.t.tabFiles} ${detail.changedFileCount}'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: EdgeInsets.all(spaceXXXXS),
        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, icon, label) in items)
              TextButton(
                onPressed: () => _selectTab(index),
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(_tab == index ? context.colours.tertiaryDark : Colors.transparent),
                  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
                  minimumSize: WidgetStatePropertyAll(Size.zero),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(icon, size: textSM, color: _tab == index ? context.colours.primaryLight : context.colours.tertiaryLight),
                    SizedBox(width: spaceXXS),
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        color: _tab == index ? context.colours.primaryLight : context.colours.tertiaryLight,
                        fontSize: textXXS,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context, String name, {double size = 24}) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: context.colours.tertiaryDark, shape: BoxShape.circle),
    child: Text(
      name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
      style: TextStyle(color: context.colours.primaryLight, fontSize: size * 0.45, fontWeight: FontWeight.w900),
    ),
  );

  Widget _reactionPill(BuildContext context, String emoji, int count, bool active, VoidCallback? onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS),
      decoration: BoxDecoration(
        color: active ? context.colours.secondaryInfo.withAlpha(60) : context.colours.tertiaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMax),
        border: Border.all(color: active ? context.colours.tertiaryInfo : Colors.transparent, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: TextStyle(fontSize: textXS)),
          SizedBox(width: spaceXXXS),
          Text(
            '$count',
            style: TextStyle(color: context.colours.primaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    ),
  );

  Widget _reactionsRow(BuildContext context, List<IssueReaction> reactions, String targetId, bool isComment) {
    final canReact = _detail?.canComment == true;
    return Wrap(
      spacing: spaceXXXS,
      runSpacing: spaceXXXS,
      children: [
        for (final reaction in reactions)
          _reactionPill(
            context,
            standardReactions[reaction.content] ?? reaction.content,
            reaction.count,
            reaction.viewerHasReacted,
            canReact ? () => _toggleReaction(targetId, reaction.content, isComment, reaction.viewerHasReacted) : null,
          ),
        if (canReact)
          GestureDetector(
            onTap: () => _showAddReactionSheet(targetId, isComment),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
              decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
              child: FaIcon(FontAwesomeIcons.faceSmile, size: textSM, color: context.colours.secondaryLight),
            ),
          ),
      ],
    );
  }

  Widget _commentCard(BuildContext context, IssueComment comment, {bool isDescription = false}) {
    return Container(
      margin: EdgeInsets.only(bottom: spaceXS),
      padding: EdgeInsets.all(spaceSM),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _avatar(context, comment.authorUsername),
              SizedBox(width: spaceXS),
              Flexible(
                child: Text(
                  comment.authorUsername,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(width: spaceXXS),
              Text(
                ', ${prRelativeTime(comment.createdAt)}',
                style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS),
              ),
            ],
          ),
          SizedBox(height: spaceXS),
          if (comment.body.trim().isEmpty)
            Text(
              context.t.prNoDescription,
              style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontStyle: FontStyle.italic),
            )
          else
            prMarkdown(context, comment.body),
          SizedBox(height: spaceXS),
          _reactionsRow(context, comment.reactions, isDescription ? (_detail?.id ?? '') : comment.id, !isDescription),
        ],
      ),
    );
  }

  Widget _eventRow(
    BuildContext context, {
    required FaIconData icon,
    required Color colour,
    required String actor,
    required String text,
    String? sha,
    DateTime? age,
    VoidCallback? onTap,
  }) {
    final content = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(top: 0, bottom: 0, child: Container(width: 2, color: context.colours.tertiaryDark)),
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: context.colours.primaryDark, shape: BoxShape.circle),
                  child: FaIcon(icon, size: textSM, color: colour),
                ),
              ],
            ),
          ),
          SizedBox(width: spaceXS),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: spaceXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$actor ',
                            style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: text),
                        ],
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                    ),
                  ),
                  if (sha != null) ...[SizedBox(width: spaceXS), UiPill(sha.toUpperCase())],
                  if (age != null) ...[
                    SizedBox(width: spaceXS),
                    Text(
                      prRelativeTime(age),
                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: content);
  }

  Widget _timelineItem(BuildContext context, PrTimelineItem item) {
    switch (item.type) {
      case PrTimelineItemType.comment:
        if (item.comment != null) return _commentCard(context, item.comment!);
      case PrTimelineItemType.commit:
        final commit = item.commit;
        if (commit == null) return const SizedBox.shrink();
        return _eventRow(
          context,
          icon: FontAwesomeIcons.codeCommit,
          colour: context.colours.secondaryLight,
          actor: commit.authorUsername,
          text: commit.message.trim().split('\n').first,
          sha: commit.shortSha,
          age: commit.createdAt,
          onTap: () => _openUrl(widget.gitProvider.commitUrl(widget.remoteWebUrl, commit.sha)),
        );
      case PrTimelineItemType.review:
        final review = item.review;
        if (review == null) return const SizedBox.shrink();
        final (icon, colour, text) = switch (review.state) {
          PrReviewState.approved => (FontAwesomeIcons.solidCircleCheck, context.colours.tertiaryPositive, context.t.prApprovedChanges),
          PrReviewState.changesRequested => (FontAwesomeIcons.solidCircleXmark, context.colours.tertiaryNegative, context.t.prRequestedChangesEvent),
          PrReviewState.commented => (FontAwesomeIcons.solidComment, context.colours.secondaryLight, context.t.prReviewCommented),
          PrReviewState.dismissed => (FontAwesomeIcons.circleMinus, context.colours.secondaryLight, context.t.prReviewedChanges),
          PrReviewState.pending => (FontAwesomeIcons.solidClock, context.colours.tertiaryWarning, context.t.prReviewedChanges),
        };
        final event = _eventRow(context, icon: icon, colour: colour, actor: review.authorUsername, text: text, age: review.createdAt);
        if (review.body.trim().isEmpty) return event;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            event,
            Padding(
              padding: EdgeInsets.only(left: 28 + spaceXS, bottom: spaceXS),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(spaceSM),
                decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
                child: prMarkdown(context, review.body),
              ),
            ),
          ],
        );
      case PrTimelineItemType.label:
        final labelEvent = item.labelEvent;
        if (labelEvent == null) return const SizedBox.shrink();
        return _eventRow(
          context,
          icon: FontAwesomeIcons.tag,
          colour: context.colours.secondaryLight,
          actor: labelEvent.actorUsername,
          text: sprintf(context.t.prLabeledEvent, [labelEvent.labelName]),
          age: labelEvent.createdAt,
        );
      case PrTimelineItemType.crossReference:
        final ref = item.crossReference;
        if (ref == null) return const SizedBox.shrink();
        final isPr = ref.sourceType == 'PullRequest';
        final mentionText = isPr ? context.t.prMentionedInPr : context.t.prMentionedInIssue;
        final refLabel = ref.isCrossRepository && ref.sourceRepoName != null ? '${ref.sourceRepoName}#${ref.sourceNumber}' : '#${ref.sourceNumber}';
        final url = isPr
            ? widget.gitProvider.pullRequestUrl(widget.remoteWebUrl, ref.sourceNumber)
            : widget.gitProvider.issueUrl(widget.remoteWebUrl, ref.sourceNumber);
        return _eventRow(
          context,
          icon: isPr ? FontAwesomeIcons.codePullRequest : FontAwesomeIcons.solidCircleDot,
          colour: context.colours.tertiaryInfo,
          actor: ref.actorUsername,
          text: '$mentionText $refLabel ${ref.sourceTitle}',
          age: ref.createdAt,
          onTap: () => _openUrl(url),
        );
      case PrTimelineItemType.forcePush:
        final forcePush = item.forcePush;
        if (forcePush == null) return const SizedBox.shrink();
        return _eventRow(
          context,
          icon: FontAwesomeIcons.arrowsRotate,
          colour: context.colours.tertiaryWarning,
          actor: forcePush.actorUsername,
          text: context.t.prForcePushed(forcePush.afterSha, forcePush.beforeSha),
          age: forcePush.createdAt,
        );
    }
    return const SizedBox.shrink();
  }

  List<Widget> _conversation(BuildContext context, PrDetail detail) => [
    if (detail.body.trim().isNotEmpty || detail.reactions.isNotEmpty || detail.canComment)
      _commentCard(
        context,
        IssueComment(
          id: detail.id,
          authorUsername: detail.authorUsername,
          body: detail.body,
          createdAt: detail.createdAt,
          reactions: detail.reactions,
        ),
        isDescription: true,
      ),
    if (detail.timelineItems.isEmpty)
      Padding(
        padding: EdgeInsets.symmetric(vertical: spaceSM),
        child: Text(
          context.t.prNoActivity,
          style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontStyle: FontStyle.italic),
        ),
      )
    else
      ...detail.timelineItems.map((item) => _timelineItem(context, item)),
  ];

  List<Widget> _commits(BuildContext context, PrDetail detail) {
    if (detail.commits.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(vertical: spaceLG),
          child: Center(
            child: Text(
              context.t.prCommitsNotFound.toUpperCase(),
              style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD),
            ),
          ),
        ),
      ];
    }
    GitManagerRs.Commit mapCommit(PrCommit commit, {DateTime? overrideTime}) => GitManagerRs.Commit(
      timestamp: (overrideTime ?? commit.createdAt).millisecondsSinceEpoch ~/ 1000,
      authorUsername: commit.authorUsername,
      authorEmail: commit.authorEmail,
      reference: commit.sha,
      commitMessage: commit.message,
      additions: commit.additions,
      deletions: commit.deletions,
      unpulled: false,
      unpushed: false,
      tags: const [],
      signed: commit.signed,
    );
    final chronological = detail.commits;
    final newestFirst = chronological.reversed.toList();
    final mapped = [for (final commit in newestFirst) mapCommit(commit)];
    final baseParent = newestFirst.isEmpty ? null : newestFirst.last.parentSha;
    final baseCommit = baseParent == null || baseParent.isEmpty
        ? null
        : GitManagerRs.Commit(
            timestamp: mapped.isEmpty ? 0 : mapped.last.timestamp - 1,
            authorUsername: '',
            authorEmail: '',
            reference: baseParent,
            commitMessage: '',
            additions: 0,
            deletions: 0,
            unpulled: false,
            unpushed: false,
            tags: const [],
            signed: false,
          );
    final recentCommits = [...mapped, if (baseCommit != null) baseCommit];
    return [
      for (var index = 0; index < mapped.length; index++)
        ItemCommit(
          key: Key(mapped[index].reference),
          mapped[index],
          index + 1 < mapped.length ? mapped[index + 1] : baseCommit,
          recentCommits,
          gitProvider: widget.gitProvider,
          remoteWebUrl: widget.remoteWebUrl,
          onRefresh: () async {
            await _ensureRemoteCommits(force: true);
            await _fetchDetail(silent: true);
          },
        ),
    ];
  }

  List<Widget> _checks(BuildContext context, PrDetail detail) {
    if (detail.checkRuns.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(vertical: spaceLG),
          child: Center(
            child: Text(
              context.t.prChecksNotFound.toUpperCase(),
              style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD),
            ),
          ),
        ),
      ];
    }
    final checksUrl = '${widget.remoteWebUrl}/pull/${_currentNumber}/checks';
    return [
      for (final check in detail.checkRuns)
        Padding(
          padding: EdgeInsets.only(bottom: spaceXS),
          child: Material(
            color: context.colours.secondaryDark,
            borderRadius: BorderRadius.all(cornerRadiusMD),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openUrl(checksUrl),
              child: Padding(
                padding: EdgeInsets.all(spaceSM),
                child: Row(
                  children: [
                    FaIcon(
                      check.conclusion == 'success'
                          ? FontAwesomeIcons.solidCircleCheck
                          : check.conclusion == 'failure'
                          ? FontAwesomeIcons.solidCircleXmark
                          : check.conclusion == 'skipped' || check.conclusion == 'cancelled'
                          ? FontAwesomeIcons.circleMinus
                          : check.status == CheckRunStatus.inProgress
                          ? FontAwesomeIcons.circleNotch
                          : FontAwesomeIcons.solidClock,
                      size: textMD,
                      color: check.conclusion == 'success'
                          ? context.colours.tertiaryPositive
                          : check.conclusion == 'failure'
                          ? context.colours.tertiaryNegative
                          : check.status == CheckRunStatus.inProgress
                          ? context.colours.tertiaryWarning
                          : context.colours.secondaryLight,
                    ),
                    SizedBox(width: spaceSM),
                    Expanded(
                      child: Text(
                        check.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w500),
                      ),
                    ),
                    if (_checkDuration(check) != null) ...[
                      SizedBox(width: spaceXS),
                      Text(
                        _checkDuration(check)!,
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
  }

  String? _checkDuration(PrCheckRun check) {
    if (check.startedAt == null || check.completedAt == null) return null;
    final duration = check.completedAt!.difference(check.startedAt!);
    if (duration.inMinutes > 0) return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    return '${duration.inSeconds}s';
  }

  List<Widget> _files(BuildContext context, PrDetail detail) {
    if (detail.changedFiles.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(vertical: spaceLG),
          child: Center(
            child: Text(
              context.t.prFilesChangedNotFound.toUpperCase(),
              style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD),
            ),
          ),
        ),
      ];
    }
    return [
      for (var i = 0; i < detail.changedFiles.length; i++)
        Padding(
          padding: EdgeInsets.only(bottom: spaceXS),
          child: _fileCard(context, i, detail.changedFiles[i]),
        ),
    ];
  }

  Widget _fileCard(BuildContext context, int index, PrChangedFile file) {
    final hasPatch = file.patch != null && file.patch!.isNotEmpty;
    final expanded = _expandedFiles.contains(index) && hasPatch;
    return Container(
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: context.colours.secondaryDark,
            borderRadius: BorderRadius.all(cornerRadiusMD),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: hasPatch
                  ? () => setState(() {
                      if (_expandedFiles.contains(index)) {
                        _expandedFiles.remove(index);
                      } else {
                        _expandedFiles.add(index);
                      }
                    })
                  : null,
              child: Padding(
                padding: EdgeInsets.all(spaceSM),
                child: Row(
                  children: [
                    FaIcon(
                      expanded ? FontAwesomeIcons.chevronDown : FontAwesomeIcons.chevronRight,
                      size: textSM,
                      color: context.colours.tertiaryLight,
                    ),
                    SizedBox(width: spaceXS),
                    Expanded(
                      child: Text(
                        file.filename,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      '${file.additions} ++',
                      style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textXS, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(width: spaceXS),
                    Text(
                      '${file.deletions} --',
                      style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textXS, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded)
            Container(
              color: context.colours.primaryDark,
              padding: EdgeInsets.symmetric(vertical: spaceXXXS),
              child: _DiffBlock(patch: file.patch!),
            ),
        ],
      ),
    );
  }

  Widget _bottomAction(BuildContext context, PrDetail detail) {
    if (detail.state == PrState.open) {
      if (detail.isDraft) {
        return _ActionButton(
          label: context.t.prReadyForReview,
          icon: FontAwesomeIcons.solidCircleCheck,
          colour: context.colours.primaryPositive,
          textColour: context.colours.tertiaryDark,
          onPressed: detail.canComment ? () => _setDraftState(false) : null,
        );
      }
      final enabled =
          detail.mergeable != PrMergeable.conflicting &&
          detail.viewerPermission != ViewerPermission.read &&
          detail.viewerPermission != ViewerPermission.none;
      return _ActionButton(
        label: context.t.merge,
        icon: FontAwesomeIcons.codeMerge,
        colour: enabled ? context.colours.primaryPositive : context.colours.tertiaryDark,
        textColour: enabled ? context.colours.tertiaryDark : context.colours.tertiaryLight,
        caret: true,
        onPressed: enabled ? _mergePullRequest : null,
      );
    }
    if (detail.state == PrState.closed) {
      return _ActionButton(
        label: context.t.prReopen,
        icon: FontAwesomeIcons.arrowRotateLeft,
        colour: context.colours.tertiaryDark,
        textColour: context.colours.primaryLight,
        onPressed: detail.canComment ? () => _setClosed(false) : null,
      );
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM),
      decoration: BoxDecoration(color: context.colours.secondaryInfo.withAlpha(60), borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(FontAwesomeIcons.codeMerge, size: textSM, color: context.colours.tertiaryInfo),
          SizedBox(width: spaceXS),
          Text(
            context.t.prMerged.toUpperCase(),
            style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textSM, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context, PrDetail detail) {
    final aiEnabled = ref.watch(aiFeaturesEnabledProvider).valueOrNull ?? true;
    return Container(
      padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceSM),
      decoration: BoxDecoration(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.vertical(top: cornerRadiusLG),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _openCommentComposer,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
                decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.t.prCommentHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (aiEnabled) FaIcon(FontAwesomeIcons.wandMagicSparkles, size: textSM, color: context.colours.tertiaryLight),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: spaceXS),
          _bottomAction(context, detail),
        ],
      ),
    );
  }

  Widget _statusHeader(BuildContext context, PrDetail detail) => Wrap(
    spacing: spaceXXXS,
    runSpacing: spaceXXXS,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      PrStatePill(state: detail.state, draft: detail.isDraft),
      for (final label in detail.labels) IssueLabelPill(label: label),
    ],
  );

  String _metaLine(BuildContext context, PrDetail detail) {
    final age = prRelativeTime(detail.createdAt);
    return switch (detail.state) {
      PrState.open => sprintf(context.t.prWantsToMerge, [detail.authorUsername, detail.commits.length, age]),
      PrState.merged => sprintf(context.t.prMergedBy, [detail.authorUsername, detail.commits.length, age]),
      PrState.closed => sprintf(context.t.prClosedBy, [detail.authorUsername, age]),
    };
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
        sidebar: PullRequestsList(
          gitProvider: widget.gitProvider,
          remoteWebUrl: widget.remoteWebUrl,
          accessToken: widget.accessToken,
          githubAppOauth: widget.githubAppOauth,
          embedded: true,
          selectedNumber: _currentNumber,
          onSelect: (pr) {
            setState(() {
              _currentNumber = pr.number;
              _detail = null;
              _loading = true;
              _error = false;
              _tab = 0;
              _expandedFiles.clear();
              _remoteFetchAttempted = false;
            });
            _fetchDetail();
          },
        ),
        body: _buildBody(context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: context.colours.primaryDark,
      surfaceTintColor: Colors.transparent,
      leading: oauthBackButton(context),
      title: Text(
        '#${_currentNumber}',
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
      ),
      actions: [_appBarActions(context)],
    );
  }

  Widget _buildBody(BuildContext context) {
    final detail = _detail;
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
                    context.t.prNotFound.toUpperCase(),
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
                    controller: _scrollController,
                    padding: EdgeInsets.only(left: spaceMD, right: spaceMD, bottom: spaceLG),
                    children: [
                      _statusHeader(context, detail),
                      SizedBox(height: spaceXS),
                      Text(
                        detail.title,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceXXXS),
                      Wrap(
                        spacing: spaceXS,
                        runSpacing: spaceXXXS,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          UiPill(
                            detail.headBranch,
                            icon: FontAwesomeIcons.codeBranch,
                            color: context.colours.secondaryInfo,
                            textColor: context.colours.primaryLight,
                          ),
                          FaIcon(FontAwesomeIcons.arrowRight, size: textSM, color: context.colours.secondaryLight),
                          UiPill(detail.baseBranch, icon: FontAwesomeIcons.codeBranch),
                        ],
                      ),
                      SizedBox(height: spaceXS),
                      Text(
                        _metaLine(context, detail),
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceSM),
                      ..._summaryStats(context, detail),
                      SizedBox(height: spaceSM),
                      _segmentedTabs(context, detail),
                      SizedBox(height: spaceSM),
                      ...switch (_tab) {
                        0 => _conversation(context, detail),
                        1 => _commits(context, detail),
                        2 => _checks(context, detail),
                        _ => _files(context, detail),
                      },
                    ],
                  ),
                ),
                _bottomBar(context, detail),
              ],
            ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.icon, required this.colour, required this.textColour, this.caret = false, this.onPressed});

  final String label;
  final FaIconData icon;
  final Color colour;
  final Color textColour;
  final bool caret;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(colour),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FaIcon(icon, size: textSM, color: textColour),
        SizedBox(width: spaceXS),
        Text(
          label.toUpperCase(),
          style: TextStyle(color: textColour, fontSize: textSM, fontWeight: FontWeight.w900),
        ),
        if (caret) ...[SizedBox(width: spaceXS), FaIcon(FontAwesomeIcons.caretDown, size: textSM, color: textColour)],
      ],
    ),
  );
}

class _DiffBlock extends StatelessWidget {
  const _DiffBlock({required this.patch});

  final String patch;

  @override
  Widget build(BuildContext context) {
    var oldLine = 0;
    var newLine = 0;
    final rows = <Widget>[];
    for (final line in patch.split('\n')) {
      if (line.startsWith('@@')) {
        final match = RegExp(r'^@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@').firstMatch(line);
        oldLine = int.tryParse(match?.group(1) ?? '') ?? oldLine;
        newLine = int.tryParse(match?.group(2) ?? '') ?? newLine;
        rows.add(_DiffRow(kind: 'hunk', text: line));
        continue;
      }
      if (line.startsWith('\\')) continue;
      if (line.startsWith('+')) {
        rows.add(_DiffRow(kind: 'add', text: line.substring(1), newLine: newLine++));
      } else if (line.startsWith('-')) {
        rows.add(_DiffRow(kind: 'del', text: line.substring(1), oldLine: oldLine++));
      } else if (line.startsWith(' ')) {
        rows.add(_DiffRow(kind: 'ctx', text: line.substring(1), oldLine: oldLine++, newLine: newLine++));
      } else if (line.isNotEmpty) {
        rows.add(_DiffRow(kind: 'ctx', text: line, oldLine: oldLine++, newLine: newLine++));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow({required this.kind, required this.text, this.oldLine, this.newLine});

  final String kind;
  final String text;
  final int? oldLine;
  final int? newLine;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, sign) = switch (kind) {
      'add' => (context.colours.secondaryPositive.withAlpha(60), context.colours.tertiaryPositive, '+'),
      'del' => (context.colours.secondaryNegative.withAlpha(70), context.colours.tertiaryNegative, '-'),
      'hunk' => (context.colours.secondaryInfo.withAlpha(40), context.colours.tertiaryInfo, ''),
      _ => (Colors.transparent, context.colours.secondaryLight, ' '),
    };
    final mono = TextStyle(fontFamily: 'RobotoMono', fontSize: textXS, color: fg);
    return Container(
      color: bg,
      padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text('${oldLine ?? ''}', style: mono.copyWith(color: context.colours.tertiaryLight)),
          ),
          SizedBox(
            width: 26,
            child: Text('${newLine ?? ''}', style: mono.copyWith(color: context.colours.tertiaryLight)),
          ),
          SizedBox(
            width: spaceSM,
            child: Text(sign, style: mono),
          ),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: mono.copyWith(color: kind == 'ctx' ? context.colours.primaryLight : fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrEditValues {
  const _PrEditValues({required this.title, required this.body});

  final String title;
  final String body;
}

class _EditPrSheet extends StatefulWidget {
  const _EditPrSheet({required this.title, required this.body});

  final String title;
  final String body;

  @override
  State<_EditPrSheet> createState() => _EditPrSheetState();
}

class _EditPrSheetState extends State<_EditPrSheet> {
  late final TextEditingController _title = TextEditingController(text: widget.title);
  late final TextEditingController _body = TextEditingController(text: widget.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UiSheetFrame(
      title: context.t.prEdit,
      footer: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: _title.text.trim().isEmpty ? null : () => Navigator.of(context).pop(_PrEditValues(title: _title.text.trim(), body: _body.text)),
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(_title.text.trim().isEmpty ? context.colours.tertiaryDark : context.colours.primaryPositive),
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
          ),
          child: Text(
            context.t.save.toUpperCase(),
            style: TextStyle(
              color: _title.text.trim().isEmpty ? context.colours.tertiaryLight : context.colours.tertiaryDark,
              fontSize: textSM,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t.createPrTitle.toUpperCase(),
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: spaceXXS),
          TextField(
            contextMenuBuilder: globalContextMenuBuilder,
            controller: _title,
            maxLines: 1,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              filled: true,
              fillColor: context.colours.secondaryDark,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
              isCollapsed: true,
              hintText: context.t.createPrTitleHint,
              hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
              contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
            ),
          ),
          SizedBox(height: spaceMD),
          Text(
            context.t.createPrBody.toUpperCase(),
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: spaceXXS),
          PrMarkdownEditor(
            controller: _body,
            hint: context.t.createPrBodyHint,
            minLines: 5,
            maxLines: 10,
            onChanged: (_) {
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
    );
  }
}

class _MergeSheet extends StatelessWidget {
  const _MergeSheet({required this.detail, required this.prNumber});

  final PrDetail detail;
  final int prNumber;

  @override
  Widget build(BuildContext context) {
    final methods = <(String, FaIconData, String)>[
      if (detail.mergeCommitAllowed) ('merge', FontAwesomeIcons.codeMerge, context.t.prMergeCommit),
      if (detail.squashMergeAllowed) ('squash', FontAwesomeIcons.layerGroup, context.t.prSquashAndMerge),
      if (detail.rebaseMergeAllowed) ('rebase', FontAwesomeIcons.codeFork, context.t.prRebaseAndMerge),
    ];
    return UiSheetFrame(
      title: context.t.merge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            sprintf(context.t.prMergeConfirm, ['#$prNumber']),
            style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: spaceMD),
          for (final (value, icon, label) in methods)
            Padding(
              padding: EdgeInsets.only(bottom: spaceXXXS),
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(value),
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                  alignment: Alignment.centerLeft,
                  padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                ),
                icon: FaIcon(icon, size: textMD, color: context.colours.primaryLight),
                label: Text(
                  label.toUpperCase(),
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.event});

  final String event;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final TextEditingController _body = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isApprove = widget.event == 'APPROVE';
    final canSubmit = isApprove || _body.text.trim().isNotEmpty;
    return UiSheetFrame(
      title: isApprove ? context.t.prApprove : context.t.prRequestChanges,
      footer: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: canSubmit ? () => Navigator.of(context).pop(_body.text.trim()) : null,
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(canSubmit ? context.colours.primaryPositive : context.colours.tertiaryDark),
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
          ),
          child: Text(
            (isApprove ? context.t.prApprove : context.t.prRequestChanges).toUpperCase(),
            style: TextStyle(
              color: canSubmit ? context.colours.tertiaryDark : context.colours.tertiaryLight,
              fontSize: textSM,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      child: PrMarkdownEditor(controller: _body, hint: context.t.prReviewBodyHint, minLines: 4, maxLines: 8, onChanged: (_) => setState(() {})),
    );
  }
}

class _CommentComposerSheet extends StatefulWidget {
  const _CommentComposerSheet({required this.onSubmit, this.onAiDraft});

  final Future<bool> Function(String) onSubmit;
  final Future<String?> Function()? onAiDraft;

  @override
  State<_CommentComposerSheet> createState() => _CommentComposerSheetState();
}

class _CommentComposerSheetState extends State<_CommentComposerSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _controller.text.trim().isEmpty) return;
    setState(() => _submitting = true);
    final ok = await widget.onSubmit(_controller.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UiSheetFrame(
      title: context.t.comment,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostFooterIndicator(),
          SizedBox(height: spaceXS),
          TextButton(
            onPressed: _submitting || _controller.text.trim().isEmpty ? null : _submit,
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(
                _submitting || _controller.text.trim().isEmpty ? context.colours.tertiaryDark : context.colours.primaryPositive,
              ),
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
              shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
            ),
            child: _submitting
                ? Center(
                    child: SizedBox(
                      width: textMD,
                      height: textMD,
                      child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
                    ),
                  )
                : Text(
                    context.t.comment.toUpperCase(),
                    style: TextStyle(
                      color: _controller.text.trim().isEmpty ? context.colours.tertiaryLight : context.colours.tertiaryDark,
                      fontSize: textSM,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      child: PrMarkdownEditor(
        controller: _controller,
        hint: context.t.prCommentHint,
        minLines: 5,
        maxLines: 10,
        onAiDraft: widget.onAiDraft,
        onChanged: (_) {
          if (mounted) setState(() {});
        },
      ),
    );
  }
}

Route createPrDetailPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
  required int prNumber,
  required String prTitle,
  bool instant = false,
}) {
  return oauthFeaturePageRoute(
    settings: const RouteSettings(name: pr_detail_page),
    pageBuilder: (context) => PrDetailPage(
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      accessToken: accessToken,
      githubAppOauth: githubAppOauth,
      prNumber: prNumber,
      prTitle: prTitle,
    ),
    instant: instant,
  );
}
