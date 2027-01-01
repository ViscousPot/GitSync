import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:math' as math;
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/api/notification_settings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/page/unlock_premium.dart';
import 'package:GitSync/ui/page/code_editor.dart';
import 'package:GitSync/ui/page/logs_page.dart';
import 'package:GitSync/ui/page/image_viewer.dart';
import 'package:collection/collection.dart';
import 'package:cryptography/cryptography.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:ios_document_picker/ios_document_picker.dart';
import 'package:ios_document_picker/types.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constant/dimens.dart';
import '../ui/dialog/create_repository.dart' as CreateRepositoryDialog;
import '../ui/dialog/obisidian_git_found.dart' as ObsidianGitFoundDialog;
import '../ui/dialog/submodules_found.dart' as SubmodulesFoundDialog;
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:http/http.dart' as http;
import 'package:workmanager/workmanager.dart';

const int mergeConflictNotificationId = 1758;
Map<String, Timer> debounceTimers = {};
Map<String, VoidCallback> _callbacks = {};

class BetterOrientationBuilder extends StatelessWidget {
  const BetterOrientationBuilder({super.key, required this.builder});

  final OrientationWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return builder(context, MediaQuery.of(context).orientation);
  }
}

Future<void> initAsync(Future<void> Function() fn) async {
  await Future.delayed(Duration.zero, fn);
}

typedef WorkspaceRoutePusher = Future<T?> Function<T>(Route<T> route);

WorkspaceRoutePusher? workspaceRoutePusher;

Future<T?> pushWorkspaceRoute<T>(BuildContext context, Route<T> route) {
  final pusher = workspaceRoutePusher;
  if (pusher != null) return pusher(route);
  return Navigator.of(context, rootNavigator: true).push<T>(route);
}

Future<bool> requestStoragePerm([bool request = true]) async {
  Future<void> gitManagerInit() async => await GitManager.initializeLibgit2();

  if (Platform.isIOS) {
    await gitManagerInit();
    return true;
  }

  AndroidDeviceInfo androidInfo = await DeviceInfoPlugin().androidInfo;
  if (androidInfo.version.sdkInt <= 29) {
    var storageRequest = Permission.storage;
    if (await (request ? storageRequest.request().isGranted : storageRequest.isGranted)) {
      await gitManagerInit();
      return true;
    }
    return false;
  }

  var storageRequest = Permission.manageExternalStorage;
  if (await (request ? storageRequest.request().isGranted : storageRequest.isGranted)) {
    await gitManagerInit();
    return true;
  }
  return false;
}

Widget getBackButton(BuildContext context, Function() onPressed) => IconButton(
  onPressed: onPressed,
  icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG, semanticLabel: context.t.backLabel),
);

Widget getOpenInBrowserButton(String? url) => url == null
    ? const SizedBox.shrink()
    : IconButton(
        onPressed: () => launchUrl(Uri.parse(url)),
        icon: Builder(
          builder: (context) => FaIcon(FontAwesomeIcons.arrowUpRightFromSquare, color: context.colours.primaryLight, size: textMD, semanticLabel: context.t.launchInBrowser),
        ),
      );

void debounce(String index, int milliseconds, VoidCallback callback) {
  debounceTimers[index]?.cancel();
  _callbacks[index] = callback;
  debounceTimers[index] = Timer(Duration(milliseconds: milliseconds), callback);
}

void cancelDebounce(String index, [bool run = false]) {
  debounceTimers[index]?.cancel();
  if (run) {
    _callbacks[index]!();
  }
}

String formatBytes(int? bytes, [int precision = 2]) {
  if (bytes == null || bytes <= 0) return '0 B';
  final base = (math.log(bytes) / math.log(1024)).floor();
  final size = bytes / [1, 1024, 1048576, 1073741824, 1099511627776][base];
  final formattedSize = size.toStringAsFixed(precision);
  return '$formattedSize ${['B', 'KB', 'MB', 'GB', 'TB'][base]}';
}

