import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/action_run.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/action_run_detail_page.dart';

class ActionsList extends ConsumerStatefulWidget {
  const ActionsList({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  ConsumerState<ActionsList> createState() => _ActionsListState();
}

class _ActionsListState extends ConsumerState<ActionsList> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<ActionRun> _runs = [];
  bool _loading = true;
  bool _error = false;
  Function()? _loadNextPage;
  String _stateFilter = "all";
  int _fetchGeneration = 0;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchRuns();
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

  void _fetchRuns() {
    final generation = ++_fetchGeneration;
    setState(() {
      _runs.clear();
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
    manager.getActionRuns(
      widget.accessToken,
      owner,
      repo,
      _stateFilter,
      (runs) {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _runs.addAll(runs);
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
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() {});
    });
  }

  Future<void> _openRun(ActionRun run) async {
    await Navigator.of(context, rootNavigator: true).push(
      createActionRunDetailPageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        run: run,
      ),
    );
    if (!mounted) return;
    _fetchRuns();
  }

  List<ActionRun> get _visibleRuns {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _runs;
    return _runs
        .where(
          (run) => run.name.toLowerCase().contains(query) || (run.branch ?? '').toLowerCase().contains(query) || run.authorUsername.toLowerCase().contains(query),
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
        hintText: context.t.searchActions,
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

  Widget _segmented(BuildContext context) {
    final options = [('all', context.t.actionFilterAll), ('main', 'main'), ('failed', context.t.actionFilterFailed)];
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
                _fetchRuns();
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

  Widget _runTile(BuildContext context, ActionRun run) {
    final colour = actionStatusColour(context, run.status);
    return TextButton(
      onPressed: () => _openRun(run),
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
            child: FaIcon(actionStatusIcon(run.status), size: textMD, color: colour),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(run.name, style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500)),
                SizedBox(height: spaceXXXXS),
                Text(
                  ['#${run.number}', if (run.branch != null && run.branch!.isNotEmpty) run.branch!, prRelativeTime(run.createdAt)].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: spaceXS),
            child: UiPill(
              actionStatusLabel(context, run.status),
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
                  Text(context.t.actionsNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textMD)),
                  SizedBox(height: spaceSM),
                  TextButton(
                    onPressed: _fetchRuns,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Text(context.t.retry.toUpperCase(), style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            : Text(context.t.actionsNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final visible = _visibleRuns;
    return Padding(
      padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _searchBar(context),
          SizedBox(height: spaceXS),
          Align(alignment: Alignment.centerLeft, child: _segmented(context)),
          SizedBox(height: spaceSM),
          Expanded(
            child: RefreshIndicator(
              color: context.colours.tertiaryDark,
              onRefresh: () async {
                _fetchRuns();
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
                        return Padding(padding: EdgeInsets.only(bottom: spaceXS), child: _runTile(context, visible[index]));
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
