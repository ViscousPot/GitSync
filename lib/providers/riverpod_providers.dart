import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:GitSync/api/manager/auth/auth_profile_manager.dart';
import 'package:GitSync/api/manager/auth/auth_profile_store.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/notification_settings.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/remote_entry.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';

abstract class SettingNotifier<T> extends AsyncNotifier<T> {
  Future<T> read(SettingsManager manager);
  Future<void> write(SettingsManager manager, T value);

  SettingsManager? _scopedManager;

  SettingsManager get manager => _scopedManager ?? uiSettingsManager;

  @override
  Future<T> build() async {
    final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
    _scopedManager = manager;
    return read(manager);
  }

  Future<void> set(T value) async {
    state = AsyncData(value);
    await write(manager, value);
  }
}

abstract class CachedGitNotifier<T> extends AsyncNotifier<T> {
  Future<T> readCache(SettingsManager manager);
  Future<T> fetchLive();
  Future<void> writeCache(SettingsManager manager, T value);

  SettingsManager? _scopedManager;

  bool cacheOnly = false;

  Future<bool> _isCurrentIndex(int buildIndex) async => await repoManager.getInt(StorageKey.repoman_repoIndex) == buildIndex;

  Future<SettingsManager> _scope() async {
    final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
    _scopedManager = manager;
    return manager;
  }

  @override
  Future<T> build() async {
    if (cacheOnly) return readCache(await _scope());

    var cancelled = false;
    ref.onDispose(() => cancelled = true);

    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    _scopedManager = manager;

    bool cacheValid = true;
    late T cached;
    try {
      cached = await readCache(manager);
    } catch (e, s) {
      cacheValid = false;
      Logger.logError(LogType.Global, e, s);
    }

    if (cacheValid) {
      final hasCache = cached != null && (cached is! List || cached.isNotEmpty) && (cached is! Map || cached.isNotEmpty);
      if (hasCache) {
        state = AsyncData(cached);
        () async {
          try {
            final live = await fetchLive();
            if (!cancelled && await _isCurrentIndex(repoIndex)) {
              state = AsyncData(live);
              await writeCache(manager, live);
            }
          } on OperationNotExecuted {
          } catch (e, s) {
            if (!cancelled && await _isCurrentIndex(repoIndex)) {
              state = AsyncData(cached);
            }
            Logger.logError(LogType.Global, e, s);
          }
        }();

        return cached;
      }
    }

    final live = await fetchLive();
    if (!cancelled && await _isCurrentIndex(repoIndex)) {
      await writeCache(manager, live);
    }
    return live;
  }

  Future<void> set(T value) async {
    state = AsyncData(value);
    await writeCache(_scopedManager ?? uiSettingsManager, value);
  }

  Future<T?> refresh() => refreshWith(fetchLive);

  Future<T?> refreshWith(Future<T> Function() fetch) async {
    if (cacheOnly) {
      final cached = await readCache(await _scope());
      state = AsyncData(cached);
      return cached;
    }

    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    _scopedManager = manager;
    final previous = state.valueOrNull;
    try {
      final live = await fetch();
      if (await _isCurrentIndex(repoIndex)) {
        state = AsyncData(live);
        await writeCache(manager, live);
      }
      return live;
    } on OperationNotExecuted {
    } catch (e) {
      if (await _isCurrentIndex(repoIndex) && previous != null) state = AsyncData(previous as T);
      rethrow;
    }
    return null;
  }
}

class BranchNameNotifier extends CachedGitNotifier<String?> {
  @override
  Future<String?> readCache(SettingsManager manager) => manager.getStringNullable(StorageKey.setman_branchName);

  @override
  Future<String?> fetchLive() => runGitOperation<String?>(LogType.BranchName, (event) => event?["result"]);

  @override
  Future<void> writeCache(SettingsManager manager, String? value) => manager.setStringNullable(StorageKey.setman_branchName, value);
}

final branchNameProvider = AsyncNotifierProvider<BranchNameNotifier, String?>(BranchNameNotifier.new);

class RemoteUrlLinkNotifier extends CachedGitNotifier<(String, String)?> {
  @override
  Future<(String, String)?> readCache(SettingsManager manager) async {
    final cached = await manager.getStringList(StorageKey.setman_remoteUrlLink);
    if (cached.isEmpty) return null;
    return (cached.first, cached.last);
  }

  @override
  Future<(String, String)?> fetchLive() => runGitOperation<(String, String)?>(
    LogType.GetRemoteUrlLink,
    (event) => event == null || event["result"] == null ? null : (event["result"][0] as String, event["result"][1] as String),
  );

  @override
  Future<void> writeCache(SettingsManager manager, (String, String)? value) =>
      manager.setStringList(StorageKey.setman_remoteUrlLink, value == null ? [] : [value.$1, value.$2]);
}

final remoteUrlLinkProvider = AsyncNotifierProvider<RemoteUrlLinkNotifier, (String, String)?>(RemoteUrlLinkNotifier.new);

class ListRemotesNotifier extends CachedGitNotifier<List<String>> {
  @override
  Future<List<String>> readCache(SettingsManager manager) => manager.getStringList(StorageKey.setman_remotes);

  @override
  Future<List<String>> fetchLive() =>
      runGitOperation<List<String>>(LogType.ListRemotes, (event) => (event?["result"] as List?)?.map<String>((r) => "$r").toList() ?? <String>[]);