Future<void> openLogViewer(BuildContext context, {List<(String, String)>? deviceInfoEntries}) async {
  final t = context.t;
  final Directory dir = await getTemporaryDirectory();
  final logsDir = Directory("${dir.path}/logs");

  List<File> logFiles = <File>[];
  if (logsDir.existsSync()) {
    logFiles.addAll(logsDir.listSync().whereType<File>().where((f) => RegExp(r'log_(\d+)\.log$').hasMatch(f.path)));
  } else {
    Fluttertoast.showToast(msg: t.noLogFilesFound, toastLength: Toast.LENGTH_SHORT, gravity: null);
    return;
  }

  if (logFiles.isEmpty) {
    logFiles = [File("${logsDir.path}/log_0.log")];
  }

  if (!logFiles[0].existsSync()) {
    Fluttertoast.showToast(msg: t.noLogFilesFound, toastLength: Toast.LENGTH_SHORT, gravity: null);
    return;
  }

  var entries = deviceInfoEntries;
  if (entries == null) {
    try {
      entries = await Logger.generateDeviceInfoEntries();
    } catch (_) {
      entries = const <(String, String)>[];
    }
  }

  await pushWorkspaceRoute(
    context,
    createLogsPageRoute(
      logFiles
          .map((logFile) => logFile.path)
          .sorted(
            (a, b) =>
                (int.tryParse(b.split("log_").last.replaceAll(".log", "")) ?? 0) - (int.tryParse(a.split("log_").last.replaceAll(".log", "")) ?? 0),
          )
          .toList(),
      deviceInfoEntries: entries,
    ),
  );
}

Future<void> sendMergeConflictNotification() async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    gitSyncNotifyChannelId,
    gitSyncNotifyChannelName,
    icon: gitSyncIconRes,
    importance: Importance.high,
    priority: Priority.high,
  );
  const NotificationDetails notificationDetails = NotificationDetails(android: androidDetails);

  await Logger.notificationsPlugin.show(
    mergeConflictNotificationId,
    mergeConflictNotificationTitle,
    mergeConflictNotificationBody,
    notificationDetails,
  );
}

Future<bool> hasNetworkConnection() async {
  return (await Connectivity().checkConnectivity())[0] != ConnectivityResult.none;
}

Future<void> showNetworkMessage(String message, {StorageKey<bool>? settingKey, int? repoIndex}) async {
  if (settingKey != null) {
    final manager = await SettingsManager.scoped(repoIndex ?? await repoManager.getInt(StorageKey.repoman_repoIndex));
    if (!await manager.getBool(settingKey)) return;
  }
  if (Platform.isIOS) {
    final active = await Logger.notificationsPlugin.getActiveNotifications();
    final alreadyShowing = active.any((n) => n.id == networkRetryNotificationId);
    final darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentBadge: false,
      presentSound: !alreadyShowing,
    );
    await Logger.notificationsPlugin.show(
      networkRetryNotificationId,
      appName,
      message,
      NotificationDetails(iOS: darwinDetails),
    );
  } else {
    await Fluttertoast.showToast(msg: message, toastLength: Toast.LENGTH_LONG, gravity: null);
  }
}

