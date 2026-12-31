import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/type/tag.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_search_bar.dart';
import 'package:GitSync/ui/component/oauth_features_sidebar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/diff_view.dart' as DiffViewDialog;
import 'package:GitSync/ui/page/create_release_page.dart';
import 'package:GitSync/ui/page/create_tag_page.dart';

class TagsList extends ConsumerStatefulWidget {
  const TagsList({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    this.embedded = false,
    this.selectedTagName,
    this.onSelect,
    this.onFeatureSelected,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final bool embedded;
  final String? selectedTagName;
  final ValueChanged<Tag>? onSelect;
  final ValueChanged<ShowcaseFeature>? onFeatureSelected;

  @override
  ConsumerState<TagsList> createState() => _TagsListState();
}

class _TagsListState extends ConsumerState<TagsList> {
  final TextEditingController _searchController = TextEditingController();
  late OAuthFeatureListController<Tag> _controller;

  List<Tag> get _tags => _controller.items;
  bool get _error => _controller.error;

  @override
  void initState() {
    super.initState();
    final saved = OAuthFeatureListQueryStore.read(ShowcaseFeature.tags, widget.remoteWebUrl);
    if (saved != null) {
      _searchController.text = saved.search;
    }
    _controller = _attachController();
    _controller.ensureLoaded();
  }

  void _saveQuery() => OAuthFeatureListQueryStore.save(ShowcaseFeature.tags, widget.remoteWebUrl, filter: '', search: _searchController.text);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _listKey => OAuthFeatureListCache.key(ShowcaseFeature.tags, widget.remoteWebUrl);

  void _loadPage(OAuthPageCallbacks<Tag> callbacks) {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);
    if (manager == null) {
      callbacks.onError();
      return;
    }
    manager.getTags(widget.accessToken, owner, repo, callbacks.onPage, callbacks.onNext, onError: callbacks.onError);
  }

  OAuthFeatureListController<Tag> _attachController() =>
      OAuthFeatureListCache.get<Tag>(key: _listKey, feature: ShowcaseFeature.tags, loader: _loadPage);

  Future<void> _refresh() async {
    _controller.refresh();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _openCreateTag() async {
    final result = await Navigator.of(context, rootNavigator: true).push(
      createCreateTagPageRoute(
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
      ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.tags, 1);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.tags, widget.remoteWebUrl);
    }
  }

  Future<void> _showTagSheet(Tag tag) async {
    if (widget.onSelect != null) {
      widget.onSelect!(tag);
      return;
    }
    if (MediaQuery.orientationOf(context) == Orientation.landscape) {
      final result = await Navigator.of(context, rootNavigator: true).push(
        createTagDetailPageRoute(
          gitProvider: widget.gitProvider,
          remoteWebUrl: widget.remoteWebUrl,
          accessToken: widget.accessToken,
          githubAppOauth: widget.githubAppOauth,
          tag: tag,
        ),
      );
      if (!mounted) return;
      if (result is ShowcaseFeature) {
        widget.onFeatureSelected?.call(result);
      }
      return;
    }
    final action = await showUiSheet<String>(context, builder: (sheetContext) => _TagSheet(tag: tag));
    if (action == null || !mounted) return;
    await _handleTagAction(tag, action);
  }

  Future<void> _handleTagAction(Tag tag, String action) async {
    final outcome = await _TagActions(
      ref: ref,
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      accessToken: widget.accessToken,
      githubAppOauth: widget.githubAppOauth,
    ).run(context, tag, action);
    if (!mounted) return;
    if (outcome.feature != null) {
      widget.onFeatureSelected?.call(outcome.feature!);
    }
  }

  List<Tag> get _visibleTags {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _tags;
    return _tags.where((tag) => tag.name.toLowerCase().contains(query) || tag.sha.toLowerCase().contains(query)).toList();
  }

  Widget _searchBar(BuildContext context) => OAuthSearchBar(
    controller: _searchController,
    hintText: context.t.searchTags,
    onChanged: (_) {
      _saveQuery();
      setState(() {});
    },
  );

  Widget _newButton(BuildContext context) => UiDashedBorder(
    color: context.colours.tertiaryLight.withValues(alpha: 0.6),
    radius: cornerRadiusMD.x,
    child: TextButton.icon(
      onPressed: _openCreateTag,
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

  Widget _tagTile(BuildContext context, Tag tag, {bool selected = false}) {
    final shortSha = tag.sha.length >= 7 ? tag.sha.substring(0, 7) : tag.sha;
    return TextButton(
      onPressed: () => _showTagSheet(tag),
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
            child: FaIcon(FontAwesomeIcons.tag, size: textMD, color: context.colours.secondaryLight),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag.name,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: spaceXXXXS),
                Text(
                  [if (tag.authorUsername.isNotEmpty) tag.authorUsername, prRelativeTime(tag.createdAt), shortSha].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
              ],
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
                    context.t.tagsNotFound.toUpperCase(),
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
                context.t.tagsNotFound.toUpperCase(),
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
          SizedBox(height: spaceSM),
          Expanded(
            child: OAuthFeatureListView<Tag>(
              controller: _controller,
              filter: (_) => _visibleTags,
              onRefresh: _refresh,
              itemBuilder: (context, tag) => _tagTile(context, tag, selected: widget.selectedTagName == tag.name),
              emptyBuilder: (context, constraints) => _emptyState(context, constraints),
            ),
          ),
        ],
      ),
    );
  }
}