  @override
  Future<void> writeCache(SettingsManager manager, List<String> value) => manager.setStringList(StorageKey.setman_remotes, value);
}

final listRemotesProvider = AsyncNotifierProvider<ListRemotesNotifier, List<String>>(ListRemotesNotifier.new);

class RemotesNotifier extends AsyncNotifier<List<RemoteEntry>> {
  Future<List<RemoteEntry>> _readEntries() async {
    final dirPath = (await ref.read(gitDirPathProvider.future))?.$2;
    if (dirPath == null) return const [];
    final entries = await GitManager.getRemoteEntries(dirPath);
    return [for (final (name, url, webUrl) in entries) RemoteEntry(name: name, url: url, webUrl: webUrl)];
  }

  @override
  Future<List<RemoteEntry>> build() async {
    final dirPath = (await ref.watch(gitDirPathProvider.future))?.$2;
    if (dirPath == null) return const [];
    final entries = await GitManager.getRemoteEntries(dirPath);
    return [for (final (name, url, webUrl) in entries) RemoteEntry(name: name, url: url, webUrl: webUrl)];
  }

  RemoteEntry? _find(List<RemoteEntry> entries, String? name) {
    if (name == null) return null;
    for (final entry in entries) {
      if (!entry.pending && entry.name == name) return entry;
    }
    return null;
  }

  Future<void> _syncRelated(List<RemoteEntry> entries, {String? activeName}) {
    state = AsyncData(entries);
    final writes = <Future<void>>[];
    final real = entries.where((entry) => !entry.pending).toList();
    writes.add(ref.read(listRemotesProvider.notifier).set([for (final entry in real) entry.name]));
    final resolvedActive = activeName ?? ref.read(remoteNameProvider).valueOrNull;
    if (resolvedActive != null) {
      writes.add(ref.read(remoteNameProvider.notifier).set(resolvedActive));
    }
    writes.add(ref.read(remoteUrlLinkProvider.notifier).set(_find(real, resolvedActive)?.link));
    return Future.wait(writes);
  }

  Future<void> refreshEntries() async {
    state = AsyncData(await _readEntries());
  }

  Future<void> select(String name) async {
    await _syncRelated(state.valueOrNull ?? const [], activeName: name);
  }

  Future<bool> addRemote(String name, String url) async {
    final previous = state.valueOrNull ?? const <RemoteEntry>[];
    final existed = previous.any((entry) => entry.name == name);
    state = AsyncData([
      ...previous,
      RemoteEntry(name: name, url: url, webUrl: GitManager.remoteWebUrl(url), pending: true),
    ]);
    try {
      await runGitOperation(LogType.AddRemote, (event) => event, {"name": name, "url": url});
      final entries = await _readEntries();
      final added = !existed && entries.any((entry) => entry.name == name);
      if (added) {
        await _syncRelated(entries, activeName: name);
      } else {
        state = AsyncData(entries);
      }
      return added;
    } catch (_) {
      state = AsyncData(previous);
      return false;
    }
  }

  Future<bool> editUrl(String name, String url) async {
    final previous = state.valueOrNull ?? const <RemoteEntry>[];
    final index = previous.indexWhere((entry) => entry.name == name);
    if (index < 0) return false;
    final optimistic = [...previous];
    optimistic[index] = previous[index].copyWith(url: url, webUrl: GitManager.remoteWebUrl(url));
    await _syncRelated(optimistic);
    try {
      await runGitOperation(LogType.SetRemoteUrl, (event) => event, {"newRemoteUrl": url, "remoteName": name});
      final entries = await _readEntries();
      final updated = entries.any((entry) => entry.name == name && entry.url == url);
      await _syncRelated(entries);
      return updated;
    } catch (_) {
      await _syncRelated(previous);
      return false;
    }
  }

  Future<bool> rename(String name, String newName) async {
    final previous = state.valueOrNull ?? const <RemoteEntry>[];
    final index = previous.indexWhere((entry) => entry.name == name);
    if (index < 0) return false;
    final previousActive = ref.read(remoteNameProvider).valueOrNull;
    final wasActive = previousActive == name;
    final optimistic = [...previous];
    optimistic[index] = previous[index].copyWith(name: newName);
    await _syncRelated(optimistic, activeName: wasActive ? newName : previousActive);
    try {
      await runGitOperation(LogType.RenameRemote, (event) => event, {"oldName": name, "newName": newName});
      final entries = await _readEntries();
      final renamed = entries.any((entry) => entry.name == newName) && !entries.any((entry) => entry.name == name);
      if (renamed) {
        final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
        await manager.renameRemoteAuthProfile(name, newName);
      }
      await _syncRelated(entries, activeName: renamed && wasActive ? newName : previousActive);
      return renamed;
    } catch (_) {
      await _syncRelated(previous, activeName: previousActive);
      return false;
    }
  }