Future<bool> handleIfNetworkError(Object e, LogType retryKey, Map<String, dynamic>? retryEvent, {bool schedule = true}) async {
  final msg = e is AnyhowException ? e.message : e.toString();
  final s = gitSyncService.s;
  final retryCount = retryEvent?["retryCount"] as int? ?? 0;
  final rawRepoIndex = retryEvent?["repoman_repoIndex"] ?? retryEvent?["repomanRepoindex"] ?? retryEvent?["repoIndex"];
  final repoIndex = rawRepoIndex == null ? null : int.tryParse(rawRepoIndex.toString());
  final settingKey = schedule ? StorageKey.setman_notifyNetworkRetry : StorageKey.setman_notifyNetworkManual;
  if (GitManager.isNetworkStallError(msg)) {
    await showNetworkMessage(schedule ? s.networkStallRetry : s.networkStallManual, settingKey: settingKey, repoIndex: repoIndex);
    if (schedule) scheduleNetworkRetryOp(retryKey, retryEvent, retryCount: retryCount + 1);
    return true;
  }
  if (GitManager.isDnsErrorOnKnownHost(msg)) {
    await showNetworkMessage(schedule ? s.networkUnavailableRetry : s.networkUnavailableManual, settingKey: settingKey, repoIndex: repoIndex);
    if (schedule) scheduleNetworkRetryOp(retryKey, retryEvent, retryCount: retryCount + 1);
    return true;
  }
  if (GitManager.isNetworkUnavailableError(msg) && !await hasNetworkConnection()) {
    await showNetworkMessage(schedule ? s.networkUnavailableRetry : s.networkUnavailableManual, settingKey: settingKey, repoIndex: repoIndex);
    if (schedule) scheduleNetworkRetryOp(retryKey, retryEvent, retryCount: retryCount + 1);
    return true;
  }
  return false;
}

void scheduleNetworkRetryOp(LogType operation, Map<String, dynamic>? event, {int retryCount = 0}) {
  const maxRetries = 5;
  if (retryCount >= maxRetries) return;

  final repoTag = event?["repoman_repoIndex"] ?? event?["repomanRepoindex"] ?? '';
  final uniqueName = "$networkRetrySyncKey${operation.name}_$repoTag";
  final delay = Duration(seconds: 30 * math.pow(2, retryCount).toInt());
  Workmanager().registerOneOffTask(
    uniqueName,
    uniqueName,
    inputData: {
      "operation": operation.name,
      "event": jsonEncode(event ?? const {}),
      "retryCount": retryCount,
    },
    existingWorkPolicy: ExistingWorkPolicy.replace,
    initialDelay: delay,
    constraints: Constraints(networkType: NetworkType.connected),
  );
}


Future<String?> pickDirectory() async {
  try {
    if (Platform.isAndroid) {
      final path = await FilePicker.platform.getDirectoryPath();
      if (path?.startsWith("/storage/home") == true) return path!.replaceFirst("/storage/home", "/storage/emulated/0/Documents");
      if (path == "/") return null;
      return path;
    }

    final iosDocumentPickerPlugin = IosDocumentPicker();
    var result = await iosDocumentPickerPlugin.pick(IosDocumentPickerType.directory, multiple: false);
    if (result == null) {
      return null;
    }

    return result[0].bookmark;
  } catch (e, st) {
    Logger.logError(LogType.SelectDirectory, e, st);
  }
  return null;
}

String getDirectoryNameFromCloneUrl(String cloneUrl) {
  cloneUrl = cloneUrl.replaceAll(RegExp(r'https?://'), '');

  int atIndex = cloneUrl.indexOf('@');
  if (atIndex != -1) {
    cloneUrl = cloneUrl.substring(atIndex + 1);
  }

  cloneUrl = cloneUrl.split(':').last;

  if (cloneUrl.endsWith('.git')) {
    cloneUrl = cloneUrl.substring(0, cloneUrl.length - 4);
  }

  List<String> parts = cloneUrl.split('/');
  String repositoryName = parts.last;

  return repositoryName;
}

TextSelectionToolbar globalContextMenuBuilder(BuildContext context, EditableTextState editableTextState) => TextSelectionToolbar(
  anchorAbove: editableTextState.contextMenuAnchors.primaryAnchor,
  anchorBelow: editableTextState.contextMenuAnchors.secondaryAnchor ?? Offset.zero,
  toolbarBuilder: (context, child) => Material(
    borderRadius: const BorderRadius.all(cornerRadiusMax),
    clipBehavior: Clip.antiAlias,
    color: context.colours.primaryDark,
    elevation: 1.0,
    type: MaterialType.card,
    child: child,
  ),
  children: editableTextState.contextMenuButtonItems.indexed.map(((int, ContextMenuButtonItem) indexedButtonItem) {
    return TextSelectionToolbarTextButton(
      padding: TextSelectionToolbarTextButton.getPadding(indexedButtonItem.$1, editableTextState.contextMenuButtonItems.length),
      alignment: AlignmentDirectional.centerStart,
      onPressed: indexedButtonItem.$2.onPressed,
      child: Text(
        AdaptiveTextSelectionToolbar.getButtonLabel(context, indexedButtonItem.$2),
        style: TextStyle(fontSize: textMD, color: context.colours.primaryLight, fontWeight: FontWeight.w500),
      ),
    );
  }).toList(),
);

