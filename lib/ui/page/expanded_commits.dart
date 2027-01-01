import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/commit_select_action_bar.dart';
import 'package:GitSync/ui/component/item_commit.dart';
import 'package:GitSync/ui/component/item_merge_conflict.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/provider_builder.dart';
import 'package:GitSync/ui/component/ui_page.dart';

class ExpandedCommits extends ConsumerStatefulWidget {
  const ExpandedCommits({
    super.key,
    required this.gitProvider,
    this.remoteWebUrl,
    required this.onReloadAll,
    required this.isClientMode,
    this.initialScrollOffset = 0,
  });

  final GitProvider? gitProvider;
  final String? remoteWebUrl;
  final bool isClientMode;
  final Future<void> Function() onReloadAll;
  final double initialScrollOffset;

  @override
  ConsumerState<ExpandedCommits> createState() => _ExpandedCommitsState();
}

class _ExpandedCommitsState extends ConsumerState<ExpandedCommits> {
  late final ScrollController _scrollController = ScrollController(initialScrollOffset: widget.initialScrollOffset);
  final ValueNotifier<bool> _selectMode = ValueNotifier(false);
  final ValueNotifier<Set<String>> _selectedShas = ValueNotifier({});

  List<GitManagerRs.Commit> _buildItems(List<GitManagerRs.Commit> commits, List<(String, GitManagerRs.ConflictType)> conflicting) {
    return [
      ...(conflicting.isEmpty
          ? <GitManagerRs.Commit>[]
          : [
              GitManagerRs.Commit(
                timestamp: 0,
                authorUsername: "",
                authorEmail: "",
                reference: mergeConflictReference,
                commitMessage: "",
                additions: 0,
                deletions: 0,
                unpulled: false,
                unpushed: false,
                tags: [],
                signed: false,
              ),
            ]),
      ...commits,
    ];
  }

  void _exitSelectMode() {
    _selectMode.value = false;
    _selectedShas.value = {};
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _selectMode.dispose();
    _selectedShas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (_selectMode.value) {
            _exitSelectMode();
          } else {
            Navigator.of(context).pop(_scrollController.hasClients ? _scrollController.offset : null);
          }
        }
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: _selectMode,
        builder: (context, selecting, _) => UiPage(
          title: context.t.commitsTitle,
          onBack: () {
            if (_selectMode.value) {
              _exitSelectMode();
            } else {
              Navigator.of(context).pop(_scrollController.hasClients ? _scrollController.offset : null);
            }
          },
          actions: [
            if (!selecting)
              Padding(
                padding: EdgeInsets.only(right: spaceXS),
                child: IconButton(
                  onPressed: () {
                    _selectMode.value = true;
                    _selectedShas.value = {};
                  },
                  tooltip: context.t.selectCommits,
                  icon: FaIcon(FontAwesomeIcons.squareCheck, size: textMD, color: context.colours.secondaryLight),
                ),
              ),
          ],
          child: ProviderBuilder<List<GitManagerRs.Commit>>(
            provider: recentCommitsProvider,
            builder: (context, commitsAsync) => ProviderBuilder<List<(String, GitManagerRs.ConflictType)>>(
              provider: conflictingFilesProvider,
              builder: (context, conflictingAsync) {
                final conflictingValue = conflictingAsync.valueOrNull ?? [];
                final commitsValue = commitsAsync.valueOrNull ?? [];
                final items = _buildItems(commitsValue, conflictingValue);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (selecting)
                      Padding(
                        padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM),
                        child: CommitSelectActionBar(
                          selectMode: _selectMode,
                          selectedShas: _selectedShas,
                          commits: commitsValue,
                          onReloadAll: widget.onReloadAll,
                          onExitSelectMode: _exitSelectMode,
                        ),
                      ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: animFast,
                        child: items.isEmpty
                            ? Center(
                                key: const ValueKey('empty'),
                                child: Text(
                                  context.t.commitsNotFound.toUpperCase(),
                                  style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textLG),
                                ),
                              )
                            : ListView.builder(
                                key: const ValueKey('commits'),
                                controller: _scrollController,
                                reverse: true,
                                padding: EdgeInsets.symmetric(horizontal: spaceMD),
                                itemCount: items.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final reference = items[index].reference;
                                  if (reference == mergeConflictReference) {
                                    return ItemMergeConflict(
                                      key: Key(reference),
                                      conflictingValue,
                                      () async => await widget.onReloadAll(),
                                      widget.isClientMode,
                                    );
                                  }
                                  return ItemCommit(
                                    key: Key(reference),
                                    items[index],
                                    index < items.length - 1 ? items[index + 1] : null,
                                    commitsValue,
                                    gitProvider: widget.gitProvider,
                                    remoteWebUrl: widget.remoteWebUrl,
                                    onRefresh: () => widget.onReloadAll(),
                                    selectMode: _selectMode,
                                    selectedShas: _selectedShas,
                                    onSelectModeRequested: () {
                                      _selectMode.value = true;
                                      _selectedShas.value = {items[index].reference};
                                    },
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

Route createExpandedCommitsRoute({
  required GitProvider? gitProvider,
  String? remoteWebUrl,
  required Future<void> Function() onReloadAll,
  required bool isClientMode,
  double initialScrollOffset = 0,
}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: expanded_commits),
    pageBuilder: (context, animation, secondaryAnimation) => ExpandedCommits(
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      isClientMode: isClientMode,
      onReloadAll: onReloadAll,
      initialScrollOffset: initialScrollOffset,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