  Future<bool> remove(String name) async {
    final previous = state.valueOrNull ?? const <RemoteEntry>[];
    if (previous.where((entry) => !entry.pending).length <= 1) return false;
    final index = previous.indexWhere((entry) => entry.name == name);
    if (index < 0) return false;
    final previousActive = ref.read(remoteNameProvider).valueOrNull;
    final wasActive = previousActive == name;
    final optimistic = [...previous]..removeAt(index);
    final optimisticActive = wasActive && optimistic.isNotEmpty ? optimistic.first.name : previousActive;
    await _syncRelated(optimistic, activeName: optimisticActive);
    try {
      await runGitOperation(LogType.DeleteRemote, (event) => event, {"name": name});
      final entries = await _readEntries();
      final deleted = !entries.any((entry) => entry.name == name);
      if (deleted) {
        final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
        await manager.removeRemoteAuthProfile(name);
        final activeAfter = wasActive && entries.isNotEmpty ? entries.first.name : previousActive;
        await _syncRelated(entries, activeName: activeAfter);
      } else {
        await _syncRelated(entries, activeName: previousActive);
      }
      return deleted;
    } catch (_) {
      await _syncRelated(previous, activeName: previousActive);
      return false;
    }
  }
}

final remotesProvider = AsyncNotifierProvider<RemotesNotifier, List<RemoteEntry>>(RemotesNotifier.new);

class AuthProfilesNotifier extends AsyncNotifier<List<AuthProfile>> {
  @override
  Future<List<AuthProfile>> build() => AuthProfileStore.load();

  Future<void> refreshProfiles() async {
    state = AsyncData(await AuthProfileStore.load());
  }

  Future<AuthProfile> addOrReuse(AuthProfile draft) async {
    final profile = await AuthProfileStore.addOrReuse(draft);
    await refreshProfiles();
    return profile;
  }

  Future<void> updateProfile(AuthProfile profile) async {
    await AuthProfileStore.saveProfile(profile);
    await refreshProfiles();
    _invalidateAuthState();
  }

  Future<AuthProfile?> reauthorizeProfile(AuthProfile profile, {List<String>? requiredScopes}) async {
    final updated = await AuthProfileManager.reauthorizeProfile(profile, requiredScopes: requiredScopes);
    if (updated == null) return null;
    await refreshProfiles();
    _invalidateAuthState();
    return updated;
  }

  Future<void> deleteProfile(String id) async {
    await AuthProfileManager.deleteProfile(id);
    await refreshProfiles();
    _invalidateAuthState();
  }

  Future<void> assignToCurrentRepo(
    AuthProfile profile, {
    required bool allRemotes,
    required List<String> remoteNames,
    required String activeRemote,
    int? repoIndex,
  }) async {
    final index = repoIndex ?? await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(index);
    await AuthProfileManager.assignToRepo(
      manager,
      profile,
      allRemotes: allRemotes,
      activeRemote: activeRemote,
      remoteNames: remoteNames,
    );
    _invalidateAuthState();
  }

  void _invalidateAuthState() {
    ref.invalidate(gitProviderProvider);
    ref.invalidate(githubScopedOauthProvider);
    ref.invalidate(isAuthenticatedProvider);
  }
}

final authProfilesProvider = AsyncNotifierProvider<AuthProfilesNotifier, List<AuthProfile>>(AuthProfilesNotifier.new);

final authProfileUsageProvider = FutureProvider<Map<String, List<String>>>((ref) async {
  await ref.watch(authProfilesProvider.future);
  return AuthProfileManager.usageByProfile();
});

class BranchNamesNotifier extends CachedGitNotifier<Map<String, String>> {
  @override
  Future<Map<String, String>> readCache(SettingsManager manager) async {
    final cached = await manager.getStringList(StorageKey.setman_branchNames);
    if (cached.isEmpty) return {};
    final map = <String, String>{};
    for (final entry in cached) {
      final parts = entry.split(conflictSeparator);
      map[parts[0]] = parts.length > 1 ? parts[1] : 'both';
    }
    return map;
  }

  @override
  Future<Map<String, String>> fetchLive() => runGitOperation<Map<String, String>>(LogType.BranchNames, (event) {
    final raw = event?["result"]?.map<String>((path) => "$path").toList() ?? <String>[];
    final map = <String, String>{};
    for (final entry in raw) {
      final parts = entry.split(conflictSeparator);
      map[parts[0]] = parts.length > 1 ? parts[1] : 'both';
    }
    return map;
  });

  @override
  Future<void> writeCache(SettingsManager manager, Map<String, String> value) =>
      manager.setStringList(StorageKey.setman_branchNames, value.entries.map((e) => "${e.key}$conflictSeparator${e.value}").toList());
}

final branchNamesProvider = AsyncNotifierProvider<BranchNamesNotifier, Map<String, String>>(BranchNamesNotifier.new);

class HasGitFiltersNotifier extends CachedGitNotifier<bool> {
  @override
  Future<bool> readCache(SettingsManager manager) => manager.getBool(StorageKey.setman_hasGitFilters);

  @override
  Future<bool> fetchLive() => runGitOperation<bool>(LogType.HasGitFilters, (event) => event?["result"] ?? false);

  @override
  Future<void> writeCache(SettingsManager manager, bool value) => manager.setBool(StorageKey.setman_hasGitFilters, value);
}

final hasGitFiltersProvider = AsyncNotifierProvider<HasGitFiltersNotifier, bool>(HasGitFiltersNotifier.new);

