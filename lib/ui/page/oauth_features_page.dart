import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/action_run.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/issue.dart';
import 'package:GitSync/type/pull_request.dart';
import 'package:GitSync/type/release.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/type/tag.dart';
import 'package:GitSync/ui/component/oauth_feature_strip.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_search_bar.dart';
import 'package:GitSync/ui/component/oauth_features_sidebar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/create_pr_page.dart';
import 'package:GitSync/ui/page/action_run_detail_page.dart';
import 'package:GitSync/ui/page/actions_page.dart';
import 'package:GitSync/ui/page/issue_detail_page.dart';
import 'package:GitSync/ui/page/issues_page.dart';
import 'package:GitSync/ui/page/pr_detail_page.dart';
import 'package:GitSync/ui/page/release_detail_page.dart';
import 'package:GitSync/ui/page/releases_page.dart';
import 'package:GitSync/ui/page/tags_page.dart';

class HomeOAuthFeatureStrip extends ConsumerWidget {
  const HomeOAuthFeatureStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(gitProviderProvider).valueOrNull ?? GitProvider.GITHUB;
    final authenticated = ref.watch(isAuthenticatedProvider).valueOrNull ?? false;
    final gitDirPath = ref.watch(gitDirPathProvider).valueOrNull;
    final webUrl = ref.watch(remoteUrlLinkProvider).valueOrNull?.$2;
    if (!provider.isOAuthProvider || !authenticated || gitDirPath == null || webUrl == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: spaceSM),
      child: OAuthFeatureStrip(
        onSelected: (feature) async {
          final credentials = await uiSettingsManager.getGitHttpAuthCredentials();
          if (!context.mounted || credentials.$2.isEmpty) return;
          final scoped = await uiSettingsManager.getBool(StorageKey.setman_githubScopedOauth);
          if (!context.mounted) return;
          await Navigator.of(context, rootNavigator: true).push(
            createOAuthFeaturesPageRoute(
              initialFeature: feature,
              gitProvider: provider,
              remoteWebUrl: webUrl,
              accessToken: credentials.$2,
              githubAppOauth: scoped,
            ),
          );
        },
      ),
    );
  }
}

