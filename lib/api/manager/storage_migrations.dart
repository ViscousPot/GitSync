import 'package:GitSync/api/manager/auth/auth_profile_store.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';

Future<void> runStorageMigrations() async {
  await _migrateRepoContainersToRepoNames();
  await _migrateLegacyAuthProfiles();
}

String? _repoNameFromRemoteUrl(String url) {
  var value = url.trim();
  if (value.isEmpty) return null;
  value = value.replaceAll(RegExp(r'\.git$'), '');
  final scp = RegExp(r'^[^@]+@[^:]+:(.+)$').firstMatch(value);
  if (scp != null) {
    value = scp.group(1)!;
  } else {
    final uri = Uri.tryParse(value);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      value = uri.pathSegments.last;
    } else {
      final parts = value.split(RegExp(r'[/\\]')).where((part) => part.isNotEmpty).toList();
      if (parts.isNotEmpty) value = parts.last;
    }
  }
  final parts = value.split(RegExp(r'[/\\]')).where((part) => part.isNotEmpty).toList();
  return parts.isEmpty ? null : parts.last;
}

String? _repoNameFromDirectory(String rawPath) {
  var value = rawPath.trim();
  if (value.isEmpty) return null;
  final bookmarkParts = value.split(conflictSeparator);
  if (bookmarkParts.length > 1) {
    value = bookmarkParts.last;
    if (!value.contains('/') && !value.contains('\\')) return null;
  }
  value = value.replaceAll(RegExp(r'[/\\]+$'), '');
  final parts = value.split(RegExp(r'[/\\]')).where((part) => part.isNotEmpty).toList();
  return parts.isEmpty ? null : parts.last;
}

Future<String?> syncRepoName({int? repoIndex, String? preferredName}) async {
  final index = repoIndex ?? await repoManager.getInt(StorageKey.repoman_repoIndex);
  final names = List<String>.from(await repoManager.getStringList(StorageKey.repoman_repoNames));
  if (index < 0 || index >= names.length) return null;
  final oldName = names[index];
  var target = preferredName?.trim() ?? '';
  if (target.isEmpty) {
    try {
      final manager = await SettingsManager.scoped(index);
      final remoteLinks = await manager.getStringList(StorageKey.setman_remoteUrlLink);
      if (remoteLinks.isNotEmpty) target = _repoNameFromRemoteUrl(remoteLinks.first) ?? '';
      if (target.isEmpty) target = _repoNameFromDirectory(await manager.getString(StorageKey.setman_gitDirPath)) ?? '';
    } catch (_) {}
  }
  if (target.isEmpty || target == oldName) return oldName;
  while (names.any((name) => name == target && name != oldName)) {
    target = "${target}_alt";
  }
  final storage = SettingsManager().storage;
  final oldPrefix = "${SettingsManager.keyPrefix}---$oldName::";
  final newPrefix = "${SettingsManager.keyPrefix}---$target::";
  final allKeys = await storage.readAll();
  final keysToDelete = <String>[];
  final keysToWrite = <String, String>{};
  for (final entry in allKeys.entries) {
    if (!entry.key.startsWith(oldPrefix)) continue;
    keysToDelete.add(entry.key);
    keysToWrite["$newPrefix${entry.key.substring(oldPrefix.length)}"] = entry.value;
  }
  for (final key in keysToDelete) {
    await storage.delete(key: key);
  }
  for (final entry in keysToWrite.entries) {
    await storage.write(key: entry.key, value: entry.value);
  }
  names[index] = target;
  await repoManager.setStringList(StorageKey.repoman_repoNames, names);
  if (SettingsManager.keyNamespace == "${SettingsManager.keyPrefix}---$oldName") {
    SettingsManager.keyNamespace = "${SettingsManager.keyPrefix}---$target";
  }
  return target;
}

