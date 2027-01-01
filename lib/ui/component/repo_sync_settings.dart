import 'dart:io';

import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/api/notification_settings.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/dialog/sync_settings_sheets.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

class RepoSyncSettings extends StatefulWidget {
  const RepoSyncSettings({super.key});

  @override
  State<RepoSyncSettings> createState() => _RepoSyncSettingsState();
}

class _RepoSyncSettingsState extends State<RepoSyncSettings> with WidgetsBindingObserver {
  bool _loading = true;
  int _repoIndex = 0;
  bool _accessibilityEnabled = false;
  bool _opened = false;
  bool _closed = false;
  int _appSyncDebounceSeconds = 60;
  Set<String> _apps = {};
  bool _scheduleEnabled = false;
  String _scheduleUnit = 'min';
  int _scheduleRate = 15;
  Set<QuickSyncOption> _quickSelected = {};
  NotificationSettings _notifications = NotificationSettings.defaults;
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final token = ++_loadToken;
    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    final accessibilityEnabled = Platform.isIOS ? true : await AccessibilityServiceHelper.isAccessibilityServiceEnabled();
    final opened = await manager.getBool(StorageKey.setman_syncOnAppOpened);
    final closed = await manager.getBool(StorageKey.setman_syncOnAppClosed);
    final appSyncDebounceSeconds = await manager.getInt(StorageKey.setman_appSyncDebounceSeconds);
    final apps = await manager.getApplicationPackages();
    final schedule = await manager.getString(StorageKey.setman_schedule);
    final parts = schedule.split('|');
    final frequency = parts.isNotEmpty ? parts.first : 'never';
    final parsedRate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final scheduleEnabled = frequency != 'never' && parsedRate > 0;
    final scheduleUnit = ['min', 'hour', 'day', 'week'].contains(frequency) ? frequency : 'min';
    final quickSelected = await loadQuickSyncSelection(repoIndex);
    final notifications = await NotificationSettings.load(manager);
    if (!mounted || token != _loadToken) return;
    setState(() {
      _loading = false;
      _repoIndex = repoIndex;
      _accessibilityEnabled = accessibilityEnabled;
      _opened = opened;
      _closed = closed;
      _appSyncDebounceSeconds = appSyncDebounceSeconds;
      _apps = apps;
      _scheduleEnabled = scheduleEnabled;
      _scheduleUnit = scheduleUnit;
      _scheduleRate = parsedRate > 0 ? parsedRate : 15;
      _quickSelected = quickSelected;
      _notifications = notifications;
    });
  }

  Future<void> _openAppSyncSheet() => showAppSyncSheet(
    context,
    repoIndex: _repoIndex,
    accessibilityEnabled: _accessibilityEnabled,
    opened: _opened,
    closed: _closed,
    apps: _apps,
    debounceSeconds: _appSyncDebounceSeconds,
    onChanged: _load,
  );

  Future<void> _openScheduledSyncSheet() => showScheduledSyncSheet(
    context,
    repoIndex: _repoIndex,
    enabled: _scheduleEnabled,
    unit: _scheduleUnit,
    rate: _scheduleRate,
    onChanged: _load,
  );

  Future<void> _openQuickSyncSheet() {
    final visible = visibleQuickSyncOptions();
    return showQuickSyncSheet(
      context,
      repoIndex: _repoIndex,
      selected: _quickSelected.where(visible.contains).toSet(),
      onChanged: _load,
    );
  }

  Future<void> _openNotificationsSheet() => showNotificationsSheet(
    context,
    repoIndex: _repoIndex,
    settings: _notifications,
    onChanged: _load,
  );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UiSectionLabel(context.t.syncSection),
          Padding(
            padding: EdgeInsets.symmetric(vertical: spaceMD),
            child: Center(
              child: SizedBox(
                width: textMD,
                height: textMD,
                child: CircularProgressIndicator(color: context.colours.primaryLight),
              ),
            ),
          ),
        ],
      );
    }

    final accessibilityEnabled = Platform.isIOS || _accessibilityEnabled;
    final appEnabled = _opened || _closed;
    final quickSelected = visibleQuickSyncOptions().where(_quickSelected.contains).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiSectionLabel(context.t.syncSection),
        UiSettingsRow(
          icon: FontAwesomeIcons.mobileScreenButton,
          title: context.t.appSync,
          subtitle: !accessibilityEnabled
              ? context.t.accessibilityServiceRequired
              : appSyncSummary(context, opened: _opened, closed: _closed),
          status: !accessibilityEnabled ? context.t.permissionRequired : (appEnabled ? context.t.statusOn : context.t.statusOff),
          statusColor: !accessibilityEnabled
              ? context.colours.secondaryWarning.withAlpha(80)
              : (appEnabled ? context.colours.secondaryPositive.withAlpha(90) : null),
          statusTextColor: !accessibilityEnabled
              ? context.colours.tertiaryWarning
              : (appEnabled ? context.colours.tertiaryPositive : context.colours.secondaryLight),
          iconColour: !accessibilityEnabled ? context.colours.tertiaryWarning : null,
          onTap: _openAppSyncSheet,
        ),
        UiSettingsRow(
          icon: FontAwesomeIcons.clock,
          title: context.t.scheduledSync,
          subtitle: _scheduleEnabled
              ? sprintf(context.t.scheduledEvery, [syncIntervalSummary(context, _scheduleUnit, _scheduleRate)])
              : context.t.statusOff,
          status: _scheduleEnabled ? syncIntervalShort(_scheduleUnit, _scheduleRate) : context.t.statusOff,
          statusColor: _scheduleEnabled ? context.colours.secondaryInfo.withAlpha(70) : null,
          statusTextColor: _scheduleEnabled ? context.colours.tertiaryInfo : context.colours.secondaryLight,
          onTap: _openScheduledSyncSheet,
        ),
        UiSettingsRow(
          icon: FontAwesomeIcons.bolt,
          title: context.t.quickSync,
          subtitle: context.t.quickSyncDescription,
          status: quickSelected == 0 ? null : sprintf(context.t.quickSyncOnCount, ['$quickSelected']),
          statusColor: quickSelected == 0 ? null : context.colours.secondaryPositive.withAlpha(90),
          statusTextColor: quickSelected == 0 ? context.colours.secondaryLight : context.colours.tertiaryPositive,
          onTap: _openQuickSyncSheet,
        ),
        UiSettingsRow(
          icon: FontAwesomeIcons.squareArrowUpRight,
          title: context.t.otherSyncSettings,
          subtitle: context.t.otherSyncSettingsSubtitle,
          onTap: () async => await launchUrl(Uri.parse(syncOptionsDocsLink)),
        ),
        UiSettingsRow(
          icon: FontAwesomeIcons.solidBell,
          title: context.t.notificationsTitle,
          subtitle: context.t.notificationsRowSubtitle,
          status: _notifications.enabledCount == 0
              ? context.t.statusOff
              : sprintf(context.t.notificationsOnCount, ['${_notifications.enabledCount}']),
          statusColor: _notifications.enabledCount == 0 ? null : context.colours.secondaryPositive.withAlpha(90),
          statusTextColor: _notifications.enabledCount == 0 ? context.colours.secondaryLight : context.colours.tertiaryPositive,
          onTap: _openNotificationsSheet,
        ),
      ],
    );
  }
}
