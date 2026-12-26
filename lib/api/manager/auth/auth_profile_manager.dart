import 'package:GitSync/api/manager/auth/auth_profile_store.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';

class AuthProfileManager {
  static AuthProfile oauthProfile(GitProvider provider, (String, String, String) credentials, {bool scopedOauth = false}) {
    final username = credentials.$1.trim();
    final email = credentials.$2.trim();
    final account = username.isNotEmpty ? username : (email.isNotEmpty ? email : provider.name.toLowerCase());
    return AuthProfile(
      id: AuthProfileStore.newId(),
      provider: provider,
      account: account,
      username: username,
      email: email,
      token: credentials.$3.trim(),
      scopedOauth: scopedOauth,
    );
  }

  static AuthProfile httpsProfile(String username, String token) => AuthProfile(
    id: AuthProfileStore.newId(),
    provider: GitProvider.HTTPS,
    account: username,
    username: username,
    token: token,
  );

  static AuthProfile sshProfile(String passphrase, String privateKey) => AuthProfile(
    id: AuthProfileStore.newId(),
    provider: GitProvider.SSH,
    account: 'id_ed25519',
    sshPassphrase: passphrase,
    sshPrivateKey: privateKey,
  );

  static Future<AuthProfile?> reauthorizeProfile(AuthProfile profile, {List<String>? requiredScopes}) async {
    if (!profile.provider.isOAuthProvider) return null;
    final manager = GitProviderManager.getGitProviderManager(profile.provider, profile.scopedOauth);
    if (manager == null) return null;
    final baseScopes = manager.scopes;
    final scopes = baseScopes == null ? null : <String>{...baseScopes, ...?requiredScopes}.toList();
    final result = await manager.launchOAuthFlow(scopes);
    if (result == null) return null;
    final updated = profile.copyWith(
      account: result.$1.isNotEmpty ? result.$1 : (result.$2.isNotEmpty ? result.$2 : profile.account),
      username: result.$1,
      email: result.$2,
      token: result.$3,
    );
    await AuthProfileStore.saveProfile(updated);
    return updated;
  }

  static Future<void> ensureMigrated() async {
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
    await manager.clearLegacyAuthCredentials();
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
      if (!map.values.contains(id)) continue;
      map.removeWhere((_, value) => value == id);
      await manager.setRemoteAuthProfiles(map);
      await manager.clearLegacyAuthCredentials();
    }
    await AuthProfileStore.delete(id);
  }
}