Future<T?> waitFor<T>(Future<T?> Function() fn, {int maxWaitSeconds = 30}) async {
  final end = DateTime.now().add(Duration(seconds: maxWaitSeconds));
  while (DateTime.now().isBefore(end)) {
    try {
      final result = await fn();
      if (result == null) return null;
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 100));
  }
  return await fn();
}

String buildAccessRefreshToken(String accessToken, DateTime? expirationDate, String? refreshToken) => refreshToken == null
    ? accessToken
    : "$accessToken$conflictSeparator${expirationDate == null ? "" : "${expirationDate.millisecondsSinceEpoch}$conflictSeparator"}$refreshToken";

Future<bool> validateOrInitGitDir(BuildContext context, String dir, {SettingsManager? manager}) async {
  final isGit = await useDirectory(dir, (_) async {}, (path) async {
    return GitManager.isGitDir(path);
  });

  final oAuthInfo = await _getOAuthInfo(manager);
  final dirName = dir.split('/').last.split('\\').last;

  // Resolve the actual git dir path for direct addRemote calls
  final resolvedPath = await useDirectory<String>(dir, (_) async => null, (path) async => path);

  if (isGit == true) {
    if (oAuthInfo != null && resolvedPath != null) {
      final remotes = await runGitOperation<List<String>>(
        LogType.ListRemotes,
        (event) => (event?["result"] as List?)?.map<String>((r) => "$r").toList() ?? <String>[],
        {'dirPath': resolvedPath},
      );
      if (remotes.isEmpty) {
        await _offerCreateRemoteForDir(context, dirName, oAuthInfo, resolvedPath);
      }
    }
    return true;
  }

  final result = await CreateRepositoryDialog.showDialog(
    context,
    hasOAuth: oAuthInfo != null,
    providerName: oAuthInfo?.$1.name,
    repoAlreadyExists: false,
    defaultRepoName: dirName,
  );
  if (result == null) return false;

  final success = await useDirectory(dir, (_) async {}, (path) async {
    return runGitOperation<bool>(
      LogType.InitRepo,
      (event) => event?['result'] as bool,
      {'dirPath': path},
    );
  });
  if (success != true) return false;

  if (result.createRemote && result.repoName != null) {
    await _performRemoteRepoCreation(context, result.repoName!, result.isPrivate, result.initMainBranch, oAuthInfo!, resolvedPath, manager);
  }

  return true;
}

Future<(GitProvider, String, String, bool)?> _getOAuthInfo([SettingsManager? manager]) async {
  final settingsManager = manager ?? uiSettingsManager;
  final provider = await settingsManager.getGitProvider();
  if (!provider.isOAuthProvider) return null;
  final credentials = await settingsManager.getGitHttpAuthCredentials();
  if (credentials.$2.isEmpty) return null;
  final githubAppOauth = await settingsManager.getBool(StorageKey.setman_githubScopedOauth);
  return (provider, credentials.$1, credentials.$2, githubAppOauth);
}

Future<void> _offerCreateRemoteForDir(BuildContext context, String dirName, (GitProvider, String, String, bool) oAuthInfo, String? dirPath) async {
  final result = await CreateRepositoryDialog.showDialog(
    context,
    hasOAuth: true,
    providerName: oAuthInfo.$1.name,
    repoAlreadyExists: true,
    defaultRepoName: dirName,
  );

  if (result == null || !result.createRemote || result.repoName == null) return;

  await _performRemoteRepoCreation(context, result.repoName!, result.isPrivate, result.initMainBranch, oAuthInfo, dirPath);
}

