import 'dart:io';

import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/api/notification_settings.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/scheduled_sync_settings.dart' show registerScheduledSync;
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/prominent_disclosure.dart' as ProminentDisclosureDialog;
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

enum QuickSyncOption { tileSync, tileManual, shortcutSync, shortcutManual, widgetSync, widgetManual }

extension QuickSyncOptionDetails on QuickSyncOption {
  bool get androidOnly => this == QuickSyncOption.tileSync || this == QuickSyncOption.tileManual;

  StorageKey<int> get storageKey => switch (this) {
    QuickSyncOption.tileSync => StorageKey.repoman_tileSyncIndex,
    QuickSyncOption.tileManual => StorageKey.repoman_tileManualSyncIndex,
    QuickSyncOption.shortcutSync => StorageKey.repoman_shortcutSyncIndex,
    QuickSyncOption.shortcutManual => StorageKey.repoman_shortcutManualSyncIndex,
    QuickSyncOption.widgetSync => StorageKey.repoman_widgetSyncIndex,
    QuickSyncOption.widgetManual => StorageKey.repoman_widgetManualSyncIndex,
  };

  FaIconData get icon => switch (this) {
    QuickSyncOption.tileSync || QuickSyncOption.tileManual => FontAwesomeIcons.tableCells,
    QuickSyncOption.shortcutSync || QuickSyncOption.shortcutManual => FontAwesomeIcons.bolt,
    QuickSyncOption.widgetSync || QuickSyncOption.widgetManual => FontAwesomeIcons.tableColumns,
  };

  String title(BuildContext context) => switch (this) {
    QuickSyncOption.tileSync => context.t.useForTileSync,
    QuickSyncOption.tileManual => context.t.useForTileManualSync,
    QuickSyncOption.shortcutSync => context.t.useForShortcutSync,
    QuickSyncOption.shortcutManual => context.t.useForShortcutManualSync,
    QuickSyncOption.widgetSync => context.t.useForWidgetSync,
    QuickSyncOption.widgetManual => context.t.useForWidgetManualSync,
  };
}

List<QuickSyncOption> visibleQuickSyncOptions() => Platform.isIOS
    ? QuickSyncOption.values.where((option) => !option.androidOnly).toList()
    : QuickSyncOption.values;

Future<Set<QuickSyncOption>> loadQuickSyncSelection(int repoIndex) async {
  final selected = <QuickSyncOption>{};
  for (final option in QuickSyncOption.values) {
    if (await repoManager.getInt(option.storageKey) == repoIndex) selected.add(option);
  }
  return selected;
}

String appSyncSummary(BuildContext context, {required bool opened, required bool closed}) {
  if (opened && closed) return context.t.appSyncSummaryOpenClose;
  if (opened) return context.t.appSyncSummaryOpen;
  if (closed) return context.t.appSyncSummaryClose;
  return context.t.statusOff;
}

String syncIntervalSummary(BuildContext context, String unit, int rate) {
  final singular = switch (unit) {
    'min' => context.t.syncMinute,
    'hour' => context.t.syncHour,
    'day' => context.t.syncDay,
    _ => context.t.syncWeek,
  };
  final plural = switch (unit) {
    'min' => context.t.syncMinutes,
    'hour' => context.t.syncHours,
    'day' => context.t.syncDays,
    _ => context.t.syncWeeks,
  };
  return '$rate ${rate == 1 ? singular : plural}';
}

String syncIntervalShort(String unit, int rate) =>
    '$rate${switch (unit) {
      'min' => 'm',
      'hour' => 'h',
      'day' => 'd',
      _ => 'w',
    }}';

String _capitalize(String value) => value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

Widget _tinyLabel(BuildContext context, String text) => Text(
  text.toUpperCase(),
  style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
);

Widget _syncHelpButton(BuildContext context, String url) => IconButton(
  onPressed: () async => await launchUrl(Uri.parse(url)),
  tooltip: context.t.learnMore,
  style: ButtonStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.all(spaceXXXS)),
    minimumSize: WidgetStatePropertyAll(Size.zero),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  ),
  icon: FaIcon(FontAwesomeIcons.circleQuestion, size: textLG, color: context.colours.secondaryLight),
);

Widget _onOffPill(BuildContext context, bool on) => UiPill(
  on ? context.t.statusOn : context.t.statusOff,
  color: on ? context.colours.secondaryPositive.withAlpha(90) : null,
  textColor: on ? context.colours.tertiaryPositive : context.colours.secondaryLight,
);

Widget _syncChoiceChip(BuildContext context, String label, bool selected, VoidCallback onTap) => TextButton(
  onPressed: onTap,
  style: ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(selected ? context.colours.secondaryInfo.withAlpha(60) : context.colours.secondaryDark),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
    minimumSize: WidgetStatePropertyAll(Size.zero),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
  ),
  child: Text(
    label.toUpperCase(),
    style: TextStyle(color: selected ? context.colours.tertiaryInfo : context.colours.primaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
  ),
);

