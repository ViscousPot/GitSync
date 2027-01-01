import 'dart:io';

import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';

class SyncSettingsSnapshot {
  const SyncSettingsSnapshot({
    required this.accessibilityEnabled,
    required this.opened,
    required this.closed,
    required this.debounceSeconds,
    required this.apps,
    required this.scheduleEnabled,
    required this.scheduleUnit,
    required this.scheduleRate,
  });

  final bool accessibilityEnabled;
  final bool opened;
  final bool closed;
  final int debounceSeconds;
  final Set<String> apps;
  final bool scheduleEnabled;
  final String scheduleUnit;
  final int scheduleRate;

  static Future<SyncSettingsSnapshot> load(SettingsManager manager) async {
    final accessibilityEnabled = Platform.isIOS || await AccessibilityServiceHelper.isAccessibilityServiceEnabled();
    final opened = await manager.getBool(StorageKey.setman_syncOnAppOpened);
    final closed = await manager.getBool(StorageKey.setman_syncOnAppClosed);
    final debounceSeconds = await manager.getInt(StorageKey.setman_appSyncDebounceSeconds);
    final apps = await manager.getApplicationPackages();
    final schedule = await manager.getString(StorageKey.setman_schedule);
    final parts = schedule.split('|');
    final frequency = parts.isNotEmpty ? parts.first : 'never';
    final parsedRate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return SyncSettingsSnapshot(
      accessibilityEnabled: accessibilityEnabled,
      opened: opened,
      closed: closed,
      debounceSeconds: debounceSeconds,
      apps: apps,
      scheduleEnabled: frequency != 'never' && parsedRate > 0,
      scheduleUnit: ['min', 'hour', 'day', 'week'].contains(frequency) ? frequency : 'min',
      scheduleRate: parsedRate > 0 ? parsedRate : 15,
    );
  }
}
