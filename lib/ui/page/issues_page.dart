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
import 'package:GitSync/type/issue.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/page/create_issue_page.dart';
import 'package:GitSync/ui/page/issue_detail_page.dart';

class IssuesList extends ConsumerStatefulWidget {
  const IssuesList({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  ConsumerState<IssuesList> createState() => _IssuesListState();
}

class _IssuesListState extends ConsumerState<IssuesList> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<Issue> _issues = [];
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
    _fetchIssues();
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

  void _fetchIssues() {
    final generation = ++_fetchGeneration;
    setState(() {
      _issues.clear();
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
      (issues) {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _issues.addAll(issues);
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
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) _fetchIssues();
    });
  }

  Future<void> _openIssue(Issue issue) async {
    await Navigator.of(context, rootNavigator: true).push(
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
    _fetchIssues();
    ref.invalidate(featureCountsProvider);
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
    if (result == true) _fetchIssues();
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
        hintText: context.t.searchIssues,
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
                  _onSearchChanged();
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
                _fetchIssues();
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

  Widget _issueTile(BuildContext context, Issue issue) {
    final colour = issue.isOpen ? context.colours.tertiaryPositive : context.colours.tertiaryNegative;
    return TextButton(
      onPressed: () => _openIssue(issue),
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
                    onPressed: _fetchIssues,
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
                _fetchIssues();
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: _issues.isEmpty && !_loading
                  ? LayoutBuilder(builder: (context, constraints) => _emptyState(context, constraints))
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _issues.length + (_loading || _loadNextPage != null ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= _issues.length) {
                          return Padding(
                            padding: EdgeInsets.all(spaceMD),
                            child: Center(child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS)),
                          );
                        }
                        return Padding(padding: EdgeInsets.only(bottom: spaceXS), child: _issueTile(context, _issues[index]));
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
