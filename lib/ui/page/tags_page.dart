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
import 'package:GitSync/type/tag.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/diff_view.dart' as DiffViewDialog;
import 'package:GitSync/ui/page/create_release_page.dart';
import 'package:GitSync/ui/page/create_tag_page.dart';

class TagsList extends ConsumerStatefulWidget {
  const TagsList({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  ConsumerState<TagsList> createState() => _TagsListState();
}

class _TagsListState extends ConsumerState<TagsList> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<Tag> _tags = [];
  bool _loading = true;
  bool _error = false;
  Function()? _loadNextPage;
  int _fetchGeneration = 0;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchTags();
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

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  void _fetchTags() {
    final generation = ++_fetchGeneration;
    setState(() {
      _tags.clear();
      _loading = true;
      _error = false;
      _loadNextPage = null;
    });
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      setState(() => _loading = false);
      return;
    }
    manager.getTags(
      widget.accessToken,
      owner,
      repo,
      (tags) {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _tags.addAll(tags);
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
    if (result == true) _fetchTags();
    ref.invalidate(featureCountsProvider);
  }

  Future<void> _showTagSheet(Tag tag) async {
    final action = await showUiSheet<String>(
      context,
      builder: (sheetContext) => _TagSheet(tag: tag),
    );
    if (action == null || !mounted) return;
    await _handleTagAction(tag, action);
  }

  Future<void> _handleTagAction(Tag tag, String action) async {
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) return;
    switch (action) {
      case 'view_commit':
        try {
          await GitManager.fetchRemote();
        } catch (_) {}
        if (!mounted) return;
        await DiffViewDialog.showDialog(
          context,
          [],
          (tag.sha, '${tag.sha}^'),
          tag.sha.length >= 7 ? tag.sha.substring(0, 7) : tag.sha,
          null,
          tags: [tag.name],
        );
      case 'create_release':
        final result = await Navigator.of(context, rootNavigator: true).push(
          createCreateReleasePageRoute(
            gitProvider: widget.gitProvider,
            remoteWebUrl: widget.remoteWebUrl,
            accessToken: widget.accessToken,
            githubAppOauth: widget.githubAppOauth,
            initialTagName: tag.name,
          ),
        );
        if (!mounted) return;
        if (result == true) _fetchTags();
        ref.invalidate(featureCountsProvider);
      case 'push_tag':
        final (ok, error) = await manager.createTagRef(widget.accessToken, owner, repo, tag.name, tag.sha);
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: ok ? context.t.tagPushed : (error != null && error.isNotEmpty ? '${context.t.tagPushFailed}: $error' : context.t.tagPushFailed),
          toastLength: ok ? Toast.LENGTH_SHORT : Toast.LENGTH_LONG,
          gravity: null,
        );
        if (ok) _fetchTags();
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
                        child: Text(sheetContext.t.cancel.toUpperCase(), style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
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
                        child: Text(sheetContext.t.delete.toUpperCase(), style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        if (confirmed != true || !mounted) return;
        final (ok, error) = await manager.deleteTagRef(widget.accessToken, owner, repo, tag.name);
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: ok ? context.t.tagDeleted : (error != null && error.isNotEmpty ? '${context.t.tagDeleteFailed}: $error' : context.t.tagDeleteFailed),
          toastLength: ok ? Toast.LENGTH_SHORT : Toast.LENGTH_LONG,
          gravity: null,
        );
        if (ok) {
          _fetchTags();
          ref.invalidate(featureCountsProvider);
        }
    }
  }

  List<Tag> get _visibleTags {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _tags;
    return _tags.where((tag) => tag.name.toLowerCase().contains(query) || tag.sha.toLowerCase().contains(query)).toList();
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
        hintText: context.t.searchTags,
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
      onPressed: _openCreateTag,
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

  Widget _tagTile(BuildContext context, Tag tag) {
    final shortSha = tag.sha.length >= 7 ? tag.sha.substring(0, 7) : tag.sha;
    return TextButton(
      onPressed: () => _showTagSheet(tag),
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
            child: FaIcon(FontAwesomeIcons.tag, size: textMD, color: context.colours.secondaryLight),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tag.name, style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500)),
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
                  Text(context.t.tagsNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD)),
                  SizedBox(height: spaceSM),
                  TextButton(
                    onPressed: _fetchTags,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Text(context.t.retry.toUpperCase(), style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            : Text(context.t.tagsNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final visible = _visibleTags;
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
                _fetchTags();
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
                        return Padding(padding: EdgeInsets.only(bottom: spaceXS), child: _tagTile(context, visible[index]));
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagSheet extends StatelessWidget {
  const _TagSheet({required this.tag});

  final Tag tag;

  @override
  Widget build(BuildContext context) {
    final shortSha = tag.sha.length >= 7 ? tag.sha.substring(0, 7) : tag.sha;
    Widget action(String value, FaIconData icon, String label, Color colour) => Padding(
      padding: EdgeInsets.only(bottom: spaceXXXS),
      child: TextButton.icon(
        onPressed: () => Navigator.of(context).pop(value),
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
          alignment: Alignment.centerLeft,
          padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        icon: FaIcon(icon, size: textMD, color: colour),
        label: Text(label.toUpperCase(), style: TextStyle(color: colour, fontSize: textSM, fontWeight: FontWeight.bold)),
      ),
    );
    return UiSheetFrame(
      title: tag.name,
      titleLeading: FaIcon(FontAwesomeIcons.tag, size: textLG, color: context.colours.secondaryLight),
      titleTrailing: UiPill(shortSha, icon: FontAwesomeIcons.codeCommit),
      subtitle: sprintf(context.t.taggedBy, [tag.authorUsername.isEmpty ? shortSha : tag.authorUsername, prRelativeTime(tag.createdAt)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tag.message != null && tag.message!.trim().isNotEmpty) ...[
            Container(
              padding: EdgeInsets.all(spaceSM),
              decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
              child: prMarkdown(context, tag.message!),
            ),
            SizedBox(height: spaceSM),
          ],
          action('view_commit', FontAwesomeIcons.codeCommit, context.t.viewCommit, context.colours.primaryLight),
          action('create_release', FontAwesomeIcons.rocket, context.t.createRelease, context.colours.primaryLight),
          action('push_tag', FontAwesomeIcons.arrowUpFromBracket, context.t.pushTag, context.colours.primaryLight),
          action('delete_tag', FontAwesomeIcons.trash, context.t.tagDelete, context.colours.tertiaryNegative),
        ],
      ),
    );
  }
}
