import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/dialog/amend_commit.dart' as AmendCommitDialog;
import 'package:GitSync/ui/dialog/confirm_checkout_commit.dart' as ConfirmCheckoutCommitDialog;
import 'package:GitSync/ui/dialog/confirm_cherry_pick.dart' as ConfirmCherryPickDialog;
import 'package:GitSync/ui/dialog/confirm_reset_to_commit.dart' as ConfirmResetToCommitDialog;
import 'package:GitSync/ui/dialog/confirm_revert_commit.dart' as ConfirmRevertCommitDialog;
import 'package:GitSync/ui/dialog/confirm_undo_commit.dart' as ConfirmUndoCommitDialog;
import 'package:GitSync/ui/dialog/create_branch_from_commit.dart' as CreateBranchFromCommitDialog;
import 'package:GitSync/ui/dialog/create_tag_on_commit.dart' as CreateTagOnCommitDialog;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

List<PopupMenuEntry<String>> buildCommitMenuItems(
  BuildContext context, {
  required GitManagerRs.Commit commit,
  required List<GitManagerRs.Commit> recentCommits,
  GitProvider? gitProvider,
  String? remoteWebUrl,
  bool includeSelectCommits = false,
}) {
  final titleStyle = TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold);
  final descStyle = TextStyle(color: context.colours.tertiaryLight, fontSize: textXS);

  PopupMenuItem<String> item(String value, String title, String desc, {bool enabled = true}) => PopupMenuItem<String>(
    value: value,
    enabled: enabled,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle.copyWith(color: !enabled ? context.colours.tertiaryDark : null)),
        Text(desc, style: descStyle.copyWith(color: !enabled ? context.colours.tertiaryDark : null)),
      ],
    ),
  );

  PopupMenuDivider separator() => PopupMenuDivider(height: spaceSM, color: context.colours.tertiaryDark);

  final items = <PopupMenuEntry<String>>[];
  if (includeSelectCommits) items.add(item('select-commits', context.t.menuSelectCommits.toUpperCase(), context.t.menuSelectCommitsDesc));
  if (recentCommits.isNotEmpty && commit.reference == recentCommits.first.reference) {
    items.add(item('amend-commit', context.t.menuAmendCommit.toUpperCase(), context.t.menuAmendCommitDesc));
    if (commit.unpushed) items.add(item('undo-commit', context.t.menuUndoCommit.toUpperCase(), context.t.menuUndoCommitDesc));
  }
  if (items.isNotEmpty) items.add(separator());
  items.addAll([
    item('reset-commit', context.t.menuResetToCommit.toUpperCase(), context.t.menuResetToCommitDesc),
    item('checkout', context.t.menuCheckoutCommit.toUpperCase(), context.t.menuCheckoutCommitDesc),
    item('revert', context.t.menuRevertCommit.toUpperCase(), context.t.menuRevertCommitDesc),
    separator(),
    item('create-branch', context.t.menuCreateBranch.toUpperCase(), context.t.menuCreateBranchDesc),
    item('create-tag', context.t.menuCreateTag.toUpperCase(), context.t.menuCreateTagDesc),
    item('cherry-pick', context.t.menuCherryPick.toUpperCase(), context.t.menuCherryPickDesc),
    separator(),
    item('copy-sha', context.t.menuCopySha.toUpperCase(), context.t.menuCopyShaDesc),
    item('copy-tag', context.t.menuCopyTag.toUpperCase(), context.t.menuCopyTagDesc, enabled: commit.tags.isNotEmpty),
    item(
      'view',
      sprintf(context.t.menuViewOnProvider, [(gitProvider ?? GitProvider.GITHUB).name]).toUpperCase(),
      context.t.menuViewOnProviderDesc,
      enabled: gitProvider?.isOAuthProvider == true && remoteWebUrl != null && !commit.unpushed,
    ),
  ]);
  return items;
}