class ConflictingFilesNotifier extends CachedGitNotifier<List<(String, GitManagerRs.ConflictType)>> {
  @override
  Future<List<(String, GitManagerRs.ConflictType)>> readCache(SettingsManager manager) async {
    final cached = await manager.getStringList(StorageKey.setman_conflicting);
    try {
      final result = cached.map((item) {
        final parts = item.split(conflictSeparator);
        return (parts[0], GitManagerRs.ConflictType.values.byName(parts[1]));
      }).toList();
      return result;
    } catch (e, s) {
      Logger.logError(LogType.Global, e, s);
      await manager.setStringList(StorageKey.setman_conflicting, []);
      return [];
    }
  }

  @override
  Future<List<(String, GitManagerRs.ConflictType)>> fetchLive() => runGitOperation<List<(String, GitManagerRs.ConflictType)>>(
    LogType.ConflictingFiles,
    (event) => ((event?["result"] as List?) ?? [])
        .map<(String, GitManagerRs.ConflictType)>((item) => (item[0] as String, GitManagerRs.ConflictType.values.byName(item[1] as String)))
        .toList(),
  );

  @override
  Future<void> writeCache(SettingsManager manager, List<(String, GitManagerRs.ConflictType)> value) =>
      manager.setStringList(StorageKey.setman_conflicting, value.map((e) => "${e.$1}$conflictSeparator${e.$2.name}").toList());
}

final conflictingFilesProvider = AsyncNotifierProvider<ConflictingFilesNotifier, List<(String, GitManagerRs.ConflictType)>>(
  ConflictingFilesNotifier.new,
);

final isLoadingCommitsProvider = StateProvider<bool>((ref) => false);

class RecentCommitsNotifier extends CachedGitNotifier<List<GitManagerRs.Commit>> {
  bool _hasMoreCommits = true;

  @override
  Future<List<GitManagerRs.Commit>> readCache(SettingsManager manager) async {
    final cached = await manager.getStringList(StorageKey.setman_recentCommits);
    return cached.map((item) => CommitJson.fromJson(jsonDecode(utf8.fuse(base64).decode(item)))).toList();
  }

  @override
  Future<List<GitManagerRs.Commit>> fetchLive() => runGitOperation<List<GitManagerRs.Commit>>(
    LogType.RecentCommits,
    (event) =>
        event?["result"]?.map<GitManagerRs.Commit>((path) => CommitJson.fromJson(jsonDecode(utf8.fuse(base64).decode("$path")))).toList() ??
        <GitManagerRs.Commit>[],
  );

  Future<void> loadDiffStats() async {
    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    _scopedManager = manager;

    final current = state.valueOrNull ?? [];
    final missing = current.where((c) => c.additions == -1 && c.deletions == -1).map((c) => c.reference).toList();
    if (missing.isEmpty) return;

    final stats = await GitManager.getCommitDiffStats(missing, repoIndex: repoIndex);
    if (stats.isEmpty) return;

    final byReference = current.map((c) {
      final stat = stats[c.reference];
      if (stat == null) return c;
      return GitManagerRs.Commit(
        timestamp: c.timestamp,
        authorUsername: c.authorUsername,
        authorEmail: c.authorEmail,
        reference: c.reference,
        commitMessage: c.commitMessage,
        additions: stat.$1,
        deletions: stat.$2,
        unpulled: c.unpulled,
        unpushed: c.unpushed,
        tags: c.tags,
        signed: c.signed,
      );
    }).toList();

    if (await _isCurrentIndex(repoIndex)) {
      state = AsyncData(byReference);
      await writeCache(manager, byReference);
    }
  }

  @override
  Future<List<GitManagerRs.Commit>?> refresh() {
    return super.refresh();
  }

  @override
  Future<void> writeCache(SettingsManager manager, List<GitManagerRs.Commit> value) =>
      manager.setStringList(StorageKey.setman_recentCommits, value.map((item) => utf8.fuse(base64).encode(jsonEncode(item.toJson()))).toList());

  @override
  Future<List<GitManagerRs.Commit>> build() async {
    _hasMoreCommits = true;

    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    _scopedManager = manager;

    if (cacheOnly) return readCache(manager);

    var cancelled = false;
    ref.onDispose(() {
      cancelled = true;
      try {
        ref.read(isLoadingCommitsProvider.notifier).state = false;
      } catch (_) {}
    });

    final cached = await readCache(manager);

    if (cached.isEmpty) {
      try {
        ref.read(isLoadingCommitsProvider.notifier).state = true;
        final live = await fetchLive();
        await writeCache(manager, live);
        return live;
      } on OperationNotExecuted {
        return cached;
      } finally {
        if (!cancelled) ref.read(isLoadingCommitsProvider.notifier).state = false;
      }
    }

    () async {
      try {
        ref.read(isLoadingCommitsProvider.notifier).state = true;
        final live = await fetchLive();
        if (!cancelled && await _isCurrentIndex(repoIndex)) {
          state = AsyncData(live);
          await writeCache(manager, live);
        }
      } on OperationNotExecuted {
      } catch (e, s) {
        if (!cancelled && await _isCurrentIndex(repoIndex)) {
          state = AsyncData(cached);
        }
        Logger.logError(LogType.Global, e, s);
      } finally {
        if (!cancelled) {
          ref.read(isLoadingCommitsProvider.notifier).state = false;
        }
      }
    }();

    return cached;
  }