Widget _syncToggleCard(
  BuildContext context, {
  required FaIconData icon,
  required String title,
  String? subtitle,
  Color? accent,
  required bool value,
  required ValueChanged<bool> onChanged,
}) => GestureDetector(
  behavior: HitTestBehavior.opaque,
  onTap: () => onChanged(!value),
  child: Container(
    padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXXXS, bottom: spaceXXXS),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Row(
      children: [
        SizedBox(
          width: textXL,
          child: FaIcon(icon, size: textLG, color: value ? (accent ?? context.colours.tertiaryInfo) : context.colours.secondaryLight),
        ),
        SizedBox(width: spaceSM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
              if (subtitle != null) ...[
                SizedBox(height: spaceXXXXS),
                Text(
                  subtitle,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
              ],
            ],
          ),
        ),
        UiSettingsSwitch(value: value, onChanged: onChanged),
      ],
    ),
  ),
);

Widget _syncWideButton(BuildContext context, String label, {required VoidCallback onPressed}) => SizedBox(
  width: double.infinity,
  child: TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      alignment: Alignment.center,
      backgroundColor: WidgetStatePropertyAll(context.colours.primaryPositive),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(color: context.colours.primaryDark, fontSize: textSM, fontWeight: FontWeight.bold),
    ),
  ),
);

class _AppIcon extends StatelessWidget {
  const _AppIcon({required this.future, this.size = 32});

  final Future<Uint8List?> future;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: FutureBuilder<Uint8List?>(
      future: future,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return Container(
            decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
            child: Center(
              child: FaIcon(FontAwesomeIcons.mobileScreenButton, size: size * 0.5, color: context.colours.secondaryLight),
            ),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.all(cornerRadiusSM),
          child: Image.memory(bytes, width: size, height: size, fit: BoxFit.contain, gaplessPlayback: true),
        );
      },
    ),
  );
}

Future<void> showAppSyncSheet(
  BuildContext context, {
  required int repoIndex,
  required bool accessibilityEnabled,
  required bool opened,
  required bool closed,
  required Set<String> apps,
  required int debounceSeconds,
  required VoidCallback onChanged,
}) => showUiSheet<void>(
  context,
  builder: (_) => AppSyncSheet(
    repoIndex: repoIndex,
    accessibilityEnabled: accessibilityEnabled,
    opened: opened,
    closed: closed,
    apps: apps,
    debounceSeconds: debounceSeconds,
    onChanged: onChanged,
  ),
);

class AppSyncSheet extends StatefulWidget {
  const AppSyncSheet({
    super.key,
    required this.repoIndex,
    required this.accessibilityEnabled,
    required this.opened,
    required this.closed,
    required this.apps,
    required this.debounceSeconds,
    required this.onChanged,
  });

  final int repoIndex;
  final bool accessibilityEnabled;
  final bool opened;
  final bool closed;
  final Set<String> apps;
  final int debounceSeconds;
  final VoidCallback onChanged;

  @override
  State<AppSyncSheet> createState() => _AppSyncSheetState();
}

