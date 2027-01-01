import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';

class NotificationSettings {
  const NotificationSettings({
    required this.syncActivity,
    required this.syncComplete,
    required this.syncBlocked,
    required this.mergeConflict,
    required this.bugReport,
    required this.networkRetry,
    required this.networkManual,
    required this.networkRetryComplete,
  });

  static const defaults = NotificationSettings(
    syncActivity: true,
    syncComplete: true,
    syncBlocked: true,
    mergeConflict: true,
    bugReport: true,
    networkRetry: false,
    networkManual: false,
    networkRetryComplete: false,
  );

  static const disabled = NotificationSettings(
    syncActivity: false,
    syncComplete: false,
    syncBlocked: false,
    mergeConflict: false,
    bugReport: false,
    networkRetry: false,
    networkManual: false,
    networkRetryComplete: false,
  );

  final bool syncActivity;
  final bool syncComplete;
  final bool syncBlocked;
  final bool mergeConflict;
  final bool bugReport;
  final bool networkRetry;
  final bool networkManual;
  final bool networkRetryComplete;

  int get enabledCount => [
    syncActivity,
    syncComplete,
    syncBlocked,
    mergeConflict,
    bugReport,
    networkRetry,
    networkManual,
    networkRetryComplete,
  ].where((enabled) => enabled).length;

  bool get hasNonEssentialNotifications =>
      syncActivity || syncComplete || networkRetry || networkManual || networkRetryComplete;

  NotificationSettings copyWith({
    bool? syncActivity,
    bool? syncComplete,
    bool? syncBlocked,
    bool? mergeConflict,
    bool? bugReport,
    bool? networkRetry,
    bool? networkManual,
    bool? networkRetryComplete,
  }) => NotificationSettings(
    syncActivity: syncActivity ?? this.syncActivity,
    syncComplete: syncComplete ?? this.syncComplete,
    syncBlocked: syncBlocked ?? this.syncBlocked,
    mergeConflict: mergeConflict ?? this.mergeConflict,
    bugReport: bugReport ?? this.bugReport,
    networkRetry: networkRetry ?? this.networkRetry,
    networkManual: networkManual ?? this.networkManual,
    networkRetryComplete: networkRetryComplete ?? this.networkRetryComplete,
  );

  static Future<NotificationSettings> load(SettingsManager manager) async => NotificationSettings(
    syncActivity: await manager.getBool(StorageKey.setman_notifySyncActivity),
    syncComplete: await manager.getBool(StorageKey.setman_notifySyncComplete),
    syncBlocked: await manager.getBool(StorageKey.setman_notifySyncBlocked),
    mergeConflict: await manager.getBool(StorageKey.setman_notifyMergeConflict),
    bugReport: await manager.getBool(StorageKey.setman_notifyBugReport),
    networkRetry: await manager.getBool(StorageKey.setman_notifyNetworkRetry),
    networkManual: await manager.getBool(StorageKey.setman_notifyNetworkManual),
    networkRetryComplete: await manager.getBool(StorageKey.setman_notifyNetworkRetryComplete),
  );

  Future<void> save(SettingsManager manager) async {
    await manager.setBool(StorageKey.setman_notifySyncActivity, syncActivity);
    await manager.setBool(StorageKey.setman_notifySyncComplete, syncComplete);
    await manager.setBool(StorageKey.setman_notifySyncBlocked, syncBlocked);
    await manager.setBool(StorageKey.setman_notifyMergeConflict, mergeConflict);
    await manager.setBool(StorageKey.setman_notifyBugReport, bugReport);
    await manager.setBool(StorageKey.setman_notifyNetworkRetry, networkRetry);
    await manager.setBool(StorageKey.setman_notifyNetworkManual, networkManual);
    await manager.setBool(StorageKey.setman_notifyNetworkRetryComplete, networkRetryComplete);
  }
}