Future<void> _performRemoteRepoCreation(
  BuildContext context,
  String repoName,
  bool isPrivate,
  bool initMainBranch,
  (GitProvider, String, String, bool) oAuthInfo,
  String? dirPath, [
  SettingsManager? settingsOverride,
]) async {
  final t = context.t;
  final settingsManager = settingsOverride ?? uiSettingsManager;
  Fluttertoast.showToast(msg: t.creatingRemoteRepo);

  final manager = GitProviderManager.getGitProviderManager(oAuthInfo.$1, oAuthInfo.$4);
  if (manager == null) return;

  final createResult = await manager.createRepo(oAuthInfo.$3, oAuthInfo.$2, repoName, isPrivate);
  if (createResult == null) {
    Fluttertoast.showToast(msg: t.remoteRepoCreateFailed);
    return;
  }

  await GitManager.addRemote("origin", createResult.$1, dirPathOverride: dirPath);

  if (initMainBranch && dirPath != null) {
    try {
      final authorName = await settingsManager.getAuthorName();
      final authorEmail = await settingsManager.getAuthorEmail();
      final author = (authorName.isNotEmpty ? authorName : oAuthInfo.$2, authorEmail.isNotEmpty ? authorEmail : oAuthInfo.$2);
      await GitManager.initialCommit(dirPath, author, "Initial commit");
      await GitManager.initialPush(dirPath, "origin", oAuthInfo.$1.name, (oAuthInfo.$2, oAuthInfo.$3));
    } catch (_) {
      // Non-fatal — repo is still usable, just without the initial branch setup
    }
  }

  Fluttertoast.showToast(msg: t.remoteRepoCreated);
}

Future<void> offerCreateRemoteForExistingRepo(BuildContext context, String dir) async {
  final oAuthInfo = await _getOAuthInfo();
  if (oAuthInfo == null) return;

  final remotes = await GitManager.listRemotes();
  if (remotes.isNotEmpty) return;

  final dirName = dir.split('/').last.split('\\').last;
  final resolvedPath = await useDirectory<String>(dir, (_) async => null, (path) async => path);
  final result = await CreateRepositoryDialog.showDialog(
    context,
    hasOAuth: true,
    providerName: oAuthInfo.$1.name,
    repoAlreadyExists: true,
    defaultRepoName: dirName,
  );
  if (result != null && result.createRemote && result.repoName != null) {
    await _performRemoteRepoCreation(context, result.repoName!, result.isPrivate, result.initMainBranch, oAuthInfo, resolvedPath);
  }
}

Future<List<String>> setGitDirPathGetSubmodules(
  BuildContext context,
  String dir,
  WidgetRef ref, {
  SettingsManager? manager,
  bool handleSubmodules = true,
}) async {
  final settingsManager = manager ?? uiSettingsManager;
  await settingsManager.setGitDirPath(dir);
  if (manager == null) ref.invalidate(gitDirPathProvider);

  final dirPath = (await settingsManager.getGitDirPath())?.$1;
  if (dirPath != null) {
    await useDirectory(dirPath, (bookmarkPath) async => await settingsManager.setGitDirPath(bookmarkPath, true), (dirPath) async {
      if (await Directory('$dirPath/$obsidianPath').exists() && await Directory('$dirPath/$obsidianGitPath').exists()) {
        await ObsidianGitFoundDialog.showDialog(context, () async {
          launchUrl(Uri.parse(concurrentRepositoryAccessLink));
        });
      }
    });
  }

  final submodulePaths = await runGitOperation<List<String>>(
    LogType.GetSubmodules,
    (event) => (event?["result"] as List?)?.map<String>((path) => "$path").toList() ?? <String>[],
    {"dir": dir},
  );

  if (handleSubmodules) await handleSubmoduleContainers(context, submodulePaths, ref);
  return submodulePaths;
}