class _AppSyncSheetState extends State<AppSyncSheet> with WidgetsBindingObserver {
  late bool _accessibilityEnabled = Platform.isIOS || widget.accessibilityEnabled;
  late bool _opened = widget.opened;
  late bool _closed = widget.closed;
  late final Set<String> _apps = {...widget.apps};
  late int _debounce = widget.debounceSeconds;
  final Map<String, Future<String>> _labelFutures = {};
  final Map<String, Future<Uint8List?>> _iconFutures = {};
  static const _debounceOptions = [0, 15, 30, 60, 300];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshAccessibility();
  }

  Future<String> _labelFor(String packageName) => _labelFutures.putIfAbsent(packageName, () async {
    try {
      return await AccessibilityServiceHelper.getApplicationLabel(packageName);
    } catch (_) {
      return packageName;
    }
  });

  Future<Uint8List?> _iconFor(String packageName) => _iconFutures.putIfAbsent(packageName, () async {
    try {
      return await AccessibilityServiceHelper.getApplicationIcon(packageName);
    } catch (_) {
      return null;
    }
  });

  Future<void> _refreshAccessibility() async {
    if (Platform.isIOS) return;
    final enabled = await AccessibilityServiceHelper.isAccessibilityServiceEnabled();
    if (!mounted || enabled == _accessibilityEnabled) return;
    setState(() => _accessibilityEnabled = enabled);
    widget.onChanged();
  }

  Future<void> _enableAccessibility() async {
    await ProminentDisclosureDialog.showDialog(context, () async {
      await AccessibilityServiceHelper.openAccessibilitySettings();
    });
    if (!mounted) return;
    await _refreshAccessibility();
  }

  Future<void> _setOpened(bool value) async {
    setState(() => _opened = value);
    final manager = await SettingsManager.scoped(widget.repoIndex);
    await manager.setBool(StorageKey.setman_syncOnAppOpened, value);
    if (!mounted) return;
    widget.onChanged();
  }

  Future<void> _setClosed(bool value) async {
    setState(() => _closed = value);
    final manager = await SettingsManager.scoped(widget.repoIndex);
    await manager.setBool(StorageKey.setman_syncOnAppClosed, value);
    if (!mounted) return;
    widget.onChanged();
  }

  Future<void> _setDebounce(int seconds) async {
    setState(() => _debounce = seconds);
    final manager = await SettingsManager.scoped(widget.repoIndex);
    await manager.setInt(StorageKey.setman_appSyncDebounceSeconds, seconds);
    if (!mounted) return;
    widget.onChanged();
  }

  String _debounceLabel(BuildContext context, int seconds) => switch (seconds) {
    0 => context.t.statusOff,
    15 => '15s',
    30 => '30s',
    60 => '1m',
    300 => '5m',
    _ => '${seconds}s',
  };

  Widget _debounceSelector(BuildContext context) => Container(
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: textXL,
              child: FaIcon(
                FontAwesomeIcons.hourglassHalf,
                size: textLG,
                color: _debounce > 0 ? context.colours.tertiaryInfo : context.colours.secondaryLight,
              ),
            ),
            SizedBox(width: spaceSM),
            Expanded(
              child: Text(
                context.t.appSyncDebounceLabel.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        SizedBox(height: spaceXS),
        Container(
          padding: EdgeInsets.all(spaceXXXS),
          decoration: BoxDecoration(color: context.colours.primaryDark.withAlpha(150), borderRadius: BorderRadius.all(cornerRadiusSM)),
          child: Row(
            children: [
              for (var i = 0; i < _debounceOptions.length; i++) ...[
                if (i > 0) SizedBox(width: spaceXXXS),
                Expanded(
                  child: TextButton(
                    onPressed: () => _setDebounce(_debounceOptions[i]),
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        _debounceOptions[i] == _debounce ? context.colours.tertiaryInfo : Colors.transparent,
                      ),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceXS)),
                      minimumSize: WidgetStatePropertyAll(Size.zero),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                    ),
                    child: Text(
                      _debounceLabel(context, _debounceOptions[i]).toUpperCase(),
                      style: TextStyle(
                        color: _debounceOptions[i] == _debounce ? context.colours.primaryDark : context.colours.secondaryLight,
                        fontSize: textXS,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: spaceXS),
        Text(
          _debounce == 0
              ? context.t.appSyncDebounceDescriptionOff
              : sprintf(context.t.appSyncDebounceDescription, [_debounceLabel(context, _debounce)]),
          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, height: 1.35),
        ),
      ],
    ),
  );

  Future<void> _openAppPicker() async {
    final result = await showUiSheet<Set<String>>(
      context,
      builder: (_) => AppPickerSheet(selected: _apps),
    );
    if (result == null || !mounted) return;
    final manager = await SettingsManager.scoped(widget.repoIndex);
    await manager.setStringList(StorageKey.setman_packageNames, result.toList());
    if (!mounted) return;
    setState(() {
      _apps
        ..clear()
        ..addAll(result);
    });
    widget.onChanged();
  }

  Widget _appSelector(BuildContext context) {
    final selectedApps = _apps.toList();
    return TextButton(
      onPressed: _openAppPicker,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
        alignment: Alignment.centerLeft,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      child: Row(
        children: [
          if (selectedApps.isEmpty) ...[
            FaIcon(FontAwesomeIcons.circlePlus, color: context.colours.primaryLight, size: textLG),
            SizedBox(width: spaceSM),
            Expanded(
              child: Text(
                context.t.applicationNotSet.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
              ),
            ),
          ] else if (selectedApps.length == 1) ...[
            _AppIcon(future: _iconFor(selectedApps.first)),
            SizedBox(width: spaceSM),
            Expanded(
              child: FutureBuilder<String>(
                future: _labelFor(selectedApps.first),
                builder: (context, snapshot) => Text(
                  (snapshot.data ?? selectedApps.first).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
                ),
              ),
            ),
          ] else ...[
            Text(
              sprintf(context.t.multipleApplicationSelected, ['${selectedApps.length}']).toUpperCase(),
              style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
            ),
            SizedBox(width: spaceSM),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final packageName in selectedApps)
                      Padding(
                        padding: EdgeInsets.only(right: spaceSM),
                        child: _AppIcon(future: _iconFor(packageName)),
                      ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(width: spaceXS),
          FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: context.colours.tertiaryLight),
        ],
      ),
    );
  }

  Widget _accessibilityCard(BuildContext context) => Container(
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            FaIcon(FontAwesomeIcons.accessibleIcon, size: textLG, color: context.colours.tertiaryWarning),
            SizedBox(width: spaceSM),
            Expanded(
              child: Text(
                context.t.accessibilityService.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        SizedBox(height: spaceXS),
        Text(
          context.t.accessibilityServiceDescription,
          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
        ),
        SizedBox(height: spaceSM),
        _syncWideButton(context, context.t.enableAccessibilityService, onPressed: _enableAccessibility),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final enabled = _opened || _closed;
    final accessibilityEnabled = Platform.isIOS || _accessibilityEnabled;
    return UiSheetFrame(
      title: context.t.appSync,
      subtitle: Platform.isIOS ? context.t.appSyncIosDescription : context.t.appSyncDescription,
      titleHelp: _syncHelpButton(context, Platform.isIOS ? iosAppSyncDocsLink : autoSyncDocsLink),
      titleTrailing: accessibilityEnabled
          ? _onOffPill(context, enabled)
          : UiPill(
              context.t.permissionRequired,
              color: context.colours.secondaryWarning.withAlpha(80),
              textColor: context.colours.tertiaryWarning,
            ),
      child: !accessibilityEnabled
          ? _accessibilityCard(context)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _syncToggleCard(
                  context,
                  icon: FontAwesomeIcons.circleUp,
                  title: Platform.isIOS ? context.t.iosSyncOnAppOpened : context.t.syncOnAppOpened,
                  value: _opened,
                  onChanged: _setOpened,
                ),
                SizedBox(height: spaceXS),
                _syncToggleCard(
                  context,
                  icon: FontAwesomeIcons.circleDown,
                  title: Platform.isIOS ? context.t.iosSyncOnAppClosed : context.t.syncOnAppClosed,
                  value: _closed,
                  onChanged: _setClosed,
                ),
                if (Platform.isAndroid) ...[
                  SizedBox(height: spaceMD),
                  _tinyLabel(context, context.t.appsLabel),
                  SizedBox(height: spaceXS),
                  _appSelector(context),
                ] else ...[
                  SizedBox(height: spaceSM),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () async => await launchUrl(Uri.parse(iosAppSyncDocsLink)),
                      style: ButtonStyle(
                        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXS)),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: FaIcon(FontAwesomeIcons.squareArrowUpRight, color: context.colours.tertiaryInfo, size: textSM),
                      label: Text(
                        context.t.iosAppSyncDocsLinkText,
                        style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textSM),
                      ),
                    ),
                  ),
                ],
                SizedBox(height: spaceMD),
                _tinyLabel(context, context.t.appSyncDebounceSection),
                SizedBox(height: spaceXS),
                _debounceSelector(context),
              ],
            ),
    );
  }
}