class OAuthFeaturesPage extends ConsumerStatefulWidget {
  const OAuthFeaturesPage({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    this.initialFeature = ShowcaseFeature.pullRequests,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final ShowcaseFeature initialFeature;

  @override
  ConsumerState<OAuthFeaturesPage> createState() => _OAuthFeaturesPageState();
}

class _OAuthFeaturesPageState extends ConsumerState<OAuthFeaturesPage> with SingleTickerProviderStateMixin {
  late ShowcaseFeature _feature = ShowcaseFeature.uiAvailable.contains(widget.initialFeature)
      ? widget.initialFeature
      : ShowcaseFeature.uiAvailable.first;
  late final AnimationController _detailController = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
  late final CurvedAnimation _detailAnimation = CurvedAnimation(parent: _detailController, curve: Curves.easeInOutCubic);
  Object? _selectedItem;
  bool _openingDetail = false;
  bool _showDetailSpinner = false;

  @override
  void dispose() {
    OAuthFeatureListCache.clear();
    OAuthFeatureListQueryStore.clear();
    OAuthFeatureSuggestionStore.clear();
    _detailAnimation.dispose();
    _detailController.dispose();
    super.dispose();
  }

  void _selectFeature(ShowcaseFeature feature) => setState(() => _feature = feature);

  Future<void> _openDetail({required Object selected, required Route<dynamic> Function() routeBuilder}) async {
    if (_openingDetail) return;
    _openingDetail = true;
    setState(() {
      _selectedItem = selected;
      _showDetailSpinner = true;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      await _detailController.forward(from: 0);
    } catch (_) {
      _openingDetail = false;
      _showDetailSpinner = false;
      return;
    }
    if (!mounted) return;
    final result = await Navigator.of(context, rootNavigator: true).push(routeBuilder());
    if (!mounted) return;
    setState(() {
      _selectedItem = null;
      _showDetailSpinner = false;
      if (result is ShowcaseFeature) _feature = result;
    });
    try {
      await _detailController.reverse();
    } catch (_) {}
    _openingDetail = false;
  }

  Widget _featureContent(BuildContext context, {bool landscape = false}) {
    final feature = _feature;
    final selected = _selectedItem;
    return switch (feature) {
      ShowcaseFeature.pullRequests => PullRequestsList(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        selectedNumber: selected is PullRequest ? selected.number : null,
        onSelect: landscape
            ? (pr) => _openDetail(
                selected: pr,
                routeBuilder: () => createPrDetailPageRoute(
                  gitProvider: widget.gitProvider,
                  remoteWebUrl: widget.remoteWebUrl,
                  accessToken: widget.accessToken,
                  githubAppOauth: widget.githubAppOauth,
                  prNumber: pr.number,
                  prTitle: pr.title,
                  instant: MediaQuery.orientationOf(context) == Orientation.landscape,
                ),
              )
            : null,
        onFeatureSelected: _selectFeature,
      ),
      ShowcaseFeature.issues => IssuesList(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        selectedNumber: selected is Issue ? selected.number : null,
        onSelect: landscape
            ? (issue) => _openDetail(
                selected: issue,
                routeBuilder: () => createIssueDetailPageRoute(
                  gitProvider: widget.gitProvider,
                  remoteWebUrl: widget.remoteWebUrl,
                  accessToken: widget.accessToken,
                  githubAppOauth: widget.githubAppOauth,
                  issueNumber: issue.number,
                  issueTitle: issue.title,
                  instant: MediaQuery.orientationOf(context) == Orientation.landscape,
                ),
              )
            : null,
        onFeatureSelected: _selectFeature,
      ),
      ShowcaseFeature.actions => ActionsList(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        selectedRunId: selected is ActionRun ? selected.id : null,
        onSelect: landscape
            ? (run) => _openDetail(
                selected: run,
                routeBuilder: () => createActionRunDetailPageRoute(
                  gitProvider: widget.gitProvider,
                  remoteWebUrl: widget.remoteWebUrl,
                  accessToken: widget.accessToken,
                  githubAppOauth: widget.githubAppOauth,
                  run: run,
                  instant: MediaQuery.orientationOf(context) == Orientation.landscape,
                ),
              )
            : null,
        onFeatureSelected: _selectFeature,
      ),
      ShowcaseFeature.releases => ReleasesList(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        selectedReleaseId: selected is Release ? selected.id : null,
        onSelect: landscape
            ? (release) => _openDetail(
                selected: release,
                routeBuilder: () => createReleaseDetailPageRoute(
                  gitProvider: widget.gitProvider,
                  remoteWebUrl: widget.remoteWebUrl,
                  accessToken: widget.accessToken,
                  githubAppOauth: widget.githubAppOauth,
                  release: release,
                  instant: MediaQuery.orientationOf(context) == Orientation.landscape,
                ),
              )
            : null,
        onFeatureSelected: _selectFeature,
      ),
      ShowcaseFeature.tags => TagsList(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        selectedTagName: selected is Tag ? selected.name : null,
        onSelect: landscape
            ? (tag) => _openDetail(
                selected: tag,
                routeBuilder: () => createTagDetailPageRoute(
                  gitProvider: widget.gitProvider,
                  remoteWebUrl: widget.remoteWebUrl,
                  accessToken: widget.accessToken,
                  githubAppOauth: widget.githubAppOauth,
                  tag: tag,
                  instant: MediaQuery.orientationOf(context) == Orientation.landscape,
                ),
              )
            : null,
        onFeatureSelected: _selectFeature,
      ),
    };
  }

  Widget _landscapeBody(BuildContext context) {
    final sidebar = OAuthFeaturesSidebar(gitProvider: widget.gitProvider, selected: _feature, onSelected: _selectFeature);
    final list = _featureContent(context, landscape: true);
    return AnimatedBuilder(
      animation: _detailAnimation,
      child: list,
      builder: (context, listChild) {
        final t = _detailAnimation.value;
        final featureWidth = oauthFeaturesSidebarWidth(context);
        final listWidth = oauthFeatureListSidebarWidth(context);
        return LayoutBuilder(
          builder: (context, constraints) {
            final total = constraints.maxWidth;
            final listLeft = featureWidth * (1 - t);
            final listPaneWidth = ((total - featureWidth) * (1 - t)) + (listWidth * t);
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -featureWidth * t,
                  top: 0,
                  bottom: 0,
                  width: featureWidth,
                  child: IgnorePointer(
                    ignoring: _openingDetail || t > 0.01,
                    child: RepaintBoundary(child: sidebar),
                  ),
                ),
                Positioned(
                  left: listLeft,
                  top: 0,
                  bottom: 0,
                  width: listPaneWidth,
                  child: IgnorePointer(ignoring: _openingDetail, child: listChild),
                ),
                if (_showDetailSpinner)
                  Positioned(
                    left: listLeft + listPaneWidth,
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Opacity(
                      opacity: t,
                      child: Center(
                        child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: context.colours.primaryDark,
        surfaceTintColor: Colors.transparent,
        leading: oauthBackButton(context),
        title: Text(
          context.t.oauthFeaturesTitle,
          style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
        ),
      ),
      body: landscape
          ? _landscapeBody(context)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: spaceXS),
                  child: OAuthFeatureStrip(
                    padding: EdgeInsets.symmetric(horizontal: spaceMD),
                    selected: _feature,
                    features: ShowcaseFeature.uiAvailable,
                    onSelected: _selectFeature,
                  ),
                ),
                Expanded(child: _featureContent(context)),
              ],
            ),
    );
  }
}

class PullRequestsList extends ConsumerStatefulWidget {
  const PullRequestsList({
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
  final ValueChanged<PullRequest>? onSelect;
  final ValueChanged<ShowcaseFeature>? onFeatureSelected;

  @override
  ConsumerState<PullRequestsList> createState() => _PullRequestsListState();
}

class _PullRequestsListState extends ConsumerState<PullRequestsList> {
  final TextEditingController _searchController = TextEditingController();
  late OAuthFeatureListController<PullRequest> _controller;
  String _stateFilter = "open";
  Timer? _debounceTimer;

  bool get _error => _controller.error;

  @override
  void initState() {
    super.initState();
    final saved = OAuthFeatureListQueryStore.read(ShowcaseFeature.pullRequests, widget.remoteWebUrl);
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
      ShowcaseFeature.pullRequests,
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
    ShowcaseFeature.pullRequests,
    widget.remoteWebUrl,
    '$_stateFilter|${_searchController.text}',
  );

  void _loadPage(OAuthPageCallbacks<PullRequest> callbacks) {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);
    if (manager == null) {
      callbacks.onError();
      return;
    }
    final state = _stateFilter == "mine" ? "all" : _stateFilter;
    final authorFilter = _stateFilter == "mine" ? "@me" : null;
    manager.getPullRequests(
      widget.accessToken,
      owner,
      repo,
      state,
      authorFilter,
      null,
      null,
      _searchController.text.isEmpty ? null : _searchController.text,
      PrSortOption.newest.name,
      null,
      null,
      callbacks.onPage,
      callbacks.onNext,
      onError: callbacks.onError,
    );
  }

  OAuthFeatureListController<PullRequest> _attachController() => OAuthFeatureListCache.get<PullRequest>(
    key: _listKey,
    feature: ShowcaseFeature.pullRequests,
    loader: _loadPage,
  );

  void _applyQuery() {
    _saveQuery();
    final next = _attachController();
    next.ensureLoaded();
    if (!identical(next, _controller)) setState(() => _controller = next);
  }

  bool get _searchIncomplete => oauthSearchIncomplete(_searchController.text);

  void _onFilterChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && !_searchIncomplete) _applyQuery();
    });
  }

