import 'dart:convert';
import 'dart:io';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/auth_profile_store.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/api/manager/auth/codeberg_manager.dart';
import 'package:GitSync/api/manager/auth/gitea_manager.dart';
import 'package:GitSync/api/manager/auth/github_app_manager.dart';
import 'package:GitSync/api/manager/auth/github_manager.dart';
import 'package:GitSync/api/manager/auth/gitlab_manager.dart';

import '../../../constant/strings.dart';
import 'package:GitSync/api/manager/storage.dart';
import '../../../global.dart';
import '../../../type/git_provider.dart';

class SettingsManager extends Storage {
  static const keyPrefix = "git_sync_settings";
  static String keyNamespace = "git_sync_settings---main";

  SettingsManager({super.name, super.keyTransformer = k});

  Future<SettingsManager> reinit({int? repoIndex}) async {
    final repoName = await repoManager.getRepoName(repoIndex ?? await repoManager.getInt(StorageKey.repoman_repoIndex));
    keyNamespace = "$keyPrefix---$repoName";
    return this;
  }

  static String k(String key) => "$keyNamespace::$key";

  static Future<SettingsManager> scoped(int repoIndex) async {
    final repoName = await repoManager.getRepoName(repoIndex);
    final namespace = "$keyPrefix---$repoName";
    return SettingsManager(keyTransformer: (key) => "$namespace::$key");
  }

  static SettingsManager forRepoName(String repoName) => SettingsManager(keyTransformer: (key) => "$keyPrefix---$repoName::$key");

  Future<T> _getOrDefault<T>(
    StorageKey<T?> key,
    Future<T?> Function(StorageKey<T?> key, [bool defaulting]) getFn,
    Future<T> Function() defaultFn,
  ) async => await getFn(key, true) ?? await defaultFn();

  Future<bool> getClientModeEnabled() async => await _getOrDefault(
    StorageKey.setman_clientModeEnabled,
    getBoolNullable,
    () => repoManager.getBool(StorageKey.repoman_defaultClientModeEnabled),
  );

  Future<String> getSyncMessage() async =>
      await _getOrDefault(StorageKey.setman_syncMessage, getStringNullable, () => repoManager.getString(StorageKey.repoman_defaultSyncMessage));

  Future<String> getSyncMessageTimeFormat() async => await _getOrDefault(
    StorageKey.setman_syncMessageTimeFormat,
    getStringNullable,
    () => repoManager.getString(StorageKey.repoman_defaultSyncMessageTimeFormat),
  );

  Future<String> getAuthorName() async =>
      await _getOrDefault(StorageKey.setman_authorName, getStringNullable, () => repoManager.getString(StorageKey.repoman_defaultAuthorName));

  Future<String> getAuthorEmail() async =>
      await _getOrDefault(StorageKey.setman_authorEmail, getStringNullable, () => repoManager.getString(StorageKey.repoman_defaultAuthorEmail));

  Future<String> getPostFooter() async =>
      await _getOrDefault(StorageKey.setman_postFooter, getStringNullable, () => repoManager.getString(StorageKey.repoman_defaultPostFooter));

  Future<String> applyPostFooter(String body) async {
    final footer = await getPostFooter();
    if (footer.trim().isEmpty) return body;
    return '$body\n$footer';
  }

  Future<String> getRemote() async =>
      await _getOrDefault(StorageKey.setman_remote, getStringNullable, () => repoManager.getString(StorageKey.repoman_defaultRemote));

  Future<void> clearAll() async {
    final all = await storage.readAll();
    for (var entry in all.entries) {
      if (entry.key.startsWith("$keyNamespace::")) {
        await storage.delete(key: entry.key);
      }
    }
  }

  Future<void> renameNamespace(String newRepoName) async {
    final newNamespace = "$keyPrefix---$newRepoName";
    final all = await storage.readAll();

    for (var entry in all.entries) {
      if (entry.key.startsWith("$keyNamespace::")) {
        final suffix = entry.key.substring(keyNamespace.length + 2);
        final newKey = "$newNamespace::$suffix";
        await storage.write(key: newKey, value: entry.value);
        await storage.delete(key: entry.key);
      }
    }

    keyNamespace = newNamespace;
  }

  Future<void> setGitDirPath(String dir, [bookmark = false]) async {
    await setString(StorageKey.setman_gitDirPath, dir);

    if (!bookmark) {
      await setStringNullable(StorageKey.setman_branchName, null);
      await setIntNullable(StorageKey.setman_recommendedAction, null);
      await setStringList(StorageKey.setman_branchNames, []);
      await setStringList(StorageKey.setman_recentCommits, []);
      await setIntNullable(StorageKey.setman_lastSyncTime, null);
      await setStringList(StorageKey.setman_remoteUrlLink, []);
      await setStringList(StorageKey.setman_remotes, []);
      await setBool(StorageKey.setman_hasGitFilters, false);
    }
  }

  Future<(String, String)?> getGitDirPath() async {
    final bookmarkPath = await getString(StorageKey.setman_gitDirPath);
    if (bookmarkPath.isEmpty) return null;

    return await useDirectory(bookmarkPath, (bookmarkPath) async => await uiSettingsManager.setGitDirPath(bookmarkPath, true), (path) async {
      if (!await requestStoragePerm(false) || (!await Directory('$path/$gitPath').exists() && !await File('$path/$gitPath').exists())) {
        await setString(StorageKey.setman_gitDirPath, "");
        return null;
      }
      if (await Directory('$path/$gitPath').exists() &&
          await File('$path/$gitIndexPath').exists() &&
          await File('$path/$gitIndexPath').length() < 1) {
        await File('$path/$gitIndexPath').delete();
      }
      return path.isEmpty == true ? null : (bookmarkPath, path);
    });
  }