Future<void> handleSubmoduleContainers(BuildContext context, List<String> submodulePaths, WidgetRef ref) async {
  if (submodulePaths.isEmpty) return;
  Future<void> addSubmodules() async {
    List<String> repomanReponames = List.from(await repoManager.getStringList(StorageKey.repoman_repoNames));
    String currentContainerName = await repoManager.getRepoName(await repoManager.getInt(StorageKey.repoman_repoIndex));
    final curentClientModeEnabled = await uiSettingsManager.getClientModeEnabled();
    final currentSyncMessage = await uiSettingsManager.getSyncMessage();
    final currentSyncMessageTimeFormat = await uiSettingsManager.getSyncMessageTimeFormat();
    final currentDirPath = await uiSettingsManager.getString(StorageKey.setman_gitDirPath);
    final currentAuthorName = await uiSettingsManager.getAuthorName();
    final currentAuthorEmail = await uiSettingsManager.getAuthorEmail();
    final currentGitCommitSigningPassphrase = await uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningPassphrase);
    final currentGitCommitSigningKey = await uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);
    final currentRemote = await uiSettingsManager.getRemote();
    final currentRemoteAuthProfiles = await uiSettingsManager.getRemoteAuthProfiles();
    final currentActiveAuthProfileId = await uiSettingsManager.getActiveAuthProfileId();
    final currentSyncMessageEnabled = await uiSettingsManager.getBool(StorageKey.setman_syncMessageEnabled);
    final currentNotifications = await NotificationSettings.load(uiSettingsManager);
    final currentLastSyncMethod = await uiSettingsManager.getString(StorageKey.setman_lastSyncMethod);

    for (var path in submodulePaths) {
      String containerName = "$currentContainerName-${path.split("/").last}";

      if (repomanReponames.contains(containerName)) {
        containerName = "${containerName}_alt";
      }

      repomanReponames = [...repomanReponames, containerName];

      await repoManager.setStringList(StorageKey.repoman_repoNames, repomanReponames);

      final tempSettingsManager = SettingsManager();
      await tempSettingsManager.reinit(repoIndex: repomanReponames.indexOf(containerName));

      await tempSettingsManager.setBoolNullable(StorageKey.setman_clientModeEnabled, curentClientModeEnabled);
      await tempSettingsManager.setStringNullable(StorageKey.setman_authorName, currentAuthorName);
      await tempSettingsManager.setStringNullable(StorageKey.setman_authorEmail, currentAuthorEmail);
      await tempSettingsManager.setStringNullable(StorageKey.setman_syncMessage, currentSyncMessage);
      await tempSettingsManager.setStringNullable(StorageKey.setman_syncMessageTimeFormat, currentSyncMessageTimeFormat);
      await tempSettingsManager.setStringNullable(StorageKey.setman_remote, currentRemote);
      await tempSettingsManager.setBool(StorageKey.setman_syncMessageEnabled, currentSyncMessageEnabled);
      await currentNotifications.save(tempSettingsManager);
      final submoduleAuthProfiles = {...currentRemoteAuthProfiles};
      if (currentActiveAuthProfileId != null && submoduleAuthProfiles[currentRemote] == null) {
        submoduleAuthProfiles[currentRemote] = currentActiveAuthProfileId;
      }
      await tempSettingsManager.setRemoteAuthProfiles(submoduleAuthProfiles);
      await tempSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningPassphrase, currentGitCommitSigningPassphrase);
      await tempSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningKey, currentGitCommitSigningKey);
      await tempSettingsManager.setString(StorageKey.setman_lastSyncMethod, currentLastSyncMethod);

      if (Platform.isIOS) {
        final bookmarkParts = currentDirPath.split(conflictSeparator);
        final bookmark = bookmarkParts.first;
        final pathSuffix = currentDirPath.contains(conflictSeparator) ? bookmarkParts.last : "";
        await tempSettingsManager.setGitDirPath("$bookmark$conflictSeparator${pathSuffix.isEmpty ? path : "$pathSuffix/$path"}");
      } else {
        await tempSettingsManager.setGitDirPath("$currentDirPath/$path");
      }
    }

    await repoManager.setInt(StorageKey.repoman_repoIndex, min(repomanReponames.length, repomanReponames.indexOf(currentContainerName) + 1));
    await uiSettingsManager.reinit();
  }

  await SubmodulesFoundDialog.showDialog(context, () async {
    if (premiumManager.hasPremiumNotifier.value != true) {
      final result = await pushWorkspaceRoute(context, createUnlockPremiumRoute(context, {}));
      if (result == true) {
        await addSubmodules();
      }
      return;
    }
    await addSubmodules();
  });
}