class AppPickerSheet extends StatefulWidget {
  const AppPickerSheet({super.key, required this.selected});

  final Set<String> selected;

  @override
  State<AppPickerSheet> createState() => _AppPickerSheetState();
}

class _AppPickerSheetState extends State<AppPickerSheet> {
  late final Set<String> _selected = {...widget.selected};
  final Map<String, Future<String>> _labelFutures = {};
  final Map<String, Future<Uint8List?>> _iconFutures = {};
  List<String>? _deviceApplications;
  List<String> _visible = [];
  int _searchToken = 0;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    List<String> applications;
    try {
      applications = await AccessibilityServiceHelper.getDeviceApplications();
    } catch (_) {
      applications = [];
    }
    if (!mounted) return;
    final all = <String>{...widget.selected, ...applications}.toList();
    setState(() {
      _deviceApplications = all;
      _visible = all;
    });
  }

  Future<String> _labelFor(String packageName) => _labelFutures.putIfAbsent(packageName, () async {
    try {
      return await AccessibilityServiceHelper.getApplicationLabel(packageName);
    } catch (_) {
      return packageName;
    }
  });

  Future<Uint8List?> _iconFor(String packageName) => _iconFutures.putIfAbsent(packageName, () async {
    try {
      return await AccessibilityServiceHelper.getApplicationIcon(packageName);
    } catch (_) {
      return null;
    }
  });

  void _onSearch(String value) {
    final query = value.trim().toLowerCase();
    final token = ++_searchToken;
    if (query.isEmpty) {
      setState(() => _visible = [...?_deviceApplications]);
      return;
    }
    debounce(selectApplicationSearchReference, 100, () async {
      final matches = <String>[];
      for (final packageName in _deviceApplications ?? const <String>[]) {
        final label = await _labelFor(packageName);
        if (label.toLowerCase().contains(query) || packageName.toLowerCase().contains(query)) matches.add(packageName);
      }
      if (!mounted || token != _searchToken) return;
      setState(() => _visible = matches);
    });
  }

  Widget _appCard(BuildContext context, String packageName) {
    final selected = _selected.contains(packageName);
    return Material(
      color: selected ? context.colours.secondaryInfo.withAlpha(60) : context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() {
            if (selected) {
              _selected.remove(packageName);
            } else {
              _selected.add(packageName);
            }
          });
        },
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.all(spaceSM),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _AppIcon(future: _iconFor(packageName), size: 44),
                    SizedBox(height: spaceXS),
                    FutureBuilder<String>(
                      future: _labelFor(packageName),
                      builder: (context, snapshot) => Text(
                        (snapshot.data ?? packageName).toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? context.colours.tertiaryInfo : context.colours.primaryLight,
                          fontSize: textSM,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (selected)
              Positioned(
                top: spaceXS,
                right: spaceXS,
                child: FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.tertiaryInfo),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight = MediaQuery.sizeOf(context).height - insets;
    final results = _visible;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SafeArea(
        top: false,
        bottom: false,
        child: SizedBox(
          height: availableHeight * (landscape ? 0.86 : 0.78),
          child: Padding(
            padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
                  ),
                ),
                SizedBox(height: spaceMD),
                Text(
                  context.t.selectApplication,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: spaceMD),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: spaceSM),
                  decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
                  child: Row(
                    children: [
                      FaIcon(FontAwesomeIcons.magnifyingGlass, size: textSM, color: context.colours.tertiaryLight),
                      SizedBox(width: spaceSM),
                      Expanded(
                        child: TextField(
                          onChanged: _onSearch,
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            hintText: context.t.searchEllipsis,
                            hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
                            contentPadding: EdgeInsets.symmetric(vertical: spaceSM),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spaceSM),
                Expanded(
                  child: _deviceApplications == null
                      ? Center(child: CircularProgressIndicator(color: context.colours.primaryLight))
                      : results.isEmpty
                      ? Center(
                          child: Text(
                            context.t.noApplicationsFound,
                            style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.zero,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: landscape ? 4 : 2,
                            crossAxisSpacing: spaceSM,
                            mainAxisSpacing: spaceSM,
                            childAspectRatio: 1.45,
                          ),
                          itemCount: results.length,
                          itemBuilder: (context, index) => _appCard(context, results[index]),
                        ),
                ),
                SizedBox(height: spaceSM),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    uiSheetActionButton(context, context.t.cancel, onPressed: () => Navigator.of(context).pop()),
                    SizedBox(width: spaceXS),
                    uiSheetActionButton(context, context.t.save, primary: true, onPressed: () => Navigator.of(context).pop({..._selected})),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showScheduledSyncSheet(
  BuildContext context, {
  required int repoIndex,
  required bool enabled,
  required String unit,
  required int rate,
  required VoidCallback onChanged,
}) => showUiSheet<void>(
  context,
  builder: (_) => ScheduledSyncSheet(
    repoIndex: repoIndex,
    enabled: enabled,
    unit: unit,
    rate: rate,
    onChanged: onChanged,
  ),
);

class ScheduledSyncSheet extends StatefulWidget {
  const ScheduledSyncSheet({
    super.key,
    required this.repoIndex,
    required this.enabled,
    required this.unit,
    required this.rate,
    required this.onChanged,
  });

  final int repoIndex;
  final bool enabled;
  final String unit;
  final int rate;
  final VoidCallback onChanged;

  @override
  State<ScheduledSyncSheet> createState() => _ScheduledSyncSheetState();
}

class _ScheduledSyncSheetState extends State<ScheduledSyncSheet> {
  static const _presets = <(String, String, int)>[
    ('interval30min', 'min', 30),
    ('interval1hour', 'hour', 1),
    ('interval6hours', 'hour', 6),
    ('interval12hours', 'hour', 12),
    ('interval1day', 'day', 1),
    ('interval1week', 'week', 1),
  ];

  static const _units = <String>['min', 'hour', 'day', 'week'];

  late bool _enabled;
  late String _unit;
  late int _rate;
  late final TextEditingController _rateController;
  String? _draftUnit;
  int? _draftRate;
  bool _customError = false;

  @override
  void initState() {
    super.initState();
    _enabled = widget.enabled;
    _unit = _units.contains(widget.unit) ? widget.unit : 'min';
    _rate = widget.rate > 0 ? widget.rate : 15;
    _rateController = TextEditingController(text: '$_rate');
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  bool get _matchesPreset => _presets.any((preset) => preset.$2 == _unit && preset.$3 == _rate);

  bool get _isCustom => !_matchesPreset || _draftUnit != null;

  int get _draftRateValue => _draftRate ?? _rate;

  String get _draftUnitValue => _draftUnit ?? _unit;

  String _presetLabel(BuildContext context, String key) => switch (key) {
    'interval30min' => context.t.interval30min,
    'interval1hour' => context.t.interval1hour,
    'interval6hours' => context.t.interval6hours,
    'interval12hours' => context.t.interval12hours,
    'interval1day' => context.t.interval1day,
    _ => context.t.interval1week,
  };

  String _unitPluralLabel(BuildContext context, String unit) => switch (unit) {
    'min' => context.t.syncMinutes,
    'hour' => context.t.syncHours,
    'day' => context.t.syncDays,
    _ => context.t.syncWeeks,
  };

  Future<void> _persist() async {
    final schedule = _enabled ? '$_unit|$_rate' : 'never|0';
    final manager = await SettingsManager.scoped(widget.repoIndex);
    await manager.setString(StorageKey.setman_schedule, schedule);
    if (!mounted) return;
    widget.onChanged();
    debounce(scheduledSyncSetDebounceReference, 1000, () async {
      await registerScheduledSync(widget.repoIndex, schedule);
    });
  }

  void _selectPreset(String unit, int rate) {
    setState(() {
      _unit = unit;
      _rate = rate;
      _draftUnit = null;
      _draftRate = null;
      _customError = false;
      _rateController.text = '$rate';
    });
    _persist();
  }

  void _selectCustom() {
    setState(() {
      _draftUnit = _draftUnitValue;
      _draftRate = _draftRateValue;
      _customError = false;
      _rateController.text = '$_draftRateValue';
    });
  }

  void _confirmCustom() {
    final unit = _draftUnitValue;
    final rate = _draftRateValue;
    final min = unit == 'min' ? 15 : 1;
    if (rate < min || rate > 1000) {
      setState(() => _customError = true);
      return;
    }
    setState(() {
      _unit = unit;
      _rate = rate;
      _draftUnit = null;
      _draftRate = null;
      _customError = false;
    });
    _persist();
  }

  Widget _customInputs(BuildContext context) => SizedBox(
    height: 36,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 82,
          child: Container(
            decoration: BoxDecoration(
              color: context.colours.tertiaryDark,
              borderRadius: BorderRadius.all(cornerRadiusSM),
              border: Border.all(color: _customError ? context.colours.tertiaryNegative : Colors.transparent, width: 1.5),
            ),
            alignment: Alignment.center,
            child: TextField(
              controller: _rateController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _customError ? context.colours.tertiaryNegative : context.colours.primaryLight,
                fontSize: textMD,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(horizontal: spaceXS),
                hintText: '0',
                hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
              ),
              onChanged: (value) {
                setState(() {
                  _draftRate = int.tryParse(value);
                  _customError = false;
                });
              },
            ),
          ),
        ),
        SizedBox(width: spaceXS),
        Container(
          decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
          alignment: Alignment.center,
          child: PopupMenuButton<String>(
            tooltip: '',
            padding: EdgeInsets.zero,
            initialValue: _draftUnitValue,
            color: context.colours.primaryDark,
            position: PopupMenuPosition.under,
            onSelected: (value) {
              setState(() {
                _draftUnit = value;
                _draftRate = value == 'min' ? 15 : 1;
                _customError = false;
                _rateController.text = '$_draftRate';
              });
            },
            itemBuilder: (context) => [
              for (final unit in _units)
                PopupMenuItem<String>(
                  value: unit,
                  height: 36,
                  padding: EdgeInsets.symmetric(horizontal: spaceSM),
                  child: Text(
                    _capitalize(_unitPluralLabel(context, unit)),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXS),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _capitalize(_unitPluralLabel(context, _draftUnitValue)),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: spaceXXXXS),
                  FaIcon(FontAwesomeIcons.caretDown, size: textXXS, color: context.colours.secondaryLight),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final status = _enabled
        ? UiPill(
            syncIntervalShort(_unit, _rate),
            color: context.colours.secondaryInfo.withAlpha(70),
            textColor: context.colours.tertiaryInfo,
          )
        : _onOffPill(context, false);
    return UiSheetFrame(
      title: context.t.scheduledSync,
      subtitle: context.t.scheduledSyncDescription,
      titleHelp: _syncHelpButton(context, scheduledSyncDocsLink),
      titleTrailing: status,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _syncToggleCard(
            context,
            icon: FontAwesomeIcons.clock,
            title: context.t.scheduledSync,
            value: _enabled,
            onChanged: (value) {
              setState(() {
                _enabled = value;
                if (value) {
                  _unit = 'min';
                  _rate = 15;
                  _draftUnit = null;
                  _draftRate = null;
                  _customError = false;
                  _rateController.text = '15';
                }
              });
              _persist();
            },
          ),
          if (_enabled) ...[
            SizedBox(height: spaceMD),
            Text(
              sprintf(context.t.scheduledEvery, [syncIntervalSummary(context, _unit, _rate)]).toUpperCase(),
              style: TextStyle(fontSize: textMD, color: context.colours.tertiaryLight, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: spaceSM),
            Row(
              spacing: spaceXS,
              children: [
                for (final preset in _presets.sublist(0, 3))
                  Expanded(
                    child: _syncChoiceChip(
                      context,
                      _presetLabel(context, preset.$1),
                      !_isCustom && _unit == preset.$2 && _rate == preset.$3,
                      () => _selectPreset(preset.$2, preset.$3),
                    ),
                  ),
              ],
            ),
            SizedBox(height: spaceXS),
            Row(
              spacing: spaceXS,
              children: [
                for (final preset in _presets.sublist(3, 6))
                  Expanded(
                    child: _syncChoiceChip(
                      context,
                      _presetLabel(context, preset.$1),
                      !_isCustom && _unit == preset.$2 && _rate == preset.$3,
                      () => _selectPreset(preset.$2, preset.$3),
                    ),
                  ),
              ],
            ),
            SizedBox(height: spaceXS),
            SizedBox(
              height: 36,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isCustom) ...[_customInputs(context), SizedBox(width: spaceXS)],
                  Expanded(
                    child: _syncChoiceChip(
                      context,
                      _isCustom ? context.t.confirm : context.t.custom,
                      _isCustom,
                      _isCustom ? _confirmCustom : _selectCustom,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> showQuickSyncSheet(
  BuildContext context, {
  required int repoIndex,
  required Set<QuickSyncOption> selected,
  required VoidCallback onChanged,
}) => showUiSheet<void>(
  context,
  builder: (_) => QuickSyncSheet(
    repoIndex: repoIndex,
    selected: selected,
    onChanged: onChanged,
  ),
);

class QuickSyncSheet extends StatefulWidget {
  const QuickSyncSheet({
    super.key,
    required this.repoIndex,
    required this.selected,
    required this.onChanged,
  });

  final int repoIndex;
  final Set<QuickSyncOption> selected;
  final VoidCallback onChanged;

  @override
  State<QuickSyncSheet> createState() => _QuickSyncSheetState();
}

class _QuickSyncSheetState extends State<QuickSyncSheet> {
  late final Set<QuickSyncOption> _selected = {...widget.selected};

  Future<void> _select(QuickSyncOption option) async {
    if (_selected.contains(option)) return;
    await repoManager.setInt(option.storageKey, widget.repoIndex);
    if (!mounted) return;
    setState(() => _selected.add(option));
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final options = visibleQuickSyncOptions();
    final selectedCount = options.where(_selected.contains).length;
    return UiSheetFrame(
      title: context.t.quickSync,
      subtitle: context.t.quickSyncDescription,
      titleHelp: _syncHelpButton(context, quickSyncDocsLink),
      titleTrailing: UiPill(
        sprintf(context.t.quickSyncOnCount, ['$selectedCount']),
        color: selectedCount == 0 ? null : context.colours.secondaryPositive.withAlpha(90),
        textColor: selectedCount == 0 ? context.colours.secondaryLight : context.colours.tertiaryPositive,
      ),
      child: Column(
        children: [
          for (final option in options)
            Padding(
              padding: EdgeInsets.only(bottom: spaceXS),
              child: Material(
                color: context.colours.secondaryDark,
                borderRadius: BorderRadius.all(cornerRadiusMD),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _select(option),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
                    child: Row(
                      children: [
                        SizedBox(
                          width: textXL,
                          child: FaIcon(
                            option.icon,
                            size: textLG,
                            color: _selected.contains(option) ? context.colours.tertiaryInfo : context.colours.primaryLight,
                          ),
                        ),
                        SizedBox(width: spaceSM),
                        Expanded(
                          child: Text(
                            option.title(context).toUpperCase(),
                            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                        ),
                        FaIcon(
                          _selected.contains(option) ? FontAwesomeIcons.solidCircleCheck : FontAwesomeIcons.circle,
                          size: textLG,
                          color: _selected.contains(option) ? context.colours.primaryPositive : context.colours.secondaryLight,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showNotificationsSheet(
  BuildContext context, {
  required int repoIndex,
  required NotificationSettings settings,
  required VoidCallback onChanged,
}) => showUiSheet<void>(
  context,
  builder: (_) => NotificationsSheet(
    repoIndex: repoIndex,
    settings: settings,
    onChanged: onChanged,
  ),
);

class NotificationsSheet extends StatefulWidget {
  const NotificationsSheet({
    super.key,
    required this.repoIndex,
    required this.settings,
    required this.onChanged,
  });

  final int repoIndex;
  final NotificationSettings settings;
  final VoidCallback onChanged;

  @override
  State<NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<NotificationsSheet> {
  late NotificationSettings _settings = widget.settings;

  NotificationSettings _apply(StorageKey<bool> key, bool value) => NotificationSettings(
    syncActivity: key == StorageKey.setman_notifySyncActivity ? value : _settings.syncActivity,
    syncComplete: key == StorageKey.setman_notifySyncComplete ? value : _settings.syncComplete,
    syncBlocked: key == StorageKey.setman_notifySyncBlocked ? value : _settings.syncBlocked,
    mergeConflict: key == StorageKey.setman_notifyMergeConflict ? value : _settings.mergeConflict,
    bugReport: key == StorageKey.setman_notifyBugReport ? value : _settings.bugReport,
    networkRetry: key == StorageKey.setman_notifyNetworkRetry ? value : _settings.networkRetry,
    networkManual: key == StorageKey.setman_notifyNetworkManual ? value : _settings.networkManual,
    networkRetryComplete: key == StorageKey.setman_notifyNetworkRetryComplete ? value : _settings.networkRetryComplete,
  );

  Future<void> _persist(StorageKey<bool> key, bool value) async {
    setState(() => _settings = _apply(key, value));
    final manager = await SettingsManager.scoped(widget.repoIndex);
    await manager.setBool(key, value);
    if (!mounted) return;
    widget.onChanged();
  }

  Future<bool?> _showDisableConfirm(BuildContext context, {required String title, required String message}) => showDialog<bool>(
    context: context,
    builder: (context) => BaseAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(title, style: uiDialogTitleStyle(context)),
      ),
      content: SizedBox(
        width: uiDialogWidth(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(message, style: uiDialogBodyStyle(context)),
            SizedBox(height: spaceXS),
            Text(
              context.t.notificationsEssentialDisclaimer,
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
            ),
          ],
        ),
      ),
      actions: [
        uiDialogActionButton(context, context.t.cancel, onPressed: () => Navigator.of(context).pop(false)),
        uiDialogActionButton(
          context,
          context.t.notificationsTurnOff,
          colour: context.colours.tertiaryWarning,
          textColour: context.colours.primaryDark,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );

  Future<void> _toggleEssential({
    required StorageKey<bool> key,
    required bool value,
    required String title,
    required String message,
  }) async {
    if (!value) {
      final confirmed = await _showDisableConfirm(context, title: title, message: message);
      if (confirmed != true || !mounted) return;
    }
    await _persist(key, value);
  }

  Widget _section(BuildContext context, String label) => Padding(
    padding: EdgeInsets.only(left: spaceXXXS, top: spaceMD, bottom: spaceXS),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
    ),
  );

  Widget _essentialSection(BuildContext context) => Container(
    margin: EdgeInsets.only(top: spaceMD),
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(
      color: context.colours.secondaryWarning.withAlpha(30),
      borderRadius: BorderRadius.all(cornerRadiusMD),
      border: Border.all(color: context.colours.secondaryWarning.withAlpha(110)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            FaIcon(FontAwesomeIcons.triangleExclamation, size: textSM, color: context.colours.tertiaryWarning),
            SizedBox(width: spaceXS),
            Text(
              context.t.notificationsEssential.toUpperCase(),
              style: TextStyle(color: context.colours.tertiaryWarning, fontSize: textXS, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        SizedBox(height: spaceXXXXS),
        Text(
          context.t.notificationsEssentialSubtitle,
          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
        ),
        SizedBox(height: spaceSM),
        _syncToggleCard(
          context,
          icon: FontAwesomeIcons.triangleExclamation,
          title: context.t.notificationsSyncBlockedTitle,
          subtitle: context.t.notificationsSyncBlockedSubtitle,
          accent: context.colours.tertiaryWarning,
          value: _settings.syncBlocked,
          onChanged: (value) => _toggleEssential(
            key: StorageKey.setman_notifySyncBlocked,
            value: value,
            title: context.t.notificationsDisableSyncBlockedTitle,
            message: context.t.notificationsDisableSyncBlockedMessage,
          ),
        ),
        SizedBox(height: spaceXS),
        _syncToggleCard(
          context,
          icon: FontAwesomeIcons.codeMerge,
          title: context.t.notificationsMergeConflictTitle,
          subtitle: context.t.notificationsMergeConflictSubtitle,
          accent: context.colours.tertiaryWarning,
          value: _settings.mergeConflict,
          onChanged: (value) => _toggleEssential(
            key: StorageKey.setman_notifyMergeConflict,
            value: value,
            title: context.t.notificationsDisableMergeConflictTitle,
            message: context.t.notificationsDisableMergeConflictMessage,
          ),
        ),
        SizedBox(height: spaceXS),
        _syncToggleCard(
          context,
          icon: FontAwesomeIcons.bug,
          title: context.t.notificationsBugReportTitle,
          subtitle: context.t.notificationsBugReportSubtitle,
          accent: context.colours.tertiaryWarning,
          value: _settings.bugReport,
          onChanged: (value) => _toggleEssential(
            key: StorageKey.setman_notifyBugReport,
            value: value,
            title: context.t.notificationsDisableBugReportTitle,
            message: context.t.notificationsDisableBugReportMessage,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final count = _settings.enabledCount;
    return UiSheetFrame(
      title: context.t.notificationsTitle,
      subtitle: context.t.notificationsSubtitle,
      titleTrailing: count == 0
          ? UiPill(context.t.statusOff)
          : UiPill(
              sprintf(context.t.notificationsOnCount, ['$count']),
              color: context.colours.secondaryPositive.withAlpha(90),
              textColor: context.colours.tertiaryPositive,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(context, context.t.notificationsSyncStatus),
          _syncToggleCard(
            context,
            icon: FontAwesomeIcons.arrowsRotate,
            title: context.t.notificationsActivityTitle,
            subtitle: context.t.notificationsActivitySubtitle,
            value: _settings.syncActivity,
            onChanged: (value) => _persist(StorageKey.setman_notifySyncActivity, value),
          ),
          SizedBox(height: spaceXS),
          _syncToggleCard(
            context,
            icon: FontAwesomeIcons.solidCircleCheck,
            title: context.t.notificationsCompletionTitle,
            subtitle: context.t.notificationsCompletionSubtitle,
            value: _settings.syncComplete,
            onChanged: (value) => _persist(StorageKey.setman_notifySyncComplete, value),
          ),
          _section(context, context.t.notificationsNetworkRetries),
          _syncToggleCard(
            context,
            icon: FontAwesomeIcons.arrowsRotate,
            title: context.t.notificationsRetryWarningsTitle,
            subtitle: context.t.notificationsRetryWarningsSubtitle,
            value: _settings.networkRetry,
            onChanged: (value) => _persist(StorageKey.setman_notifyNetworkRetry, value),
          ),
          SizedBox(height: spaceXS),
          _syncToggleCard(
            context,
            icon: FontAwesomeIcons.circleExclamation,
            title: context.t.notificationsManualRetryTitle,
            subtitle: context.t.notificationsManualRetrySubtitle,
            value: _settings.networkManual,
            onChanged: (value) => _persist(StorageKey.setman_notifyNetworkManual, value),
          ),
          SizedBox(height: spaceXS),
          _syncToggleCard(
            context,
            icon: FontAwesomeIcons.solidCircleCheck,
            title: context.t.notificationsRetryCompletedTitle,
            subtitle: context.t.notificationsRetryCompletedSubtitle,
            value: _settings.networkRetryComplete,
            onChanged: (value) => _persist(StorageKey.setman_notifyNetworkRetryComplete, value),
          ),
          _essentialSection(context),
        ],
      ),
    );
  }
}
