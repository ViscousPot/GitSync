import 'package:GitSync/api/manager/auth/auth_profile_store.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';

class AuthProfileManager {
  static Future<void>? _migration;

  static Future<void> ensureMigrated({bool force = false}) async {
    if (force) _migration = null;
    final existing = _migration;
    if (existing != null) return existing;
    final task = _migrate();
    _migration = task;
    try {
      await task;
    } catch (_) {
      _migration = null;
      rethrow;
    }
  }

  static Future<void> _migrate() async {
    final repoNames = await repoManager.getStringList(StorageKey.repoman_repoNames);
    for (var index = 0; index < repoNames.length; index++) {
      final manager = await SettingsManager.scoped(index);
      final existingMap = await manager.getRemoteAuthProfiles();
      if (existingMap.isNotEmpty) continue;

      final provider = await manager.getGitProvider();
      final scopedOauth = await manager.getBool(StorageKey.setman_githubScopedOauth);
      final username = await manager.getString(StorageKey.setman_gitAuthUsername);
      final token = await manager.getString(StorageKey.setman_gitAuthToken);
      final sshKey = await manager.getString(StorageKey.setman_gitSshKey);
      final sshPassphrase = await manager.getString(StorageKey.setman_gitSshPassphrase);
      final authorName = await manager.getAuthorName();
      final authorEmail = await manager.getAuthorEmail();

      final hasAuth = provider == GitProvider.SSH ? sshKey.isNotEmpty : token.isNotEmpty;
      if (!hasAuth) continue;

      final account = provider == GitProvider.SSH
          ? 'id_ed25519'
          : username.isNotEmpty
          ? username
          : authorEmail.isNotEmpty
          ? authorEmail
          : authorName.isNotEmpty
          ? authorName
          : provider.name.toLowerCase();

      final candidate = AuthProfile(
        id: AuthProfileStore.newId(),
        provider: provider,
        account: account,
        username: provider == GitProvider.SSH ? '' : username,
        email: provider == GitProvider.SSH ? '' : authorEmail,
        token: provider == GitProvider.SSH ? '' : token,
        scopedOauth: provider == GitProvider.GITHUB && scopedOauth,
        sshPrivateKey: provider == GitProvider.SSH ? sshKey : '',
        sshPassphrase: provider == GitProvider.SSH ? sshPassphrase : '',
        host: AuthProfileStore.defaultHost(provider, scopedOauth: scopedOauth),
      );

      final stored = await AuthProfileStore.addOrReuse(candidate);
      existingMap['*'] = stored.id;
      await manager.setRemoteAuthProfiles(existingMap);
      await manager.clearLegacyAuthCredentials(provider: stored.provider);
    }
  }

  static Future<void> assignToRepo(
    SettingsManager manager,
    AuthProfile profile, {
    required bool allRemotes,
    required String activeRemote,
    required List<String> remoteNames,
  }) async {
    final map = await manager.getRemoteAuthProfiles();
    if (allRemotes) {
      map['*'] = profile.id;
      for (final name in remoteNames) {
        map[name] = profile.id;
      }
    } else {
      map[activeRemote] = profile.id;
    }
    await manager.setRemoteAuthProfiles(map);
    await manager.clearLegacyAuthCredentials(provider: profile.provider);
  }

  static Future<Map<String, List<String>>> usageByProfile() async {
    final profiles = await AuthProfileStore.load();
    final usage = {for (final profile in profiles) profile.id: <String>[]};
    final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
    for (var index = 0; index < names.length; index++) {
      final manager = await SettingsManager.scoped(index);
      final map = await manager.getRemoteAuthProfiles();
      for (final id in map.values.toSet()) {
        final list = usage[id];
        if (list != null && !list.contains(names[index])) list.add(names[index]);
      }
    }
    return usage;
  }

  static Future<void> deleteProfile(String id) async {
    final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
    for (var index = 0; index < names.length; index++) {
      final manager = await SettingsManager.scoped(index);
      final map = await manager.getRemoteAuthProfiles();
      if (map.isEmpty) continue;
      final removed = map.values.contains(id);
      if (!removed) continue;
      map.removeWhere((_, value) => value == id);
      await manager.setRemoteAuthProfiles(map);
      await manager.clearLegacyAuthCredentials();
    }
    await AuthProfileStore.delete(id);
  }
}