  Future<void> loadMore() async {
    if (cacheOnly || !_hasMoreCommits || ref.read(isLoadingCommitsProvider)) return;
    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    final current = state.valueOrNull ?? [];
    ref.read(isLoadingCommitsProvider.notifier).state = true;
    try {
      final moreCommits = await GitManager.getMoreRecentCommits(current.length);
      if (moreCommits == null) return;
      if (moreCommits.isEmpty) {
        _hasMoreCommits = false;
      } else if (await _isCurrentIndex(repoIndex)) {
        final updated = [...current, ...moreCommits];
        state = AsyncData(updated);
        await writeCache(manager, updated);
      }
    } finally {
      ref.read(isLoadingCommitsProvider.notifier).state = false;
    }
  }
}

final recentCommitsProvider = AsyncNotifierProvider<RecentCommitsNotifier, List<GitManagerRs.Commit>>(RecentCommitsNotifier.new);

class RecommendedActionNotifier extends CachedGitNotifier<int?> {
  @override
  Future<int?> readCache(SettingsManager manager) => manager.getIntNullable(StorageKey.setman_recommendedAction);

  @override
  Future<int?> fetchLive() async => (await _fetchAction(includeUncommittedFiles: false)).$1;

  Future<(int?, List<(String, int)>)> _fetchAction({required bool includeUncommittedFiles}) async {
    if (!includeUncommittedFiles) {
      final action = await runGitOperation<int?>(LogType.RecommendedAction, (event) => event?["result"]);
      return (action, const <(String, int)>[]);
    }
    return await runGitOperation<(int?, List<(String, int)>)>(
      LogType.RecommendedAction,
      (event) {
        final files = ((event?["uncommittedFiles"] as List?) ?? [])
            .map<(String, int)>((item) => ("${item[0]}", int.tryParse("${item[1]}") ?? 0))
            .toList();
        return (event?["result"] as int?, files);
      },
      {"includeUncommittedFiles": true},
    );
  }

  @override
  Future<void> writeCache(SettingsManager manager, int? value) => manager.setIntNullable(StorageKey.setman_recommendedAction, value);

  @override
  Future<int?> refresh() => _refresh(includeUncommittedFiles: false);

  Future<int?> refreshWithUncommittedFiles() => _refresh(includeUncommittedFiles: true);

  Future<int?> _refresh({required bool includeUncommittedFiles}) async {
    state = const AsyncLoading<int?>().copyWithPrevious(state);
    try {
      if (!includeUncommittedFiles) return await super.refresh();
      return await refreshWith(() async {
        final result = await _fetchAction(includeUncommittedFiles: true);
        await ref.read(uncommittedFilesProvider.notifier).set(result.$2);
        return result.$1;
      });
    } finally {
      state = AsyncData(state.valueOrNull);
    }
  }
}

final recommendedActionProvider = AsyncNotifierProvider<RecommendedActionNotifier, int?>(RecommendedActionNotifier.new);

class UncommittedFilesNotifier extends SettingNotifier<List<(String, int)>> {
  @override
  Future<List<(String, int)>> read(SettingsManager manager) async {
    final cached = await manager.getStringList(StorageKey.setman_uncommittedFilePaths);
    final result = <(String, int)>[];
    for (final item in cached) {
      final index = item.lastIndexOf(conflictSeparator);
      if (index < 0) continue;
      final status = int.tryParse(item.substring(index + conflictSeparator.length));
      if (status == null) continue;
      result.add((item.substring(0, index), status));
    }
    return result;
  }

  @override
  Future<void> write(SettingsManager manager, List<(String, int)> value) => manager.setStringList(
    StorageKey.setman_uncommittedFilePaths,
    value.map((item) => "${item.$1}$conflictSeparator${item.$2}").toList(),
  );

  @override
  Future<void> set(List<(String, int)> value) async {
    final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
    state = AsyncData(value);
    await write(manager, value);
  }
}

final uncommittedFilesProvider = AsyncNotifierProvider<UncommittedFilesNotifier, List<(String, int)>>(UncommittedFilesNotifier.new);

class NotificationSettingsNotifier extends SettingNotifier<NotificationSettings> {
  @override
  Future<NotificationSettings> read(SettingsManager manager) => NotificationSettings.load(manager);

  @override
  Future<void> write(SettingsManager manager, NotificationSettings value) => value.save(manager);
}

final notificationSettingsProvider = AsyncNotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
  NotificationSettingsNotifier.new,
);

class LastSyncMethodNotifier extends SettingNotifier<String> {
  @override
  Future<String> read(SettingsManager manager) => manager.getString(StorageKey.setman_lastSyncMethod);

  @override
  Future<void> write(SettingsManager manager, String value) => manager.setString(StorageKey.setman_lastSyncMethod, value);
}

final lastSyncMethodProvider = AsyncNotifierProvider<LastSyncMethodNotifier, String>(LastSyncMethodNotifier.new);

class LastSyncTimeNotifier extends SettingNotifier<int?> {
  @override
  Future<int?> read(SettingsManager manager) => manager.getIntNullable(StorageKey.setman_lastSyncTime);

  @override
  Future<void> write(SettingsManager manager, int? value) => manager.setIntNullable(StorageKey.setman_lastSyncTime, value);
}