Future<void> _migrateRepoContainersToRepoNames() async {
  final names = List<String>.from(await repoManager.getStringList(StorageKey.repoman_repoNames));
  if (names.isEmpty) return;

  final desiredNames = <String>[];
  for (var i = 0; i < names.length; i++) {
    final oldName = names[i];
    String? derivedName;
    try {
      final manager = await SettingsManager.scoped(i);
      final remoteLinks = await manager.getStringList(StorageKey.setman_remoteUrlLink);
      if (remoteLinks.isNotEmpty) {
        derivedName = _repoNameFromRemoteUrl(remoteLinks.first);
      }
      if (derivedName == null || derivedName.isEmpty) {
        derivedName = _repoNameFromDirectory(await manager.getString(StorageKey.setman_gitDirPath));
      }
    } catch (_) {}
    desiredNames.add(derivedName != null && derivedName.isNotEmpty ? derivedName : oldName);
  }

  final finalNames = List<String?>.filled(names.length, null);
  final usedNames = <String>{};
  for (var i = 0; i < names.length; i++) {
    if (desiredNames[i] == names[i]) {
      finalNames[i] = names[i];
      usedNames.add(names[i]);
    }
  }
  for (var i = 0; i < names.length; i++) {
    if (finalNames[i] != null) continue;
    var target = desiredNames[i];
    while (usedNames.contains(target)) {
      target = "${target}_alt";
    }
    finalNames[i] = target;
    usedNames.add(target);
  }

  final resolvedNames = finalNames.cast<String>();
  final renames = <(String, String)>[];
  for (var i = 0; i < names.length; i++) {
    if (names[i] != resolvedNames[i]) renames.add((names[i], resolvedNames[i]));
  }
  if (renames.isEmpty) return;

  final storage = SettingsManager().storage;
  final allKeys = await storage.readAll();
  final keysToDelete = <String>[];
  final keysToWrite = <String, String>{};
  for (final (oldName, newName) in renames) {
    final oldPrefix = "${SettingsManager.keyPrefix}---$oldName::";
    final newPrefix = "${SettingsManager.keyPrefix}---$newName::";
    for (final entry in allKeys.entries) {
      if (!entry.key.startsWith(oldPrefix)) continue;
      keysToDelete.add(entry.key);
      keysToWrite["$newPrefix${entry.key.substring(oldPrefix.length)}"] = entry.value;
    }
  }
  for (final key in keysToDelete) {
    await storage.delete(key: key);
  }
  for (final entry in keysToWrite.entries) {
    await storage.write(key: entry.key, value: entry.value);
  }
  await repoManager.setStringList(StorageKey.repoman_repoNames, resolvedNames);
}

Future<void> _migrateLegacyAuthProfiles() async {
  final repoNames = await repoManager.getStringList(StorageKey.repoman_repoNames);
  for (var index = 0; index < repoNames.length; index++) {
    final manager = await SettingsManager.scoped(index);
    final existingMap = await manager.getRemoteAuthProfiles();
    if (existingMap.isNotEmpty) continue;

    final legacy = await manager.readLegacyAuthCredentials();
    final hasAuth = legacy.provider == GitProvider.SSH ? legacy.sshKey.isNotEmpty : legacy.token.isNotEmpty;
    if (!hasAuth) continue;

    final authorName = await manager.getAuthorName();
    final authorEmail = await manager.getAuthorEmail();
    final account = legacy.provider == GitProvider.SSH
        ? 'id_ed25519'
        : legacy.username.isNotEmpty
        ? legacy.username
        : authorEmail.isNotEmpty
        ? authorEmail
        : authorName.isNotEmpty
        ? authorName
        : legacy.provider.name.toLowerCase();

    final candidate = AuthProfile(
      id: AuthProfileStore.newId(),
      provider: legacy.provider,
      account: account,
      username: legacy.provider == GitProvider.SSH ? '' : legacy.username,
      email: legacy.provider == GitProvider.SSH ? '' : authorEmail,
      token: legacy.provider == GitProvider.SSH ? '' : legacy.token,
      scopedOauth: legacy.provider == GitProvider.GITHUB && legacy.scopedOauth,
      sshPrivateKey: legacy.provider == GitProvider.SSH ? legacy.sshKey : '',
      sshPassphrase: legacy.provider == GitProvider.SSH ? legacy.sshPassphrase : '',
    );

    final stored = await AuthProfileStore.addOrReuse(candidate);
    existingMap['*'] = stored.id;
    await manager.setRemoteAuthProfiles(existingMap);
    await manager.clearLegacyAuthCredentials();
  }
}