Future<String?> showCommitActionsMenu(
  BuildContext context,
  Offset position, {
  required GitManagerRs.Commit commit,
  required List<GitManagerRs.Commit> recentCommits,
  GitProvider? gitProvider,
  String? remoteWebUrl,
  bool includeSelectCommits = false,
}) {
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
  final localPosition = overlay.globalToLocal(position);
  final menuPosition = RelativeRect.fromRect(localPosition & const Size(0, 0), Offset.zero & overlay.size);
  return showMenu<String>(
    context: context,
    position: menuPosition,
    color: context.colours.secondaryDark,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
    items: buildCommitMenuItems(
      context,
      commit: commit,
      recentCommits: recentCommits,
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      includeSelectCommits: includeSelectCommits,
    ),
  );
}

Future<void> handleCommitAction(
  BuildContext context,
  String? result, {
  required GitManagerRs.Commit commit,
  required List<GitManagerRs.Commit> recentCommits,
  GitProvider? gitProvider,
  String? remoteWebUrl,
  Future<void> Function()? onRefresh,
}) async {
  switch (result) {
    case 'amend-commit':
      if (!context.mounted) return;
      await AmendCommitDialog.showDialog(context, commit.reference, commit.commitMessage, commit.authorUsername, commit.authorEmail, (
        newMessage,
        newAuthorName,
        newAuthorEmail,
      ) async {
        await GitManager.amendCommit(newMessage, authorName: newAuthorName, authorEmail: newAuthorEmail);
        await onRefresh?.call();
      });
    case 'undo-commit':
      if (!context.mounted) return;
      await ConfirmUndoCommitDialog.showDialog(context, commit.reference, commit.commitMessage, () async {
        await GitManager.undoCommit();
        await onRefresh?.call();
      });
    case 'reset-commit':
      if (!context.mounted) return;
      await ConfirmResetToCommitDialog.showDialog(context, commit.reference, commit.commitMessage, () async {
        await GitManager.resetToCommit(commit.reference);
        await onRefresh?.call();
      });
    case 'cherry-pick':
      if (!context.mounted) return;
      final container = ProviderScope.containerOf(context, listen: false);
      final currentBranch = container.read(branchNameProvider).valueOrNull;
      final localBranchNames = container.read(branchNamesProvider).valueOrNull?.keys.toList() ?? [];
      await ConfirmCherryPickDialog.showDialog(context, commit.reference, commit.commitMessage, currentBranch, localBranchNames, (
        targetBranch,
      ) async {
        await GitManager.cherryPickCommit(commit.reference, targetBranch);
        await onRefresh?.call();
      });
    case 'checkout':
      if (!context.mounted) return;
      await ConfirmCheckoutCommitDialog.showDialog(context, commit.reference, commit.commitMessage, () async {
        await GitManager.checkoutCommit(commit.reference);
        await onRefresh?.call();
      });
    case 'revert':
      if (!context.mounted) return;
      await ConfirmRevertCommitDialog.showDialog(context, commit.reference, commit.commitMessage, () async {
        await GitManager.revertCommit(commit.reference);
        await onRefresh?.call();
      });
    case 'create-tag':
      if (!context.mounted) return;
      await CreateTagOnCommitDialog.showDialog(context, commit.reference, (tagName) async {
        await GitManager.createTag(tagName, commit.reference);
        await onRefresh?.call();
      });
    case 'create-branch':
      if (!context.mounted) return;
      await CreateBranchFromCommitDialog.showDialog(context, commit.reference, (branchName) async {
        await GitManager.createBranchFromCommit(branchName, commit.reference);
        await onRefresh?.call();
      });
    case 'copy-sha':
      await Clipboard.setData(ClipboardData(text: commit.reference));
    case 'copy-tag':
      await Clipboard.setData(ClipboardData(text: commit.tags.join(', ')));
    case 'view':
      if (gitProvider != null && remoteWebUrl != null) {
        final url = gitProvider.commitUrl(remoteWebUrl, commit.reference);
        if (url != null) await launchUrl(Uri.parse(url));
      }
  }
}