final lastSyncTimeProvider = AsyncNotifierProvider<LastSyncTimeNotifier, int?>(LastSyncTimeNotifier.new);

class ClientModeEnabledNotifier extends SettingNotifier<bool> {
  @override
  Future<bool> read(SettingsManager manager) => manager.getClientModeEnabled();

  @override
  Future<void> write(SettingsManager manager, bool value) => manager.setBoolNullable(StorageKey.setman_clientModeEnabled, value);
}

final clientModeEnabledProvider = AsyncNotifierProvider<ClientModeEnabledNotifier, bool>(ClientModeEnabledNotifier.new);

class GitProviderNotifier extends AsyncNotifier<GitProvider> {
  @override
  Future<GitProvider> build() async {
    final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
    return await manager.getGitProvider();
  }
}

final gitProviderProvider = AsyncNotifierProvider<GitProviderNotifier, GitProvider>(GitProviderNotifier.new);

class PostFooterNotifier extends SettingNotifier<String> {
  @override
  Future<String> read(SettingsManager manager) => manager.getPostFooter();

  @override
  Future<void> write(SettingsManager manager, String value) => manager.setStringNullable(StorageKey.setman_postFooter, value);

  void clear() {
    manager.setStringNullable(StorageKey.setman_postFooter, null);
    ref.invalidateSelf();
  }
}

final postFooterProvider = AsyncNotifierProvider<PostFooterNotifier, String>(PostFooterNotifier.new);

class AuthorNameNotifier extends SettingNotifier<String> {
  @override
  Future<String> read(SettingsManager manager) => manager.getAuthorName();

  @override
  Future<void> write(SettingsManager manager, String value) => manager.setStringNullable(StorageKey.setman_authorName, value);

  void clear() {
    manager.setStringNullable(StorageKey.setman_authorName, null);
    ref.invalidateSelf();
  }
}

final authorNameProvider = AsyncNotifierProvider<AuthorNameNotifier, String>(AuthorNameNotifier.new);

class AuthorEmailNotifier extends SettingNotifier<String> {
  @override
  Future<String> read(SettingsManager manager) => manager.getAuthorEmail();

  @override
  Future<void> write(SettingsManager manager, String value) => manager.setStringNullable(StorageKey.setman_authorEmail, value);

  void clear() {
    manager.setStringNullable(StorageKey.setman_authorEmail, null);
    ref.invalidateSelf();
  }
}

final authorEmailProvider = AsyncNotifierProvider<AuthorEmailNotifier, String>(AuthorEmailNotifier.new);

class SyncMessageNotifier extends SettingNotifier<String> {
  @override
  Future<String> read(SettingsManager manager) => manager.getSyncMessage();

  @override
  Future<void> write(SettingsManager manager, String value) => manager.setStringNullable(StorageKey.setman_syncMessage, value);

  void clear() {
    manager.setStringNullable(StorageKey.setman_syncMessage, null);
    ref.invalidateSelf();
  }
}

final syncMessageProvider = AsyncNotifierProvider<SyncMessageNotifier, String>(SyncMessageNotifier.new);

class GithubScopedOauthNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
    return await manager.getBool(StorageKey.setman_githubScopedOauth);
  }
}

final githubScopedOauthProvider = AsyncNotifierProvider<GithubScopedOauthNotifier, bool>(GithubScopedOauthNotifier.new);

class IsAuthenticatedNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final provider = await ref.watch(gitProviderProvider.future);
    return provider == GitProvider.SSH
        ? (await uiSettingsManager.getGitSshAuthCredentials()).$2.isNotEmpty
        : (await uiSettingsManager.getGitHttpAuthCredentials()).$2.isNotEmpty;
  }
}

final isAuthenticatedProvider = AsyncNotifierProvider<IsAuthenticatedNotifier, bool>(IsAuthenticatedNotifier.new);

class RepoNamesNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() => repoManager.getStringList(StorageKey.repoman_repoNames);

  void set(List<String> value) {
    state = AsyncData(value);
    repoManager.setStringList(StorageKey.repoman_repoNames, value);
  }
}

final repoNamesProvider = AsyncNotifierProvider<RepoNamesNotifier, List<String>>(RepoNamesNotifier.new);

class RepoIndexNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() => repoManager.getInt(StorageKey.repoman_repoIndex);

  void set(int value) {
    state = AsyncData(value);
    repoManager.setInt(StorageKey.repoman_repoIndex, value);
  }
}

final repoIndexProvider = AsyncNotifierProvider<RepoIndexNotifier, int>(RepoIndexNotifier.new);

class SidebarRepoData {
  const SidebarRepoData({
    required this.name,
    required this.branchName,
    required this.recommendedAction,
    required this.lastSyncTimeMs,
    required this.unpushedCount,
    required this.unpulledCount,
    required this.hasConflict,
  });

  final String name;
  final String? branchName;
  final int? recommendedAction;
  final int? lastSyncTimeMs;
  final int unpushedCount;
  final int unpulledCount;
  final bool hasConflict;
}

