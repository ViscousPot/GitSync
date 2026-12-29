import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/ui/dialog/confirm_multi_cherry_pick.dart' as ConfirmMultiCherryPickDialog;
import 'package:GitSync/ui/dialog/confirm_squash_commits.dart' as ConfirmSquashCommitsDialog;

class CommitSelectActionBar extends ConsumerWidget {
  const CommitSelectActionBar({
    super.key,
    required this.selectMode,
    required this.selectedShas,
    required this.commits,
    required this.onReloadAll,
    required this.onExitSelectMode,
  });

  final ValueNotifier<bool> selectMode;
  final ValueNotifier<Set<String>> selectedShas;
  final List<GitManagerRs.Commit> commits;
  final Future<void> Function() onReloadAll;
  final VoidCallback onExitSelectMode;

  static bool canSquash(List<GitManagerRs.Commit> commits, Set<String> selectedShas) {
    if (selectedShas.length < 2) return false;
    if (commits.isEmpty || !selectedShas.contains(commits.first.reference)) return false;
    for (int i = 0; i < selectedShas.length; i++) {
      if (i >= commits.length || !selectedShas.contains(commits[i].reference)) return false;
    }
    return true;
  }

  Widget _actionButton(
    BuildContext context, {
    required FaIconData icon,
    required String label,
    required bool enabled,
    required Color enabledColour,
    required VoidCallback onPressed,
  }) => TextButton.icon(
    onPressed: enabled ? onPressed : null,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(enabled ? enabledColour : context.colours.tertiaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
    ),
    icon: FaIcon(icon, size: textSM, color: enabled ? context.colours.tertiaryDark : context.colours.tertiaryLight),
    label: Text(
      label.toUpperCase(),
      style: TextStyle(color: enabled ? context.colours.tertiaryDark : context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) => ValueListenableBuilder<bool>(
    valueListenable: selectMode,
    builder: (context, inSelectMode, _) {
      if (!inSelectMode) return SizedBox.shrink();
      return ValueListenableBuilder<Set<String>>(
        valueListenable: selectedShas,
        builder: (context, shas, _) {
          final cherryPickEnabled = shas.isNotEmpty;
          final squashEnabled = CommitSelectActionBar.canSquash(commits, shas);
          return Row(
            children: [
              InkWell(
                onTap: onExitSelectMode,
                borderRadius: BorderRadius.all(cornerRadiusSM),
                child: Padding(
                  padding: EdgeInsets.all(spaceXXXS),
                  child: FaIcon(FontAwesomeIcons.xmark, size: textMD, color: context.colours.primaryLight),
                ),
              ),
              SizedBox(width: spaceXS),
              Text(
                sprintf(context.t.selectedCount, [shas.length]).toUpperCase(),
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
              ),
              Spacer(),
              _actionButton(
                context,
                icon: FontAwesomeIcons.codeBranch,
                label: context.t.cherryPick,
                enabled: cherryPickEnabled,
                enabledColour: context.colours.tertiaryInfo,
                onPressed: () async {
                  final currentBranch = ref.read(branchNameProvider).valueOrNull;
                  final localBranchNames = ref.read(branchNamesProvider).valueOrNull?.keys.toList() ?? [];
                  final selectedCommits = commits.where((c) => shas.contains(c.reference)).toList().reversed.toList();
                  if (context.mounted) {
                    await ConfirmMultiCherryPickDialog.showDialog(context, selectedCommits, currentBranch, localBranchNames, (targetBranch) async {
                      for (final commit in selectedCommits) {
                        await GitManager.cherryPickCommit(commit.reference, targetBranch);
                      }
                      await onReloadAll();
                      onExitSelectMode();
                    });
                  }
                },
              ),
              SizedBox(width: spaceXXS),
              _actionButton(
                context,
                icon: FontAwesomeIcons.layerGroup,
                label: context.t.squash,
                enabled: squashEnabled,
                enabledColour: context.colours.tertiaryWarning,
                onPressed: () async {
                  final selectedCommits = commits.where((c) => shas.contains(c.reference)).toList();
                  final oldestCommit = selectedCommits.last;
                  final combinedMessage = selectedCommits.reversed.map((c) => c.commitMessage).join('\n\n');
                  if (context.mounted) {
                    await ConfirmSquashCommitsDialog.showDialog(context, selectedCommits, combinedMessage, (squashMessage) async {
                      await GitManager.squashCommits(oldestCommit.reference, squashMessage);
                      await onReloadAll();
                      onExitSelectMode();
                    });
                  }
                },
              ),
            ],
          );
        },
      );
    },
  );
}
