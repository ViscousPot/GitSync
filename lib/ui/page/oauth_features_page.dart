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
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/pull_request.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/ui/component/oauth_feature_strip.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/create_pr_page.dart';
import 'package:GitSync/ui/page/actions_page.dart';
import 'package:GitSync/ui/page/issues_page.dart';
import 'package:GitSync/ui/page/pr_detail_page.dart';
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
          ref.invalidate(featureCountsProvider);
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

class _OAuthFeaturesPageState extends ConsumerState<OAuthFeaturesPage> {
  late ShowcaseFeature _feature = ShowcaseFeature.uiAvailable.contains(widget.initialFeature)
      ? widget.initialFeature
      : ShowcaseFeature.uiAvailable.first;

  void _selectFeature(ShowcaseFeature feature) => setState(() => _feature = feature);

  Widget _sidebarItem(BuildContext context, ShowcaseFeature item, int? count) {
    final selected = item == _feature;
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXS),
      child: Material(
        color: selected ? context.colours.secondaryInfo.withAlpha(60) : context.colours.secondaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(cornerRadiusMD),
          side: BorderSide(color: selected ? context.colours.tertiaryInfo : Colors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _selectFeature(item),
          child: Padding(
            padding: EdgeInsets.all(spaceSM),
            child: Row(
              children: [
                FaIcon(item.icon, size: textLG, color: selected ? context.colours.tertiaryInfo : context.colours.secondaryLight),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Text(
                    item.labelForProvider(context, widget.gitProvider).toUpperCase(),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                ),
                if (count != null) UiPill('$count'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featureContent(BuildContext context) => switch (_feature) {
    ShowcaseFeature.pullRequests => PullRequestsList(
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      accessToken: widget.accessToken,
      githubAppOauth: widget.githubAppOauth,
    ),
    ShowcaseFeature.issues => IssuesList(
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      accessToken: widget.accessToken,
      githubAppOauth: widget.githubAppOauth,
    ),
    ShowcaseFeature.actions => ActionsList(
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      accessToken: widget.accessToken,
      githubAppOauth: widget.githubAppOauth,
    ),
    ShowcaseFeature.releases => ReleasesList(
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      accessToken: widget.accessToken,
      githubAppOauth: widget.githubAppOauth,
    ),
    ShowcaseFeature.tags => TagsList(
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      accessToken: widget.accessToken,
      githubAppOauth: widget.githubAppOauth,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final counts = ref.watch(featureCountsProvider).valueOrNull ?? const <ShowcaseFeature, int?>{};
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: context.colours.primaryDark,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
        ),
        title: Text(
          context.t.oauthFeaturesTitle,
          style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
        ),
      ),
      body: landscape
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: (MediaQuery.sizeOf(context).width * 0.30).clamp(220.0, 300.0),
                  child: ListView(
                    padding: EdgeInsets.only(left: spaceMD, right: spaceXS, top: spaceSM, bottom: spaceMD),
                    children: [
                      for (final item in ShowcaseFeature.uiAvailable) _sidebarItem(context, item, item.hasCount ? counts[item] : null),
                    ],
                  ),
                ),
                Expanded(child: _featureContent(context)),
              ],
            )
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
  const PullRequestsList({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  ConsumerState<PullRequestsList> createState() => _PullRequestsListState();
}

class _PullRequestsListState extends ConsumerState<PullRequestsList> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<PullRequest> _pullRequests = [];
  bool _loading = true;
  bool _error = false;
  Function()? _loadNextPage;
  String _stateFilter = "open";
  int _fetchGeneration = 0;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchPullRequests();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  (String, String) _parseOwnerRepo() {
    final segments = Uri.parse(widget.remoteWebUrl).pathSegments;
    return (segments[0], segments[1].replaceAll(RegExp(r'\.git$'), ''));
  }

  void _fetchPullRequests() {
    final generation = ++_fetchGeneration;
    setState(() {
      _pullRequests.clear();
      _loading = true;
      _error = false;
      _loadNextPage = null;
    });

    final (owner, repo) = _parseOwnerRepo();
    final manager = GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);
    if (manager == null) {
      setState(() => _loading = false);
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
      (prs) {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _pullRequests.addAll(prs);
          _loading = false;
        });
      },
      (nextPage) {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _loadNextPage = nextPage;
          _loading = false;
        });
        if (nextPage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || generation != _fetchGeneration) return;
            if (!_scrollController.hasClients) return;
            if (_scrollController.position.maxScrollExtent <= 0 && _loadNextPage != null) {
              final next = _loadNextPage;
              _loadNextPage = null;
              setState(() => _loading = true);
              next?.call();
            }
          });
        }
      },
      onError: () {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _error = true;
          _loading = false;
        });
      },
    );
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (_loadNextPage != null) {
        final next = _loadNextPage;
        _loadNextPage = null;
        setState(() => _loading = true);
        next?.call();
      }
    }
  }

  void _onFilterChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) _fetchPullRequests();
    });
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
    if (result == true) _fetchPullRequests();
    ref.invalidate(featureCountsProvider);
  }

  Future<void> _openPullRequest(PullRequest pr) async {
    await Navigator.of(context, rootNavigator: true).push(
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
    _fetchPullRequests();
    ref.invalidate(featureCountsProvider);
  }

  Widget _searchBar(BuildContext context) => Container(
    height: 44,
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    alignment: Alignment.center,
    child: TextField(
      contextMenuBuilder: globalContextMenuBuilder,
      controller: _searchController,
      maxLines: 1,
      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
      decoration: InputDecoration(
        filled: false,
        border: InputBorder.none,
        hintText: context.t.searchPullRequests,
        hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: spaceSM, right: spaceXS),
          child: FaIcon(FontAwesomeIcons.magnifyingGlass, size: textSM, color: context.colours.tertiaryLight),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                padding: EdgeInsets.only(right: spaceSM),
                constraints: BoxConstraints(),
                onPressed: () {
                  _searchController.clear();
                  _onFilterChanged();
                  setState(() {});
                },
                icon: FaIcon(FontAwesomeIcons.xmark, size: textSM, color: context.colours.tertiaryLight),
              ),
        suffixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
      onChanged: (_) {
        setState(() {});
        _onFilterChanged();
      },
    ),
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
                _fetchPullRequests();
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

  Widget _prTile(BuildContext context, PullRequest pr) {
    final colour = prStateColour(context, pr.state, draft: pr.isDraft);
    return TextButton(
      onPressed: () => _openPullRequest(pr),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
        padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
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
                    onPressed: _fetchPullRequests,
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
      padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceMD),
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
            child: RefreshIndicator(
              color: context.colours.tertiaryDark,
              onRefresh: () async {
                _fetchPullRequests();
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: _pullRequests.isEmpty && !_loading
                  ? LayoutBuilder(builder: (context, constraints) => _emptyState(context, constraints))
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _pullRequests.length + (_loading || _loadNextPage != null ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= _pullRequests.length) {
                          return Padding(
                            padding: EdgeInsets.all(spaceMD),
                            child: Center(
                              child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
                            ),
                          );
                        }
                        return Padding(
                          padding: EdgeInsets.only(bottom: spaceXS),
                          child: _prTile(context, _pullRequests[index]),
                        );
                      },
                    ),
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
