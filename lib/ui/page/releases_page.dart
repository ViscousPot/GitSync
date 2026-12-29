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
import 'package:GitSync/type/release.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/create_release_page.dart';
import 'package:GitSync/ui/page/release_detail_page.dart';

class ReleasesList extends ConsumerStatefulWidget {
  const ReleasesList({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  ConsumerState<ReleasesList> createState() => _ReleasesListState();
}

class _ReleasesListState extends ConsumerState<ReleasesList> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<Release> _releases = [];
  bool _loading = true;
  bool _error = false;
  Function()? _loadNextPage;
  int _fetchGeneration = 0;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchReleases();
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

  void _fetchReleases() {
    final generation = ++_fetchGeneration;
    setState(() {
      _releases.clear();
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
    manager.getReleases(
      widget.accessToken,
      owner,
      repo,
      (releases) {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _releases.addAll(releases);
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

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 200), () {
      if (mounted) setState(() {});
    });
  }

  Future<void> _openRelease(Release release) async {
    await Navigator.of(context, rootNavigator: true).push(
      createReleaseDetailPageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        release: release,
      ),
    );
    if (!mounted) return;
    _fetchReleases();
    ref.invalidate(featureCountsProvider);
  }

  Future<void> _openCreateRelease() async {
    final result = await Navigator.of(context, rootNavigator: true).push(
      createCreateReleasePageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
      ),
    );
    if (!mounted) return;
    if (result == true) _fetchReleases();
    ref.invalidate(featureCountsProvider);
  }

  List<Release> get _visibleReleases {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _releases;
    return _releases
        .where(
          (release) =>
              release.name.toLowerCase().contains(query) ||
              release.tagName.toLowerCase().contains(query) ||
              release.description.toLowerCase().contains(query),
        )
        .toList();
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
        hintText: context.t.searchReleases,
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
        _onSearchChanged();
      },
    ),
  );

  Widget _newButton(BuildContext context) => UiDashedBorder(
    color: context.colours.tertiaryLight.withValues(alpha: 0.6),
    radius: cornerRadiusMD.x,
    child: TextButton.icon(
      onPressed: _openCreateRelease,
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

  Widget _releaseTile(BuildContext context, Release release) {
    final title = release.name.isNotEmpty ? release.name : release.tagName;
    final statusLabel = release.isLatest ? context.t.latest : release.isDraft ? context.t.draft : release.isPrerelease ? context.t.preRelease : null;
    final statusColour = release.isLatest
        ? context.colours.tertiaryPositive
        : release.isPrerelease
        ? context.colours.tertiaryWarning
        : context.colours.secondaryLight;
    return TextButton(
      onPressed: () => _openRelease(release),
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
            child: FaIcon(FontAwesomeIcons.rocket, size: textMD, color: context.colours.secondaryLight),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500)),
                SizedBox(height: spaceXXXXS),
                Text(
                  [if (release.authorUsername.isNotEmpty) release.authorUsername, prRelativeTime(release.createdAt), release.tagName].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
              ],
            ),
          ),
          if (statusLabel != null)
            Padding(
              padding: EdgeInsets.only(left: spaceXS),
              child: UiPill(statusLabel, color: statusColour.withAlpha(35), textColor: statusColour),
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
                  Text(context.t.releasesNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD)),
                  SizedBox(height: spaceSM),
                  TextButton(
                    onPressed: _fetchReleases,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Text(context.t.retry.toUpperCase(), style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            : Text(context.t.releasesNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final visible = _visibleReleases;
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
          SizedBox(height: spaceSM),
          Expanded(
            child: RefreshIndicator(
              color: context.colours.tertiaryDark,
              onRefresh: () async {
                _fetchReleases();
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: visible.isEmpty && !_loading
                  ? LayoutBuilder(builder: (context, constraints) => _emptyState(context, constraints))
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: visible.length + (_loading || _loadNextPage != null ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= visible.length) {
                          return Padding(
                            padding: EdgeInsets.all(spaceMD),
                            child: Center(child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS)),
                          );
                        }
                        return Padding(padding: EdgeInsets.only(bottom: spaceXS), child: _releaseTile(context, visible[index]));
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
