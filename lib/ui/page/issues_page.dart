import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/type/issue.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_search_bar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/create_issue_page.dart';
import 'package:GitSync/ui/page/issue_detail_page.dart';

class IssuesList extends ConsumerStatefulWidget {
  const IssuesList({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    this.embedded = false,
    this.selectedNumber,
    this.onSelect,
    this.onFeatureSelected,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final bool embedded;
  final int? selectedNumber;
  final ValueChanged<Issue>? onSelect;
  final ValueChanged<ShowcaseFeature>? onFeatureSelected;

  @override
  ConsumerState<IssuesList> createState() => _IssuesListState();
}

class _IssuesListState extends ConsumerState<IssuesList> {
  final TextEditingController _searchController = TextEditingController();
  late OAuthFeatureListController<Issue> _controller;
  String _stateFilter = "open";
  Timer? _debounceTimer;

  bool get _error => _controller.error;

  @override
  void initState() {
    super.initState();
    final saved = OAuthFeatureListQueryStore.read(ShowcaseFeature.issues, widget.remoteWebUrl);
    if (saved != null) {
      _stateFilter = saved.filter.isEmpty ? 'open' : saved.filter;
      _searchController.text = saved.search;
    }
    _controller = _attachController();
    _controller.ensureLoaded();
  }

  void _saveQuery() {
    if (_searchIncomplete) return;
    OAuthFeatureListQueryStore.save(
      ShowcaseFeature.issues,
      widget.remoteWebUrl,
      filter: _stateFilter,
      search: _searchController.text,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  String get _listKey => OAuthFeatureListCache.key(
    ShowcaseFeature.issues,
    widget.remoteWebUrl,
    '$_stateFilter|${_searchController.text}',
  );

  void _loadPage(OAuthPageCallbacks<Issue> callbacks) {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);
    if (manager == null) {
      callbacks.onError();
      return;
    }
    final state = _stateFilter == "mine" ? "all" : _stateFilter;
    final authorFilter = _stateFilter == "mine" ? "@me" : null;
    manager.getIssues(
      widget.accessToken,
      owner,
      repo,
      state,
      authorFilter,
      null,
      null,
      _searchController.text.isEmpty ? null : _searchController.text,
      IssueSortOption.newest.name,
      null,
      null,
      callbacks.onPage,
      callbacks.onNext,
      onError: callbacks.onError,
    );
  }

  OAuthFeatureListController<Issue> _attachController() => OAuthFeatureListCache.get<Issue>(
    key: _listKey,
    feature: ShowcaseFeature.issues,
    loader: _loadPage,
  );

  void _applyQuery() {
    _saveQuery();
    final next = _attachController();
    next.ensureLoaded();
    if (!identical(next, _controller)) setState(() => _controller = next);
  }

  bool get _searchIncomplete => oauthSearchIncomplete(_searchController.text);

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && !_searchIncomplete) _applyQuery();
    });
  }

  Future<void> _refresh() async {
    _controller.refresh();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _openIssue(Issue issue) async {
    if (widget.onSelect != null) {
      widget.onSelect!(issue);
      return;
    }
    final result = await Navigator.of(context, rootNavigator: true).push(
      createIssueDetailPageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        issueNumber: issue.number,
        issueTitle: issue.title,
      ),
    );
    if (!mounted) return;
    if (result is ShowcaseFeature) {
      widget.onFeatureSelected?.call(result);
    }
  }

  Future<void> _openCreateIssue() async {
    final result = await Navigator.of(context, rootNavigator: true).push(
      createCreateIssuePageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
      ),
    );
    if (!mounted) return;
    if (result is ShowcaseFeature) {
      widget.onFeatureSelected?.call(result);
      return;
    }
    if (result == true) {
      ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.issues, 1);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.issues, widget.remoteWebUrl);
    }
  }

  List<String> _knownAuthors() => {
    ...OAuthFeatureSuggestionStore.authors(widget.remoteWebUrl),
    for (final issue in _controller.items)
      if (issue.authorUsername.isNotEmpty) issue.authorUsername,
  }.toList();

  List<String> _knownLabels() => {
    ...OAuthFeatureSuggestionStore.labels(widget.remoteWebUrl),
    for (final issue in _controller.items)
      for (final label in issue.labels) label.name,
  }.toList();

  List<OAuthSearchQualifier> _qualifiers(BuildContext context) => oauthIssueSearchQualifiers(
    context,
    authors: _knownAuthors,
    labels: _knownLabels,
  );

  Widget _searchBar(BuildContext context) => OAuthSearchBar(
    controller: _searchController,
    hintText: context.t.searchIssues,
    qualifiers: _qualifiers(context),
    onChanged: (_) {
      _saveQuery();
      setState(() {});
      _onSearchChanged();
    },
  );

  Widget _newButton(BuildContext context) => UiDashedBorder(
    color: context.colours.tertiaryLight.withValues(alpha: 0.6),
    radius: cornerRadiusMD.x,
    child: TextButton.icon(
      onPressed: _openCreateIssue,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      icon: FaIcon(FontAwesomeIcons.plus, size: textSM, color: context.colours.primaryLight),
      label: Text(context.t.newLabel.toUpperCase(), style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w900)),
    ),
  );

  Widget _segmented(BuildContext context) {
    final options = [('open', context.t.issueFilterOpen), ('closed', context.t.issueFilterClosed), ('mine', context.t.mine)];
    return Container(
      padding: EdgeInsets.all(spaceXXXXS),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in options)
            TextButton(
              onPressed: () {
                if (_stateFilter == value) return;
                setState(() => _stateFilter = value);
                _saveQuery();
                _applyQuery();
              },
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(_stateFilter == value ? context.colours.tertiaryDark : Colors.transparent),
                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
                minimumSize: WidgetStatePropertyAll(Size.zero),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
              ),
              child: Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: _stateFilter == value ? context.colours.primaryLight : context.colours.tertiaryLight,
                  fontSize: textXXS,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _issueTile(BuildContext context, Issue issue, {bool selected = false}) {
    final colour = issue.isOpen ? context.colours.tertiaryPositive : context.colours.tertiaryNegative;
    return TextButton(
      onPressed: () => _openIssue(issue),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryDark : context.colours.secondaryDark),
        padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(cornerRadiusMD),
            side: BorderSide(color: selected ? context.colours.tertiaryInfo : Colors.transparent, width: 1.5),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: spaceXXXXS),
            child: FaIcon(FontAwesomeIcons.solidCircleDot, size: textMD, color: colour),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(issue.title, style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500)),
                SizedBox(height: spaceXXXXS),
                Text(
                  ['#${issue.number}', issue.authorUsername, prRelativeTime(issue.createdAt)].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
                if (issue.labels.isNotEmpty) ...[
                  SizedBox(height: spaceXXXS),
                  Wrap(spacing: spaceXXXS, runSpacing: spaceXXXS, children: [for (final label in issue.labels) IssueLabelPill(label: label)]),
                ],
              ],
            ),
          ),
          if (issue.commentCount > 0)
            Padding(
              padding: EdgeInsets.only(left: spaceXS),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FaIcon(FontAwesomeIcons.solidComment, size: textSM, color: context.colours.tertiaryLight),
                  SizedBox(width: spaceXXXS),
                  Text('${issue.commentCount}', style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            Padding(
              padding: EdgeInsets.only(left: spaceXS),
              child: UiPill(
                issue.isOpen ? context.t.issueFilterOpen : context.t.issueFilterClosed,
                color: colour.withAlpha(35),
                textColor: colour,
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context, BoxConstraints constraints) => SingleChildScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    child: SizedBox(
      height: constraints.maxHeight,
      child: Center(
        child: _error
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.t.issuesNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD)),
                  SizedBox(height: spaceSM),
                  TextButton(
                    onPressed: _controller.refresh,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Text(context.t.retry.toUpperCase(), style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            : Text(context.t.issuesNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: spaceMD,
        right: spaceMD,
        top: spaceSM,
        bottom: spaceMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _searchBar(context)),
              SizedBox(width: spaceXS),
              _newButton(context),
            ],
          ),
          SizedBox(height: spaceXS),
          Align(alignment: Alignment.centerLeft, child: _segmented(context)),
          SizedBox(height: spaceSM),
          Expanded(
            child: OAuthFeatureListView<Issue>(
              controller: _controller,
              onRefresh: _refresh,
              itemBuilder: (context, issue) => _issueTile(context, issue, selected: widget.selectedNumber == issue.number),
              emptyBuilder: (context, constraints) => _emptyState(context, constraints),
              onItems: (items) {
                OAuthFeatureSuggestionStore.addAuthors(widget.remoteWebUrl, items.map((issue) => issue.authorUsername));
                OAuthFeatureSuggestionStore.addLabels(widget.remoteWebUrl, items.expand((issue) => issue.labels).map((label) => label.name));
              },
            ),
          ),
        ],
      ),
    );
  }
}
