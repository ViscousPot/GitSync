import 'dart:convert';
import 'dart:math';

import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';

class AuthProfileStore {
  static final Random _random = Random();

  static String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';

  static String defaultHost(GitProvider provider, {bool scopedOauth = false}) => switch (provider) {
    GitProvider.GITHUB => 'github.com',
    GitProvider.GITLAB => 'gitlab.com',
    GitProvider.GITEA => 'gitea.com',
    GitProvider.CODEBERG => 'codeberg.org',
    GitProvider.HTTPS => '',
    GitProvider.SSH => '',
  };

  static Future<List<AuthProfile>> load() async {
    final raw = await repoManager.getStringList(StorageKey.repoman_authProfiles);
    final profiles = <AuthProfile>[];
    for (final item in raw) {
      try {
        final decoded = jsonDecode(utf8.decode(base64Decode(item)));
        if (decoded is Map<String, dynamic>) profiles.add(AuthProfile.fromJson(decoded));
      } catch (_) {}
    }
    return profiles;
  }

  static Future<void> saveAll(List<AuthProfile> profiles) async {
    await repoManager.setStringList(StorageKey.repoman_authProfiles, [
      for (final profile in profiles) base64Encode(utf8.encode(jsonEncode(profile.toJson()))),
    ]);
  }

  static Future<AuthProfile?> findById(String id) async {
    for (final profile in await load()) {
      if (profile.id == id) return profile;
    }
    return null;
  }

  static Future<AuthProfile> addOrReuse(AuthProfile candidate) async {
    final profiles = await load();
    for (final profile in profiles) {
      if (profile.provider == candidate.provider &&
          profile.scopedOauth == candidate.scopedOauth &&
          profile.account == candidate.account &&
          profile.username == candidate.username &&
          profile.email == candidate.email &&
          profile.token == candidate.token &&
          profile.sshPrivateKey == candidate.sshPrivateKey &&
          profile.sshPassphrase == candidate.sshPassphrase) {
        return profile;
      }
    }
    profiles.add(candidate);
    await saveAll(profiles);
    return candidate;
  }

  static Future<void> saveProfile(AuthProfile profile) async {
    final profiles = await load();
    final index = profiles.indexWhere((p) => p.id == profile.id);
    if (index >= 0) {
      profiles[index] = profile;
    } else {
      profiles.add(profile);
    }
    await saveAll(profiles);
  }

  static Future<void> delete(String id) async {
    final profiles = await load();
    profiles.removeWhere((profile) => profile.id == id);
    await saveAll(profiles);
  }
}