typedef _TagActionOutcome = ({ShowcaseFeature? feature, bool deleted});

class _TagActions {
  const _TagActions({
    required this.ref,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
  });

  final WidgetRef ref;
  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  Future<_TagActionOutcome> run(BuildContext context, Tag tag, String action) async {
    const none = (feature: null as ShowcaseFeature?, deleted: false);
    final (owner, repo) = parseOwnerRepo(remoteWebUrl);
    final manager = GitProviderManager.getGitProviderManager(gitProvider, githubAppOauth);
    if (manager == null) return none;
    switch (action) {
      case 'view_commit':
        try {
          await GitManager.fetchRemote();
        } catch (_) {}
        if (!context.mounted) return none;
        await DiffViewDialog.showDialog(
          context,
          [],
          (tag.sha, '${tag.sha}^'),
          tag.sha.length >= 7 ? tag.sha.substring(0, 7) : tag.sha,
          null,
          tags: [tag.name],
        );
        return none;
      case 'create_release':
        final result = await Navigator.of(context, rootNavigator: true).push(
          createCreateReleasePageRoute(
            gitProvider: gitProvider,
            remoteWebUrl: remoteWebUrl,
            accessToken: accessToken,
            githubAppOauth: githubAppOauth,
            initialTagName: tag.name,
          ),
        );
        if (result is ShowcaseFeature) return (feature: result, deleted: false);
        if (result == true) {
          ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.releases, 1);
          OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.releases, remoteWebUrl);
        }
        return none;
      case 'push_tag':
        final (ok, error) = await manager.createTagRef(accessToken, owner, repo, tag.name, tag.sha);
        if (!context.mounted) return none;
        Fluttertoast.showToast(
          msg: ok ? context.t.tagPushed : (error != null && error.isNotEmpty ? '${context.t.tagPushFailed}: $error' : context.t.tagPushFailed),
          toastLength: ok ? Toast.LENGTH_SHORT : Toast.LENGTH_LONG,
          gravity: null,
        );
        if (ok) {
          ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.tags, 1);
          OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.tags, remoteWebUrl);
        }
        return none;
      case 'delete_tag':
        final confirmed = await showUiSheet<bool>(
          context,
          builder: (sheetContext) => UiSheetFrame(
            title: sheetContext.t.tagDelete,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sprintf(sheetContext.t.tagDeleteConfirm, [tag.name]),
                  style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: spaceMD),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                        style: ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(sheetContext.colours.secondaryDark),
                          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
                          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                        ),
                        child: Text(
                          sheetContext.t.cancel.toUpperCase(),
                          style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    SizedBox(width: spaceXS),
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                        style: ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(sheetContext.colours.secondaryNegative),
                          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
                          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                        ),
                        child: Text(
                          sheetContext.t.delete.toUpperCase(),
                          style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        if (confirmed != true || !context.mounted) return none;
        final (ok, error) = await manager.deleteTagRef(accessToken, owner, repo, tag.name);
        if (!context.mounted) return none;
        Fluttertoast.showToast(
          msg: ok ? context.t.tagDeleted : (error != null && error.isNotEmpty ? '${context.t.tagDeleteFailed}: $error' : context.t.tagDeleteFailed),
          toastLength: ok ? Toast.LENGTH_SHORT : Toast.LENGTH_LONG,
          gravity: null,
        );
        if (ok) {
          ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.tags, -1);
          OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.tags, remoteWebUrl);
          return (feature: null, deleted: true);
        }
        return none;
    }
    return none;
  }
}

class _TagDetailsContent extends StatelessWidget {
  const _TagDetailsContent({required this.tag, required this.onAction, this.showHeader = true});

  final Tag tag;
  final ValueChanged<String> onAction;
  final bool showHeader;

