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
import 'package:GitSync/type/release.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_search_bar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/create_release_page.dart';
import 'package:GitSync/ui/page/release_detail_page.dart';

class ReleasesList extends ConsumerStatefulWidget {
  const ReleasesList({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    this.embedded = false,
    this.selectedReleaseId,
    this.onSelect,
    this.onFeatureSelected,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final bool embedded;
  final int? selectedReleaseId;
  final ValueChanged<Release>? onSelect;
  final ValueChanged<ShowcaseFeature>? onFeatureSelected;

  @override
  ConsumerState<ReleasesList> createState() => _ReleasesListState();
}

class _ReleasesListState extends ConsumerState<ReleasesList> {
  final TextEditingController _searchController = TextEditingController();
  late OAuthFeatureListController<Release> _controller;

  List<Release> get _releases => _controller.items;
  bool get _error => _controller.error;

  @override
  void initState() {
    super.initState();
    final saved = OAuthFeatureListQueryStore.read(ShowcaseFeature.releases, widget.remoteWebUrl);
    if (saved != null) {
      
      _searchController.text = saved.search;
    }
    _controller = _attachController();
    _controller.ensureLoaded();
  }

  void _saveQuery() => OAuthFeatureListQueryStore.save(
    ShowcaseFeature.releases,
    widget.remoteWebUrl,
    filter: '',
    search: _searchController.text,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _listKey => OAuthFeatureListCache.key(ShowcaseFeature.releases, widget.remoteWebUrl);

  void _loadPage(OAuthPageCallbacks<Release> callbacks) {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);
    if (manager == null) {
      callbacks.onError();
      return;
    }
    manager.getReleases(widget.accessToken, owner, repo, callbacks.onPage, callbacks.onNext, onError: callbacks.onError);
  }

  OAuthFeatureListController<Release> _attachController() => OAuthFeatureListCache.get<Release>(
    key: _listKey,
    feature: ShowcaseFeature.releases,
    loader: _loadPage,
  );

  Future<void> _refresh() async {
    _controller.refresh();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _openRelease(Release release) async {
    if (widget.onSelect != null) {
      widget.onSelect!(release);
      return;
    }
    final result = await Navigator.of(context, rootNavigator: true).push(
      createReleaseDetailPageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        release: release,
      ),
    );
    if (!mounted) return;
    if (result is ShowcaseFeature) {
      widget.onFeatureSelected?.call(result);
    }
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
    if (result is ShowcaseFeature) {
      widget.onFeatureSelected?.call(result);
      return;
    }
    if (result == true) {
      ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.releases, 1);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.releases, widget.remoteWebUrl);
    }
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

  Widget _searchBar(BuildContext context) => OAuthSearchBar(
    controller: _searchController,
    hintText: context.t.searchReleases,
    onChanged: (_) {
      _saveQuery();
      setState(() {});
    },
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

  Widget _releaseTile(BuildContext context, Release release, {bool selected = false}) {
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
            : Text(context.t.releasesNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG)),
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
          SizedBox(height: spaceSM),
          Expanded(
            child: OAuthFeatureListView<Release>(
              controller: _controller,
              onRefresh: _refresh,
              itemBuilder: (context, release) => _releaseTile(context, release, selected: widget.selectedReleaseId == release.id),
              emptyBuilder: (context, constraints) => _emptyState(context, constraints),
              filter: (_) => _visibleReleases,
            ),
          ),
        ],
      ),
    );
  }
}