  Future<void> _refresh() async {
    _controller.refresh();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _openCreatePr() async {
    final result = await Navigator.of(context, rootNavigator: true).push(
      createCreatePrPageRoute(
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
      ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.pullRequests, 1);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.pullRequests, widget.remoteWebUrl);
    }
  }

  Future<void> _openPullRequest(PullRequest pr) async {
    if (widget.onSelect != null) {
      widget.onSelect!(pr);
      return;
    }
    final result = await Navigator.of(context, rootNavigator: true).push(
      createPrDetailPageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        prNumber: pr.number,
        prTitle: pr.title,
      ),
    );
    if (!mounted) return;
    if (result is ShowcaseFeature) {
      widget.onFeatureSelected?.call(result);
    }
  }

  List<String> _knownAuthors() => {
    ...OAuthFeatureSuggestionStore.authors(widget.remoteWebUrl),
    for (final pr in _controller.items)
      if (pr.authorUsername.isNotEmpty) pr.authorUsername,
  }.toList();

  List<String> _knownLabels() => {
    ...OAuthFeatureSuggestionStore.labels(widget.remoteWebUrl),
    for (final pr in _controller.items)
      for (final label in pr.labels) label.name,
  }.toList();

  List<OAuthSearchQualifier> _qualifiers(BuildContext context) => oauthPullRequestSearchQualifiers(
    context,
    authors: _knownAuthors,
    labels: _knownLabels,
  );

  Widget _searchBar(BuildContext context) => OAuthSearchBar(
    controller: _searchController,
    hintText: context.t.searchPullRequests,
    qualifiers: _qualifiers(context),
    onChanged: (_) {
      _saveQuery();
      setState(() {});
      _onFilterChanged();
    },
  );

  Widget _newButton(BuildContext context) => UiDashedBorder(
    color: context.colours.tertiaryLight.withValues(alpha: 0.6),
    radius: cornerRadiusMD.x,
    child: TextButton.icon(
      onPressed: _openCreatePr,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      icon: FaIcon(FontAwesomeIcons.plus, size: textSM, color: context.colours.primaryLight),
      label: Text(
        context.t.newLabel.toUpperCase(),
        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w900),
      ),
    ),
  );

  Widget _segmented(BuildContext context) {
    final options = [
      ('open', context.t.issueFilterOpen),
      ('closed', context.t.issueFilterClosed),
      ('mine', context.t.mine),
    ];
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

  Widget _prTile(BuildContext context, PullRequest pr, {bool selected = false}) {
    final colour = prStateColour(context, pr.state, draft: pr.isDraft);
    return TextButton(
      onPressed: () => _openPullRequest(pr),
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
            child: FaIcon(prStateIcon(pr.state, draft: pr.isDraft), size: textMD, color: colour),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pr.title,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: spaceXXXXS),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        ['#${pr.number}', pr.authorUsername, prRelativeTime(pr.createdAt)].join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                      ),
                    ),
                    if (pr.checkStatus != CheckStatus.none) ...[
                      SizedBox(width: spaceXXXS),
                      FaIcon(
                        pr.checkStatus == CheckStatus.success
                            ? FontAwesomeIcons.solidCircleCheck
                            : pr.checkStatus == CheckStatus.failure
                            ? FontAwesomeIcons.solidCircleXmark
                            : FontAwesomeIcons.solidClock,
                        size: textXS,
                        color: pr.checkStatus == CheckStatus.success
                            ? context.colours.tertiaryPositive
                            : pr.checkStatus == CheckStatus.failure
                            ? context.colours.tertiaryNegative
                            : context.colours.tertiaryWarning,
                      ),
                    ],
                  ],
                ),
                if (pr.labels.isNotEmpty) ...[
                  SizedBox(height: spaceXXXS),
                  Wrap(
                    spacing: spaceXXXS,
                    runSpacing: spaceXXXS,
                    children: [for (final label in pr.labels) IssueLabelPill(label: label)],
                  ),
                ],
              ],
            ),
          ),
          if (pr.commentCount > 0)
            Padding(
              padding: EdgeInsets.only(left: spaceXS),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FaIcon(FontAwesomeIcons.solidComment, size: textSM, color: context.colours.tertiaryLight),
                  SizedBox(width: spaceXXXS),
                  Text(
                    '${pr.commentCount}',
                    style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: EdgeInsets.only(left: spaceXS),
              child: UiPill(
                prStateLabel(context, pr.state, draft: pr.isDraft),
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
                  Text(
                    context.t.pullRequestsNotFound.toUpperCase(),
                    style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD),
                  ),
                  SizedBox(height: spaceSM),
                  TextButton(
                    onPressed: _controller.refresh,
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
              )
            : Text(
                context.t.pullRequestsNotFound.toUpperCase(),
                style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG),
              ),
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
            child: OAuthFeatureListView<PullRequest>(
              controller: _controller,
              onRefresh: _refresh,
              itemBuilder: (context, pr) => _prTile(context, pr, selected: widget.selectedNumber == pr.number),
              emptyBuilder: (context, constraints) => _emptyState(context, constraints),
              onItems: (items) {
                OAuthFeatureSuggestionStore.addAuthors(widget.remoteWebUrl, items.map((pr) => pr.authorUsername));
                OAuthFeatureSuggestionStore.addLabels(widget.remoteWebUrl, items.expand((pr) => pr.labels).map((label) => label.name));
              },
            ),
          ),
        ],
      ),
    );
  }
}

Route createOAuthFeaturesPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
  ShowcaseFeature initialFeature = ShowcaseFeature.pullRequests,
}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: pull_requests_page),
    pageBuilder: (context, animation, secondaryAnimation) => OAuthFeaturesPage(
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      accessToken: accessToken,
      githubAppOauth: githubAppOauth,
      initialFeature: initialFeature,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
  );
}