  Future<Map<String, String>> getRemoteAuthProfiles() async {
    final raw = await getString(StorageKey.setman_remoteAuthProfiles);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return {for (final entry in decoded.entries) '${entry.key}': '${entry.value}'};
      }
    } catch (_) {}
    return {};
  }

  Future<void> setRemoteAuthProfiles(Map<String, String> map) async {
    await setString(StorageKey.setman_remoteAuthProfiles, jsonEncode(map));
  }

  Future<String?> getActiveAuthProfileId() async {
    final map = await getRemoteAuthProfiles();
    if (map.isEmpty) return null;
    final remote = await getRemote();
    return map[remote] ?? map['*'];
  }

  Future<AuthProfile?> getActiveAuthProfile() async {
    final id = await getActiveAuthProfileId();
    if (id == null) return null;
    return AuthProfileStore.findById(id);
  }

  Future<void> renameRemoteAuthProfile(String oldName, String newName) async {
    final map = await getRemoteAuthProfiles();
    final id = map.remove(oldName);
    if (id == null) return;
    map[newName] = id;
    await setRemoteAuthProfiles(map);
  }

  Future<void> removeRemoteAuthProfile(String name) async {
    final map = await getRemoteAuthProfiles();
    if (map.remove(name) == null) return;
    await setRemoteAuthProfiles(map);
  }

  Future<({GitProvider provider, bool scopedOauth, String username, String token, String sshKey, String sshPassphrase})> readLegacyAuthCredentials() async {
    final gitProviderName = await super.getStringNullable(StorageKey.setman_gitProvider);
    return (
      provider: GitProvider.values.firstWhere((p) => p.name == gitProviderName, orElse: () => GitProvider.GITHUB),
      scopedOauth: await super.getBool(StorageKey.setman_githubScopedOauth),
      username: await getString(StorageKey.setman_gitAuthUsername),
      token: await getString(StorageKey.setman_gitAuthToken),
      sshKey: await getString(StorageKey.setman_gitSshKey),
      sshPassphrase: await getString(StorageKey.setman_gitSshPassphrase),
    );
  }

  Future<void> clearLegacyAuthCredentials() async {
    await setString(StorageKey.setman_gitAuthUsername, '');
    await setString(StorageKey.setman_gitAuthToken, '');
    await setString(StorageKey.setman_gitSshKey, '');
    await setString(StorageKey.setman_gitSshPassphrase, '');
    await setBool(StorageKey.setman_githubScopedOauth, false);
    await setStringNullable(StorageKey.setman_gitProvider, null);
  }

  @override
  Future<String?> getStringNullable(StorageKey<String?> key, [bool defaulting = false]) async {
    if (key == StorageKey.setman_gitProvider) {
      return (await getActiveAuthProfile())?.provider.name;
    }
    return super.getStringNullable(key, defaulting);
  }

  @override
  Future<bool> getBool(StorageKey<bool> key, [bool defaulting = false]) async {
    if (key == StorageKey.setman_githubScopedOauth) {
      return (await getActiveAuthProfile())?.scopedOauth ?? false;
    }
    return super.getBool(key, defaulting);
  }

  Future<GitProvider> getGitProvider() async {
    return (await getActiveAuthProfile())?.provider ?? GitProvider.GITHUB;
  }

  Future<(String, String)> getGitHttpAuthCredentialsForProfile(AuthProfile profile) async {
    if (profile.provider == GitProvider.SSH) return ('', '');
    var currentProfile = profile;
    Future<void> setAccessRefreshToken(String accessToken, DateTime? expirationDate, String refreshToken) async {
      currentProfile = currentProfile.copyWith(token: buildAccessRefreshToken(accessToken, expirationDate, refreshToken));
      await AuthProfileStore.saveProfile(currentProfile);
    }

    final token = currentProfile.token;
    String? oauthToken;
    switch (currentProfile.provider) {
      case GitProvider.GITHUB:
        oauthToken = currentProfile.scopedOauth
            ? await GithubAppManager().getToken(token, setAccessRefreshToken)
            : await GithubManager().getToken(token, setAccessRefreshToken);
      case GitProvider.GITEA:
        oauthToken = await GiteaManager().getToken(token, setAccessRefreshToken);
      case GitProvider.CODEBERG:
        oauthToken = await CodebergManager().getToken(token, setAccessRefreshToken);
      case GitProvider.GITLAB:
        oauthToken = await GitlabManager().getToken(token, setAccessRefreshToken);
      default:
        oauthToken = null;
    }
    return (currentProfile.username, oauthToken ?? token);
  }

  Future<(String, String)> getGitHttpAuthCredentials() async {
    final profile = await getActiveAuthProfile();
    if (profile == null) return ('', '');
    return getGitHttpAuthCredentialsForProfile(profile);
  }

  Future<(String, String)> getGitSshAuthCredentials() async {
    final profile = await getActiveAuthProfile();
    if (profile == null || profile.provider != GitProvider.SSH) return ('', '');
    return (profile.sshPassphrase, profile.sshPrivateKey);
  }

  Future<(String, String)?> getGitCommitSigningCredentials() async {
    final passphrase = await getStringNullable(StorageKey.setman_gitCommitSigningPassphrase);
    final key = await getStringNullable(StorageKey.setman_gitCommitSigningKey);

    if (key != null) {
      if (key.isEmpty) {
        final credentials = await getGitSshAuthCredentials();
        return credentials.$2.isEmpty ? null : credentials;
      }
      return (passphrase ?? "", key);
    }
    return null;
  }

  Future<Set<String>> getApplicationPackages() async {
    final packages = await getStringList(StorageKey.setman_packageNames);
    return packages.toSet();
  }
}