final sidebarRepoProvider = FutureProvider.family<SidebarRepoData?, int>((ref, index) async {
  final names = await ref.watch(repoNamesProvider.future);
  if (index < 0 || index >= names.length) return null;
  final activeIndex = await ref.watch(repoIndexProvider.future);
  if (index == activeIndex) {
    final branchName = await ref.watch(branchNameProvider.future);
    final recommendedAction = await ref.watch(recommendedActionProvider.future);
    final lastSyncTimeMs = await ref.watch(lastSyncTimeProvider.future);
    final commits = await ref.watch(recentCommitsProvider.future);
    final conflicts = await ref.watch(conflictingFilesProvider.future);
    var unpushedCount = 0;
    var unpulledCount = 0;
    for (final commit in commits) {
      if (commit.unpushed) unpushedCount++;
      if (commit.unpulled) unpulledCount++;
    }
    return SidebarRepoData(
      name: names[index],
      branchName: branchName,
      recommendedAction: recommendedAction,
      lastSyncTimeMs: lastSyncTimeMs,
      unpushedCount: unpushedCount,
      unpulledCount: unpulledCount,
      hasConflict: conflicts.isNotEmpty,
    );
  }

  final manager = SettingsManager.forRepoName(names[index]);
  final values = await Future.wait<Object?>([
    manager.getStringNullable(StorageKey.setman_branchName),
    manager.getIntNullable(StorageKey.setman_recommendedAction),
    manager.getIntNullable(StorageKey.setman_lastSyncTime),
    manager.getStringList(StorageKey.setman_recentCommits),
    manager.getStringList(StorageKey.setman_conflicting),
  ]);
  var unpushedCount = 0;
  var unpulledCount = 0;
  for (final item in values[3] as List<String>) {
    try {
      final decoded = jsonDecode(utf8.fuse(base64).decode(item));
      if (decoded is Map) {
        if (decoded['unpushed'] == true) unpushedCount++;
        if (decoded['unpulled'] == true) unpulledCount++;
      }
    } catch (_) {}
  }
  return SidebarRepoData(
    name: names[index],
    branchName: values[0] as String?,
    recommendedAction: values[1] as int?,
    lastSyncTimeMs: values[2] as int?,
    unpushedCount: unpushedCount,
    unpulledCount: unpulledCount,
    hasConflict: (values[4] as List<String>).isNotEmpty,
  );
});

class FirstSyncConfig {
  const FirstSyncConfig({required this.mode, required this.apps, required this.scheduleUnit, required this.scheduleRate});

  final String mode;
  final List<String> apps;
  final String scheduleUnit;
  final int scheduleRate;

  String get signature => '$mode|${apps.join(',')}|$scheduleUnit|$scheduleRate';
}

final firstSyncConfigProvider = FutureProvider.autoDispose<FirstSyncConfig?>((ref) async {
  final step = await repoManager.getInt(StorageKey.repoman_onboardingStep);
  if (step == 5) return null;
  final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
  final manager = await SettingsManager.scoped(index);
  final mode = await manager.getString(StorageKey.setman_firstSyncMode);
  if (mode == 'none' || mode.isEmpty) return null;
  final apps = await manager.getStringList(StorageKey.setman_firstSyncApps);
  final unit = await manager.getString(StorageKey.setman_firstSyncScheduleUnit);
  final rate = await manager.getInt(StorageKey.setman_firstSyncScheduleRate);
  return FirstSyncConfig(mode: mode, apps: apps, scheduleUnit: unit, scheduleRate: rate);
});

class FeatureCountsNotifier extends AsyncNotifier<Map<ShowcaseFeature, int?>> {
  void bump(ShowcaseFeature feature, int delta) {
    final current = state.valueOrNull;
    if (current == null) return;
    final value = current[feature];
    if (value == null) return;
    state = AsyncData({...current, feature: value + delta});
  }

  @override
  Future<Map<ShowcaseFeature, int?>> build() async {
    final provider = await ref.watch(gitProviderProvider.future);
    if (!provider.isOAuthProvider) return {};
    final authenticated = await ref.watch(isAuthenticatedProvider.future);
    if (!authenticated) return {};
    final remoteUrlLink = await ref.watch(remoteUrlLinkProvider.future);
    final webUrl = remoteUrlLink?.$2;
    if (webUrl == null) return {};
    final githubAppOauth = await ref.watch(githubScopedOauthProvider.future);
    final accessToken = (await uiSettingsManager.getGitHttpAuthCredentials()).$2;
    if (accessToken.isEmpty) return {};
    final manager = GitProviderManager.getGitProviderManager(provider, githubAppOauth);
    if (manager == null) return {};
    final segments = Uri.parse(webUrl).pathSegments;
    final owner = segments[0];
    final repo = segments[1].replaceAll(RegExp(r'\.git$'), '');
    return await manager.getFeatureCounts(accessToken, owner, repo, ShowcaseFeature.uiAvailable.where((f) => f.hasCount).toList());
  }
}

final featureCountsProvider = AsyncNotifierProvider<FeatureCountsNotifier, Map<ShowcaseFeature, int?>>(FeatureCountsNotifier.new);

class GitDirPathNotifier extends AsyncNotifier<(String, String)?> {
  @override
  Future<(String, String)?> build() => uiSettingsManager.getGitDirPath();

  void set((String, String)? value) {
    state = AsyncData(value);
    uiSettingsManager.setGitDirPath(value?.$1 ?? "");
  }
}

final gitDirPathProvider = AsyncNotifierProvider<GitDirPathNotifier, (String, String)?>(GitDirPathNotifier.new);

class AiFeaturesEnabledNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => repoManager.getBool(StorageKey.repoman_aiFeaturesEnabled);

  void set(bool value) {
    state = AsyncData(value);
    repoManager.setBool(StorageKey.repoman_aiFeaturesEnabled, value);
  }
}

final aiFeaturesEnabledProvider = AsyncNotifierProvider<AiFeaturesEnabledNotifier, bool>(AiFeaturesEnabledNotifier.new);

class ShowEditorExperimentalNoticeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => repoManager.getBool(StorageKey.repoman_showEditorExperimentalNotice);

  void set(bool value) {
    state = AsyncData(value);
    repoManager.setBool(StorageKey.repoman_showEditorExperimentalNotice, value);
  }
}

final showEditorExperimentalNoticeProvider = AsyncNotifierProvider<ShowEditorExperimentalNoticeNotifier, bool>(
  ShowEditorExperimentalNoticeNotifier.new,
);

final aiKeyConfiguredProvider = StateProvider<bool>((ref) => false);

class PremiumStatusNotifier extends Notifier<bool?> {
  @override
  bool? build() {
    void listener() {
      state = premiumManager.hasPremiumNotifier.value;
    }

    premiumManager.hasPremiumNotifier.addListener(listener);
    ref.onDispose(() => premiumManager.hasPremiumNotifier.removeListener(listener));
    return premiumManager.hasPremiumNotifier.value;
  }

  void set(bool? value) {
    premiumManager.hasPremiumNotifier.value = value;
  }
}

final premiumStatusProvider = NotifierProvider<PremiumStatusNotifier, bool?>(PremiumStatusNotifier.new);

class RemoteNameNotifier extends SettingNotifier<String> {
  @override
  Future<String> read(SettingsManager manager) => manager.getRemote();

  @override
  Future<void> write(SettingsManager manager, String value) => manager.setStringNullable(StorageKey.setman_remote, value);
}

final remoteNameProvider = AsyncNotifierProvider<RemoteNameNotifier, String>(RemoteNameNotifier.new);

class PinnedShowcaseFeaturesNotifier extends SettingNotifier<List<String>> {
  @override
  Future<List<String>> read(SettingsManager manager) => manager.getStringList(StorageKey.setman_pinnedShowcaseFeatures);

  @override
  Future<void> write(SettingsManager manager, List<String> value) => manager.setStringList(StorageKey.setman_pinnedShowcaseFeatures, value);
}

final pinnedShowcaseFeaturesProvider = AsyncNotifierProvider<PinnedShowcaseFeaturesNotifier, List<String>>(PinnedShowcaseFeaturesNotifier.new);

class SubmodulePathsNotifier extends CachedGitNotifier<List<String>> {
  @override
  Future<List<String>> readCache(SettingsManager manager) => manager.getStringList(StorageKey.setman_submodulePaths);

  @override
  Future<List<String>> fetchLive() async {
    final dirPath = (await ref.read(gitDirPathProvider.future))?.$1;
    if (dirPath == null) return [];
    return runGitOperation<List<String>>(
      LogType.GetSubmodules,
      (event) => (event?["result"] as List?)?.map<String>((path) => "$path").toList() ?? <String>[],
      {"dir": dirPath},
    );
  }

  @override
  Future<void> writeCache(SettingsManager manager, List<String> value) => manager.setStringList(StorageKey.setman_submodulePaths, value);
}

final submodulePathsProvider = AsyncNotifierProvider<SubmodulePathsNotifier, List<String>>(SubmodulePathsNotifier.new);

void invalidateRepoSettingsProviders(WidgetRef ref) {
  ref.invalidate(notificationSettingsProvider);
  ref.invalidate(lastSyncMethodProvider);
  ref.invalidate(lastSyncTimeProvider);
  ref.invalidate(clientModeEnabledProvider);
  ref.invalidate(gitProviderProvider);
  ref.invalidate(postFooterProvider);
  ref.invalidate(authorNameProvider);
  ref.invalidate(authorEmailProvider);
  ref.invalidate(syncMessageProvider);
  ref.invalidate(githubScopedOauthProvider);
  ref.invalidate(isAuthenticatedProvider);
  ref.invalidate(repoNamesProvider);
  ref.invalidate(uncommittedFilesProvider);
  ref.invalidate(pinnedShowcaseFeaturesProvider);
  ref.invalidate(gitDirPathProvider);
  ref.invalidate(remoteNameProvider);
  ref.invalidate(sidebarRepoProvider);
  ref.invalidate(firstSyncConfigProvider);
}

void invalidateRepoScopedProviders(WidgetRef ref) {
  invalidateRepoSettingsProviders(ref);
  ref.invalidate(branchNameProvider);
  ref.invalidate(remoteUrlLinkProvider);
  ref.invalidate(listRemotesProvider);
  ref.invalidate(remotesProvider);
  ref.invalidate(authProfilesProvider);
  ref.invalidate(authProfileUsageProvider);
  ref.invalidate(branchNamesProvider);
  ref.invalidate(hasGitFiltersProvider);
  ref.invalidate(conflictingFilesProvider);
  ref.invalidate(recentCommitsProvider);
  ref.invalidate(recommendedActionProvider);
  ref.invalidate(submodulePathsProvider);
}