  Widget _actionButton(BuildContext context, String value, FaIconData icon, String label, Color colour) => Padding(
    padding: EdgeInsets.only(bottom: spaceXXXS),
    child: TextButton.icon(
      onPressed: () => onAction(value),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
        alignment: Alignment.centerLeft,
        padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      icon: FaIcon(icon, size: textMD, color: colour),
      label: Text(
        label.toUpperCase(),
        style: TextStyle(color: colour, fontSize: textSM, fontWeight: FontWeight.bold),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shortSha = tag.sha.length >= 7 ? tag.sha.substring(0, 7) : tag.sha;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeader) ...[
          Row(
            children: [
              FaIcon(FontAwesomeIcons.tag, size: textLG, color: context.colours.secondaryLight),
              SizedBox(width: spaceSM),
              Expanded(
                child: Text(
                  tag.name,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                ),
              ),
              UiPill(shortSha, icon: FontAwesomeIcons.codeCommit),
            ],
          ),
          SizedBox(height: spaceXXXS),
          Text(
            sprintf(context.t.taggedBy, [tag.authorUsername.isEmpty ? shortSha : tag.authorUsername, prRelativeTime(tag.createdAt)]),
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: spaceSM),
        ],
        if (tag.message != null && tag.message!.trim().isNotEmpty) ...[
          Container(
            padding: EdgeInsets.all(spaceSM),
            decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
            child: prMarkdown(context, tag.message!),
          ),
          SizedBox(height: spaceSM),
        ],
        _actionButton(context, 'view_commit', FontAwesomeIcons.codeCommit, context.t.viewCommit, context.colours.primaryLight),
        _actionButton(context, 'create_release', FontAwesomeIcons.rocket, context.t.createRelease, context.colours.primaryLight),
        _actionButton(context, 'push_tag', FontAwesomeIcons.arrowUpFromBracket, context.t.pushTag, context.colours.primaryLight),
        _actionButton(context, 'delete_tag', FontAwesomeIcons.trash, context.t.tagDelete, context.colours.tertiaryNegative),
      ],
    );
  }
}

class TagDetailPage extends ConsumerStatefulWidget {
  const TagDetailPage({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    required this.tag,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final Tag tag;

  @override
  ConsumerState<TagDetailPage> createState() => _TagDetailPageState();
}

class _TagDetailPageState extends ConsumerState<TagDetailPage> {
  late Tag _tag = widget.tag;

  Future<void> _action(String action) async {
    final outcome = await _TagActions(
      ref: ref,
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      accessToken: widget.accessToken,
      githubAppOauth: widget.githubAppOauth,
    ).run(context, _tag, action);
    if (!mounted) return;
    if (outcome.feature != null) {
      Navigator.of(context).pop(outcome.feature);
      return;
    }
    if (outcome.deleted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: context.colours.primaryDark,
        surfaceTintColor: Colors.transparent,
        leading: oauthBackButton(context),
        title: Text(
          _tag.name,
          style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
        ),
      ),
      body: oauthFeatureSplitBody(
        context: context,
        sidebar: TagsList(
          gitProvider: widget.gitProvider,
          remoteWebUrl: widget.remoteWebUrl,
          accessToken: widget.accessToken,
          githubAppOauth: widget.githubAppOauth,
          embedded: true,
          selectedTagName: _tag.name,
          onSelect: (tag) => setState(() => _tag = tag),
          onFeatureSelected: (feature) => Navigator.of(context).pop(feature),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceLG),
            children: [_TagDetailsContent(tag: _tag, onAction: _action)],
          ),
        ),
      ),
    );
  }
}

Route createTagDetailPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
  required Tag tag,
  bool instant = false,
}) {
  return oauthFeaturePageRoute(
    settings: const RouteSettings(name: "tag_detail_page"),
    pageBuilder: (context) => TagDetailPage(gitProvider: gitProvider, remoteWebUrl: remoteWebUrl, accessToken: accessToken, githubAppOauth: githubAppOauth, tag: tag),
    instant: instant,
  );
}

class _TagSheet extends StatelessWidget {
  const _TagSheet({required this.tag});

  final Tag tag;

  @override
  Widget build(BuildContext context) {
    final shortSha = tag.sha.length >= 7 ? tag.sha.substring(0, 7) : tag.sha;
    return UiSheetFrame(
      title: tag.name,
      titleLeading: FaIcon(FontAwesomeIcons.tag, size: textLG, color: context.colours.secondaryLight),
      titleTrailing: UiPill(shortSha, icon: FontAwesomeIcons.codeCommit),
      subtitle: sprintf(context.t.taggedBy, [tag.authorUsername.isEmpty ? shortSha : tag.authorUsername, prRelativeTime(tag.createdAt)]),
      child: _TagDetailsContent(tag: tag, showHeader: false, onAction: (value) => Navigator.of(context).pop(value)),
    );
  }
}
