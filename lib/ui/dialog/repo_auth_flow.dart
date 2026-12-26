import 'package:GitSync/api/manager/auth/auth_profile_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/remote_entry.dart';
import 'package:GitSync/ui/dialog/auth_profile_dialogs.dart';
import 'package:GitSync/ui/dialog/auth_profiles_sheet.dart';
import 'package:GitSync/ui/dialog/auth_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<bool> pickRepoAuth(BuildContext context, WidgetRef ref) async {
  await AuthProfileManager.ensureMigrated(force: true);
  final profiles = await ref.refresh(authProfilesProvider.future);
  if (!context.mounted) return false;

  final remotes = ref.read(remotesProvider).valueOrNull ?? const <RemoteEntry>[];
  final remoteNames = [for (final remote in remotes) if (!remote.pending) remote.name];
  final activeRemote = ref.read(remoteNameProvider).valueOrNull ?? (remoteNames.isNotEmpty ? remoteNames.first : 'origin');
  final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
  final manager = await SettingsManager.scoped(index);
  final selectedId = await manager.getActiveAuthProfileId();

  AuthProfile? selected;
  if (profiles.isEmpty) {
    final draft = await showAuthSheet(context);
    if (draft == null || !context.mounted) return false;
    selected = await ref.read(authProfilesProvider.notifier).addOrReuse(draft);
  } else {
    selected = await showAuthProfilePicker(context, selectedProfileId: selectedId);
  }
  if (selected == null || !context.mounted) return false;
  final profile = selected;

  var allRemotes = true;
  if (remoteNames.length > 1) {
    final choice = await showAuthScopeDialog(context, profileLabel: profile.label, remoteName: activeRemote, remoteNames: remoteNames);
    if (choice == null || !context.mounted) return false;
    allRemotes = choice;
  }

  await ref.read(authProfilesProvider.notifier).assignToCurrentRepo(
    profile,
    allRemotes: allRemotes,
    remoteNames: remoteNames,
    activeRemote: activeRemote,
  );

  if (profile.username.isNotEmpty && (await uiSettingsManager.getAuthorName()).isEmpty) {
    await uiSettingsManager.setStringNullable(StorageKey.setman_authorName, profile.username);
  }
  if (profile.email.isNotEmpty && (await uiSettingsManager.getAuthorEmail()).isEmpty) {
    await uiSettingsManager.setStringNullable(StorageKey.setman_authorEmail, profile.email);
  }

  return true;
}