Future<T?> useDirectory<T>(
  String bookmarkPath,
  Future<void> Function(String) setBookmarkPath,
  Future<T?> Function(String path) useAccess, [
  bool createDir = false,
]) async {
  Future<T?> preUseAccess(String path) async {
    final dir = Directory(path);
    if (!createDir && !await dir.exists()) {
      return null;
    }

    return await useAccess(path);
  }

  if (Platform.isAndroid) return await preUseAccess(bookmarkPath);

  if (bookmarkPath.isEmpty) return null;

  final iosDocumentPickerPlugin = IosDocumentPicker();
  String? path;

  final bookmarkParts = bookmarkPath.split(conflictSeparator);
  final bookmark = bookmarkParts.first;
  final pathSuffix = bookmarkPath.contains(conflictSeparator) ? bookmarkParts.last : "";

  try {
    final bookmarkAndPath = await iosDocumentPickerPlugin.resolveBookmark(bookmark, isDirectory: true);
    if (bookmarkAndPath == null) {
      Logger.logError(LogType.SelectDirectory, noFolderAccessError, StackTrace.fromString(""));
      return null;
    }
    await setBookmarkPath(bookmarkAndPath.$1);
    path = pathSuffix.isEmpty ? bookmarkAndPath.$2 : "${bookmarkAndPath.$2}/$pathSuffix";
  } catch (e) {
    Logger.logError(LogType.SelectDirectory, noFolderAccessError, StackTrace.fromString("$e"));
    return null;
  }

  if (path.isEmpty) {
    return null;
  }

  final hasAccess = await iosDocumentPickerPlugin.startAccessing(path);
  if (!hasAccess) {
    Logger.logError(LogType.SelectDirectory, noFolderAccessError, StackTrace.fromString(""));
    return null;
  }

  final result = await preUseAccess(path);

  debounce("$iosFolderAccessDebounceReference-$path", 60000, () async => await iosDocumentPickerPlugin.stopAccessing(path!));

  return result;
}

Future<String> encryptMap(Map<String, dynamic> data, String password) async {
  final salt = _randomBytes(16);
  final key = await _deriveKey(password, salt);
  final nonce = _randomBytes(12);
  final encrypter = encrypt.Encrypter(encrypt.AES(encrypt.Key(key), mode: encrypt.AESMode.gcm));
  final json = jsonEncode(data);
  final encrypted = encrypter.encrypt(json, iv: encrypt.IV(Uint8List.fromList(nonce)));

  final result = <int>[...salt, ...nonce, ...encrypted.bytes];
  return base64Encode(result);
}

Future<Map<String, dynamic>> decryptMap(String encryptedBase64, String password) async {
  final data = base64Decode(encryptedBase64);
  final salt = data.sublist(0, 16);
  final nonce = data.sublist(16, 28);
  final ciphertext = data.sublist(28);
  final key = await _deriveKey(password, salt);
  final encrypter = encrypt.Encrypter(encrypt.AES(encrypt.Key(key), mode: encrypt.AESMode.gcm));
  final decrypted = encrypter.decrypt(encrypt.Encrypted(ciphertext), iv: encrypt.IV(nonce));
  return jsonDecode(decrypted);
}

Future<Uint8List> _deriveKey(String password, List<int> salt, {int iterations = 100000, int keyLength = 32}) async {
  final pbkdf2 = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: keyLength * 8);
  final secretKey = await pbkdf2.deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
  final keyBytes = await secretKey.extractBytes();
  return Uint8List.fromList(keyBytes);
}

