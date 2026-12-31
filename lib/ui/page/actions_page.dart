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
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_search_bar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/action_run_detail_page.dart';

class ActionsList extends ConsumerStatefulWidget {
  const ActionsList({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    this.embedded = false,
    this.selectedRunId,
    this.onSelect,
    this.onFeatureSelected,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final bool embedded;
  final int? selectedRunId;
  final ValueChanged<ActionRun>? onSelect;
  final ValueChanged<ShowcaseFeature>? onFeatureSelected;

  @override
  ConsumerState<ActionsList> createState() => _ActionsListState();
}

class _ActionsListState extends ConsumerState<ActionsList> {
  final TextEditingController _searchController = TextEditingController();
  late OAuthFeatureListController<ActionRun> _controller;
  String _stateFilter = "all";

  List<ActionRun> get _runs => _controller.items;
  bool get _error => _controller.error;

  @override
  void initState() {
    super.initState();
    final saved = OAuthFeatureListQueryStore.read(ShowcaseFeature.actions, widget.remoteWebUrl);
    if (saved != null) {
      _stateFilter = saved.filter.isEmpty ? 'all' : saved.filter;
      _searchController.text = saved.search;
    }
    _controller = _attachController();
    _controller.ensureLoaded();
  }

  void _saveQuery() => OAuthFeatureListQueryStore.save(
    ShowcaseFeature.actions,
    widget.remoteWebUrl,
    filter: _stateFilter,
    search: _searchController.text,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _listKey => OAuthFeatureListCache.key(ShowcaseFeature.actions, widget.remoteWebUrl, _stateFilter);

  void _loadPage(OAuthPageCallbacks<ActionRun> callbacks) {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);
    if (manager == null) {
      callbacks.onError();
      return;
    }
    manager.getActionRuns(
      widget.accessToken,
      owner,
      repo,
      _stateFilter,
      callbacks.onPage,
      callbacks.onNext,
      onError: callbacks.onError,
    );
  }

  OAuthFeatureListController<ActionRun> _attachController() => OAuthFeatureListCache.get<ActionRun>(
    key: _listKey,
    feature: ShowcaseFeature.actions,
    loader: _loadPage,
  );

  void _applyQuery() {
    _saveQuery();
    final next = _attachController();
    next.ensureLoaded();
    if (!identical(next, _controller)) setState(() => _controller = next);
  }

  Future<void> _refresh() async {
    _controller.refresh();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _openRun(ActionRun run) async {
    if (widget.onSelect != null) {
      widget.onSelect!(run);
      return;
    }
    final result = await Navigator.of(context, rootNavigator: true).push(
      createActionRunDetailPageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        run: run,
      ),
    );
    if (!mounted) return;
    if (result is ShowcaseFeature) {
      widget.onFeatureSelected?.call(result);
    }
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

  Widget _searchBar(BuildContext context) => OAuthSearchBar(
    controller: _searchController,
    hintText: context.t.searchActions,
    onChanged: (_) {
      _saveQuery();
      setState(() {});
    },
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

  Widget _runTile(BuildContext context, ActionRun run, {bool selected = false}) {
    final colour = actionStatusColour(context, run.status);
    return TextButton(
      onPressed: () => _openRun(run),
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
            : Text(context.t.actionsNotFound.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG)),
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
          _searchBar(context),
          SizedBox(height: spaceXS),
          Align(alignment: Alignment.centerLeft, child: _segmented(context)),
          SizedBox(height: spaceSM),
          Expanded(
            child: OAuthFeatureListView<ActionRun>(
              controller: _controller,
              onRefresh: _refresh,
              itemBuilder: (context, run) => _runTile(context, run, selected: widget.selectedRunId == run.id),
              emptyBuilder: (context, constraints) => _emptyState(context, constraints),
              filter: (_) => _visibleRuns,
            ),
          ),
        ],
      ),
    );
  }
}
