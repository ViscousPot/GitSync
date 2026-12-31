import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/reactions.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/issue_detail.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_features_sidebar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/page/issues_page.dart';

class IssueDetailPage extends ConsumerStatefulWidget {
  const IssueDetailPage({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    required this.issueNumber,
    required this.issueTitle,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final int issueNumber;
  final String issueTitle;

  @override
  ConsumerState<IssueDetailPage> createState() => _IssueDetailPageState();
}

class _IssueDetailPageState extends ConsumerState<IssueDetailPage> {
  IssueDetail? _detail;
  bool _loading = true;
  bool _error = false;
  final ScrollController _scrollController = ScrollController();
  int _currentNumber = 0;

  @override
  void initState() {
    super.initState();
    _currentNumber = widget.issueNumber;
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
    final detail = await manager.getIssueDetail(widget.accessToken, owner, repo, _currentNumber);
    if (!mounted) return;
    setState(() {
      _detail = detail;
      _loading = false;
      _error = detail == null;
    });
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<bool> _submitComment(String rawBody) async {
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
      Fluttertoast.showToast(msg: context.t.issueCommentFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
      return false;
    }
    setState(() => _detail = _detail?.copyWith(comments: [..._detail!.comments, comment]));
    OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.issues, widget.remoteWebUrl);
    Fluttertoast.showToast(msg: context.t.issueCommentAdded, toastLength: Toast.LENGTH_SHORT, gravity: null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: animMedium, curve: Curves.easeOut);
      }
    });
    return true;
  }

  Future<String?> _commentAiDraft() async {
    final detail = _detail;
    if (detail == null) return null;
    final labels = detail.labels.map((l) => l.name).join(', ');
    final comments = detail.comments.map((c) => '@${c.authorUsername}: ${c.body}').join('\n');
    final prompt = 'Issue: ${detail.title} [${detail.isOpen ? 'open' : 'closed'}]\nLabels: $labels\n\nBody:\n${detail.body}\n\nComments:\n$comments';
    final result = await aiComplete(systemPrompt: "Draft a helpful comment for this GitHub issue. Be concise and relevant.", userPrompt: prompt);
    return result?.trim();
  }

  Future<void> _openCommentComposer() async {
    await showUiSheet<void>(
      context,
      builder: (_) => OAuthCommentComposerSheet(onSubmit: _submitComment, onAiDraft: _commentAiDraft),
    );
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
      Fluttertoast.showToast(msg: context.t.issueReactionFailed, toastLength: Toast.LENGTH_SHORT, gravity: null);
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
          children: [
            for (final entry in standardReactions.entries)
              TextButton(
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
          ],
        ),
      ),
    );
    if (reaction == null || !mounted) return;
    await _toggleReaction(targetId, reaction, isComment, false);
  }

  Future<void> _setClosed(bool close) async {
    final detail = _detail;
    final manager = _manager;
    if (detail == null || manager == null) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final ok = await manager.updateIssueState(widget.accessToken, owner, repo, _currentNumber, detail.id, close);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: context.t.issueStateUpdated, toastLength: Toast.LENGTH_SHORT, gravity: null);
      if (close && detail.isOpen) {
        ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.issues, -1);
      } else if (!close && !detail.isOpen) {
        ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.issues, 1);
      }
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.issues, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(msg: context.t.issueStateUpdateFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Future<void> _editIssue() async {
    final detail = _detail;
    final manager = _manager;
    if (detail == null || manager == null) return;
    final result = await showUiSheet<(String, String)>(
      context,
      builder: (_) => _EditIssueSheet(title: detail.title, body: detail.body),
    );
    if (result == null || !mounted) return;
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final ok = await manager.updateIssue(widget.accessToken, owner, repo, _currentNumber, title: result.$1, body: result.$2);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: context.t.issueEditSuccess, toastLength: Toast.LENGTH_SHORT, gravity: null);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.issues, widget.remoteWebUrl);
      await _fetchDetail(silent: true);
    } else {
      Fluttertoast.showToast(msg: context.t.issueEditFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  void _onAction(String action) {
    switch (action) {
      case 'open':
        _openUrl(widget.gitProvider.issueUrl(widget.remoteWebUrl, _currentNumber));
      case 'edit':
        _editIssue();
      case 'close':
        _setClosed(true);
      case 'reopen':
        _setClosed(false);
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

  Widget _infoRows(BuildContext context, IssueDetail detail) {
    Widget row(String label, Widget value) => Padding(
      padding: EdgeInsets.symmetric(vertical: spaceXXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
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
    final none = Text(
      context.t.filterNone,
      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontStyle: FontStyle.italic),
    );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Column(
        children: [
          row(
            context.t.filterLabels,
            detail.labels.isEmpty
                ? none
                : Wrap(
                    spacing: spaceXXXS,
                    runSpacing: spaceXXXS,
                    children: [for (final label in detail.labels) IssueLabelPill(label: label)],
                  ),
          ),
          row(
            context.t.filterAssignee,
            detail.assignees.isEmpty
                ? none
                : Wrap(
                    spacing: spaceXS,
                    runSpacing: spaceXXXS,
                    children: [
                      for (final assignee in detail.assignees)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OAuthAvatar(assignee, size: 18),
                            SizedBox(width: spaceXXS),
                            Text(
                              assignee,
                              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
                            ),
                          ],
                        ),
                    ],
                  ),
          ),
          row(
            context.t.linked,
            detail.linkedPrNumbers.isEmpty
                ? none
                : Wrap(
                    spacing: spaceXS,
                    runSpacing: spaceXXXS,
                    children: [
                      for (final number in detail.linkedPrNumbers)
                        GestureDetector(
                          onTap: () => _openUrl(widget.gitProvider.pullRequestUrl(widget.remoteWebUrl, number)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FaIcon(FontAwesomeIcons.codePullRequest, size: textSM, color: context.colours.tertiaryInfo),
                              SizedBox(width: spaceXXS),
                              Text(
                                '#$number',
                                style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textSM),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _event(BuildContext context, IssueEvent event) {
    switch (event.type) {
      case IssueEventType.labeled:
        return OAuthEventTile(
          icon: FontAwesomeIcons.tag,
          colour: context.colours.secondaryLight,
          actor: event.actorUsername,
          text: sprintf(context.t.prLabeledEvent, [event.labelName ?? '']),
          age: event.createdAt,
        );
      case IssueEventType.closed:
        return OAuthEventTile(
          icon: FontAwesomeIcons.solidCircleCheck,
          colour: context.colours.tertiaryNegative,
          actor: event.actorUsername,
          text: context.t.issueEventClosed,
          age: event.createdAt,
        );
      case IssueEventType.reopened:
        return OAuthEventTile(
          icon: FontAwesomeIcons.arrowRotateLeft,
          colour: context.colours.tertiaryPositive,
          actor: event.actorUsername,
          text: context.t.issueEventReopened,
          age: event.createdAt,
        );
      case IssueEventType.crossReference:
        final isPr = event.sourceType == 'PullRequest';
        final mentionText = isPr ? context.t.prMentionedInPr : context.t.prMentionedInIssue;
        final number = event.sourceNumber ?? 0;
        final refLabel = event.isCrossRepository && event.sourceRepoName != null ? '${event.sourceRepoName}#$number' : '#$number';
        final url = isPr ? widget.gitProvider.pullRequestUrl(widget.remoteWebUrl, number) : widget.gitProvider.issueUrl(widget.remoteWebUrl, number);
        return OAuthEventTile(
          icon: isPr ? FontAwesomeIcons.codePullRequest : FontAwesomeIcons.solidCircleDot,
          colour: context.colours.tertiaryInfo,
          actor: event.actorUsername,
          text: '$mentionText $refLabel ${event.sourceTitle ?? ''}',
          age: event.createdAt,
          onTap: () => _openUrl(url),
        );
    }
  }

  Widget _timeline(BuildContext context, IssueDetail detail) {
    final entries = <({DateTime time, Widget widget})>[];
    for (final comment in detail.comments) {
      entries.add((
        time: comment.createdAt,
        widget: OAuthCommentCard(
          author: comment.authorUsername,
          age: comment.createdAt,
          body: comment.body,
          reactions: comment.reactions,
          canReact: detail.canComment,
          onToggleReaction: (reaction) => _toggleReaction(comment.id, reaction.content, true, reaction.viewerHasReacted),
          onAddReaction: () => _showAddReactionSheet(comment.id, true),
        ),
      ));
    }
    for (final event in detail.timelineEvents) {
      entries.add((time: event.createdAt, widget: _event(context, event)));
    }
    entries.sort((a, b) => a.time.compareTo(b.time));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final entry in entries) entry.widget]);
  }

  Widget _bottomAction(BuildContext context, IssueDetail detail) {
    final close = detail.isOpen;
    return TextButton.icon(
      onPressed: detail.canComment ? () => _setClosed(close) : null,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(close ? context.colours.tertiaryDark : context.colours.primaryPositive),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      icon: FaIcon(
        close ? FontAwesomeIcons.solidCircleCheck : FontAwesomeIcons.arrowRotateLeft,
        size: textSM,
        color: close ? context.colours.primaryLight : context.colours.tertiaryDark,
      ),
      label: Text(
        (close ? context.t.issueCloseIssue : context.t.issueReopenIssue).toUpperCase(),
        style: TextStyle(color: close ? context.colours.primaryLight : context.colours.tertiaryDark, fontSize: textSM, fontWeight: FontWeight.w900),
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
        sidebar: IssuesList(
          gitProvider: widget.gitProvider,
          remoteWebUrl: widget.remoteWebUrl,
          accessToken: widget.accessToken,
          githubAppOauth: widget.githubAppOauth,
          embedded: true,
          selectedNumber: _currentNumber,
          onSelect: (issue) {
            setState(() {
              _currentNumber = issue.number;
              _detail = null;
              _loading = true;
              _error = false;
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
    return AppBar(
      backgroundColor: context.colours.primaryDark,
      surfaceTintColor: Colors.transparent,
      leading: oauthBackButton(context),
      title: Text(
        '#${_currentNumber}',
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
      ),
      actions: [
        IconButton(
          tooltip: context.t.openInBrowser,
          onPressed: () => _openUrl(widget.gitProvider.issueUrl(widget.remoteWebUrl, _currentNumber)),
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
              _menuItem(context, 'edit', FontAwesomeIcons.pen, context.t.issueEdit),
              if (detail.isOpen)
                _menuItem(context, 'close', FontAwesomeIcons.solidCircleCheck, context.t.issueCloseIssue)
              else
                _menuItem(context, 'reopen', FontAwesomeIcons.arrowRotateLeft, context.t.issueReopenIssue),
            ],
            _menuItem(context, 'refresh', FontAwesomeIcons.arrowsRotate, context.t.retry),
          ],
        ),
      ],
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
                    context.t.issuesNotFound.toUpperCase(),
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
                      Wrap(
                        spacing: spaceXXXS,
                        runSpacing: spaceXXXS,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OAuthStatusPill(
                            label: detail.isOpen ? context.t.issueFilterOpen : context.t.issueFilterClosed,
                            icon: FontAwesomeIcons.solidCircleDot,
                            colour: detail.isOpen ? context.colours.tertiaryPositive : context.colours.tertiaryNegative,
                          ),
                          for (final label in detail.labels) IssueLabelPill(label: label),
                        ],
                      ),
                      SizedBox(height: spaceXS),
                      Text(
                        detail.title,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceXXS),
                      Text(
                        detail.isOpen
                            ? sprintf(context.t.issueOpenedMeta, [detail.authorUsername, prRelativeTime(detail.createdAt), detail.comments.length])
                            : sprintf(context.t.issueClosedMeta, [detail.authorUsername, prRelativeTime(detail.createdAt)]),
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceSM),
                      _infoRows(context, detail),
                      SizedBox(height: spaceSM),
                      OAuthCommentCard(
                        author: detail.authorUsername,
                        age: detail.createdAt,
                        body: detail.body,
                        emptyText: context.t.issueNoDescription,
                        reactions: detail.reactions,
                        canReact: detail.canComment,
                        onToggleReaction: (reaction) => _toggleReaction(detail.id, reaction.content, false, reaction.viewerHasReacted),
                        onAddReaction: () => _showAddReactionSheet(detail.id, false),
                        isDescription: true,
                      ),
                      _timeline(context, detail),
                    ],
                  ),
                ),
                Container(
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
                                FaIcon(FontAwesomeIcons.wandMagicSparkles, size: textSM, color: context.colours.tertiaryLight),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: spaceXS),
                      _bottomAction(context, detail),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _EditIssueSheet extends StatefulWidget {
  const _EditIssueSheet({required this.title, required this.body});

  final String title;
  final String body;

  @override
  State<_EditIssueSheet> createState() => _EditIssueSheetState();
}

class _EditIssueSheetState extends State<_EditIssueSheet> {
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
      title: context.t.issueEdit,
      footer: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: _title.text.trim().isEmpty ? null : () => Navigator.of(context).pop((_title.text.trim(), _body.text)),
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
            context.t.createIssueTitle.toUpperCase(),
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
              hintText: context.t.createIssueTitleHint,
              hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
              contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
            ),
          ),
          SizedBox(height: spaceMD),
          Text(
            context.t.createIssueBody.toUpperCase(),
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: spaceXXS),
          PrMarkdownEditor(
            controller: _body,
            hint: context.t.createIssueBodyHint,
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

Route createIssueDetailPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
  required int issueNumber,
  required String issueTitle,
  bool instant = false,
}) {
  return oauthFeaturePageRoute(
    settings: const RouteSettings(name: issue_detail_page),
    pageBuilder: (context) => IssueDetailPage(
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      accessToken: accessToken,
      githubAppOauth: githubAppOauth,
      issueNumber: issueNumber,
      issueTitle: issueTitle,
    ),
    instant: instant,
  );
}