List<int> _randomBytes(int length) {
  final rand = Random.secure();
  return List<int>.generate(length, (_) => rand.nextInt(256));
}

Future<http.Response> httpGet(Uri url, {Map<String, String>? headers}) => http
    .get(url, headers: headers)
    .timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        return http.Response('Error', 408);
      },
    );

Future<http.Response> httpPost(Uri url, {Map<String, String>? headers, Object? body}) => http
    .post(url, headers: headers, body: body)
    .timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        return http.Response('Error', 408);
      },
    );

Future<http.Response> httpPatch(Uri url, {Map<String, String>? headers, Object? body}) => http
    .patch(url, headers: headers, body: body)
    .timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        return http.Response('Error', 408);
      },
    );

Future<http.Response> httpPut(Uri url, {Map<String, String>? headers, Object? body}) => http
    .put(url, headers: headers, body: body)
    .timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        return http.Response('Error', 408);
      },
    );

Future<http.Response> httpDelete(Uri url, {Map<String, String>? headers, Object? body}) => http
    .delete(url, headers: headers, body: body)
    .timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        return http.Response('Error', 408);
      },
    );

const imageExtensions = [".png", ".jpg", ".jpeg", ".gif", ".webp", ".bmp", ".wbmp"];
bool viewOrEditFile(BuildContext context, String path, [check = false, embedded = false]) {
  Future<void> pushRoute(Route route) => embedded ? Navigator.of(context).push(route) : pushWorkspaceRoute(context, route);
  try {
    if (check) return true;
    File(path).readAsStringSync();
    initAsync(() async {
      await pushRoute(createCodeEditorRoute([path]));
    });
  } catch (e) {
    print(e);
    if (imageExtensions.any((item) => path.endsWith(item))) {
      if (check) return true;
      initAsync(() async {
        await pushRoute(createImageViewerRoute(path: path));
      });
    } else {
      if (check) return false;
      Fluttertoast.showToast(msg: "Editing unavailable for ${path}", toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }
  return true;
}

extension ValueNotifierExtension on RestorableValue<bool> {
  Future<bool> waitForFalse({Duration? timeout}) {
    if (value == false) return Future.value(false);

    final completer = Completer<bool>();
    late void Function() listener;

    listener = () {
      if (value == false && !completer.isCompleted) {
        removeListener(listener);
        completer.complete(false);
      }
    };

    addListener(listener);

    Future<bool> result = completer.future.whenComplete(() {
      try {
        removeListener(listener);
      } catch (_) {}
    });

    if (timeout != null) {
      result = result.timeout(
        timeout,
        onTimeout: () {
          try {
            removeListener(listener);
          } catch (_) {}
          throw TimeoutException('waitForFalse timed out after $timeout');
        },
      );
    }

    return result;
  }
}

enum RemoteScheme { https, ssh, unknown }

RemoteScheme detectRemoteScheme(String? url) {
  if (url == null || url.isEmpty) return RemoteScheme.unknown;
  final u = url.trim();
  if (u.startsWith('http://') || u.startsWith('https://')) return RemoteScheme.https;
  if (u.startsWith('ssh://') || RegExp(r'^[A-Za-z0-9_.-]+@[^:]+:').hasMatch(u)) return RemoteScheme.ssh;
  return RemoteScheme.unknown;
}

String? remoteAuthMismatch(String? url, GitProvider? provider) {
  if (provider == null) return null;
  final scheme = detectRemoteScheme(url);
  if (scheme == RemoteScheme.unknown) return null;
  final providerIsHttps = provider != GitProvider.SSH;
  if (scheme == RemoteScheme.https && !providerIsHttps) return 'httpsWithSshAuth';
  if (scheme == RemoteScheme.ssh && providerIsHttps) return 'sshWithHttpsAuth';
  return null;
}


(String, String) parseOwnerRepo(String remoteWebUrl) {
  final segments = Uri.parse(remoteWebUrl).pathSegments;
  return (segments[0], segments[1].replaceAll(RegExp(r'\.git$'), ''));
}
