import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/ui/component/button_setting.dart';
import 'package:GitSync/ui/component/custom_showcase.dart';
import 'package:GitSync/ui/component/scheduled_sync_settings.dart';
import 'package:GitSync/ui/component/sync_client_mode_toggle.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/auth_profiles_sheet.dart';
import 'package:GitSync/ui/dialog/language_sheet.dart';
import 'package:GitSync/ui/dialog/settings_sheets.dart';
import 'package:GitSync/ui/page/file_explorer.dart';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:GitSync/ui/page/unlock_premium.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../api/helper.dart';
import '../../../constant/dimens.dart';
import '../../../constant/strings.dart';
import '../../../global.dart';

import '../dialog/error_sheet.dart' as ErrorSheetDialog;
import '../dialog/confirm_clear_data.dart' as ConfirmClearDataDialog;
import '../dialog/enter_backup_restore_password.dart' as EnterBackupRestorePasswordDialog;

const _fakeErrors = <({String error, LogType type, bool cloneFailed})>[
  (error: '$maestroE2eErrorMarker $errorReadingZlibStream (at line 1291)', type: LogType.Sync, cloneFailed: false),
  (error: '$maestroE2eErrorMarker the SSL certificate is invalid; class=Ssl (16)', type: LogType.FetchRemote, cloneFailed: false),
  (
    error: '$maestroE2eErrorMarker remote authentication required but no callback set; class=Http (34)',
    type: LogType.FetchRemote,
    cloneFailed: false,
  ),
  (error: '$maestroE2eErrorMarker $invalidIndexHeaderError (at line 1291)', type: LogType.PullFromRepo, cloneFailed: false),
  (error: '$maestroE2eErrorMarker $emptyNameOrEmail (at line 1291)', type: LogType.Commit, cloneFailed: false),
  (
    error: "$maestroE2eErrorMarker could not open 'notes/what?.md' for writing: Operation not permitted (at line 1291)",
    type: LogType.PushToRepo,
    cloneFailed: false,
  ),
  (error: '$maestroE2eErrorMarker $repositoryNotFound (at line 1291)', type: LogType.Clone, cloneFailed: true),
];

class GlobalSettingsMain extends ConsumerStatefulWidget {
  const GlobalSettingsMain({super.key, this.onboarding = false});

  final bool onboarding;

  @override
  ConsumerState<GlobalSettingsMain> createState() => _GlobalSettingsMain();
}

class _GlobalSettingsMain extends ConsumerState<GlobalSettingsMain> with WidgetsBindingObserver, TickerProviderStateMixin {
  final _controller = ScrollController();
  final _landscapeScrollControllerLeft = ScrollController();
  final _landscapeScrollControllerRight = ScrollController();
  bool atTop = true;
  bool _blockTouches = false;
  late final _uiSetupGuideKey = GlobalKey();
  String _defaultSyncMessageValue = defaultSyncMessage;
  String _defaultAuthorNameValue = "";
  String _defaultAuthorEmailValue = "";
  String _defaultPostFooterValue = defaultPostFooter;
  String? _appLocale;
  bool _sharingLogs = false;
  int _fakeErrorIndex = 0;

  String get _defaultAuthorSummary =>
      [_defaultAuthorNameValue.trim(), _defaultAuthorEmailValue.trim()].where((value) => value.isNotEmpty).join(" · ");

  Future<void> _loadRepositoryDefaults() async {
    final syncMessageValue = await repoManager.getString(StorageKey.repoman_defaultSyncMessage);
    final authorNameValue = await repoManager.getString(StorageKey.repoman_defaultAuthorName);
    final authorEmailValue = await repoManager.getString(StorageKey.repoman_defaultAuthorEmail);
    final postFooterValue = await repoManager.getString(StorageKey.repoman_defaultPostFooter);
    if (!mounted) return;
    setState(() {
      _defaultSyncMessageValue = syncMessageValue;
      _defaultAuthorNameValue = authorNameValue;
      _defaultAuthorEmailValue = authorEmailValue;
      _defaultPostFooterValue = postFooterValue;
    });
  }

  Future<void> _openDefaultAuthorSheet() async {
    final name = await repoManager.getString(StorageKey.repoman_defaultAuthorName);
    final email = await repoManager.getString(StorageKey.repoman_defaultAuthorEmail);
    if (!mounted) return;
    final result = await showAuthorSettingsSheet(
      context,
      title: context.t.defaultAuthorTitle,
      subtitle: context.t.authorSheetSubtitle,
      initialName: name,
      initialEmail: email,
      nameLabel: context.t.defaultAuthorNameLabel,
      emailLabel: context.t.defaultAuthorEmailLabel,
    );
    if (result == null || !mounted) return;
    await repoManager.setString(StorageKey.repoman_defaultAuthorName, result.$1);
    await repoManager.setString(StorageKey.repoman_defaultAuthorEmail, result.$2);
    if (mounted)
      setState(() {
        _defaultAuthorNameValue = result.$1;
        _defaultAuthorEmailValue = result.$2;
      });
  }

  Future<void> _openDefaultPostFooterSheet() async {
    final current = await repoManager.getString(StorageKey.repoman_defaultPostFooter);
    if (!mounted) return;
    final result = await showPostFooterSettingsSheet(context, initial: current);
    if (result == null || !mounted) return;
    await repoManager.setString(StorageKey.repoman_defaultPostFooter, result);
    if (mounted) setState(() => _defaultPostFooterValue = result);
  }

  Future<void> _loadAppLocale() async {
    final locale = await repoManager.getStringNullable(StorageKey.repoman_appLocale);
    if (!mounted) return;
    setState(() => _appLocale = locale);
  }

  Future<void> _openLanguageSheet() async {
    final selected = await showLanguageSheet(context, selected: _appLocale ?? Localizations.localeOf(context).toString());
    if (selected == null || !mounted) return;
    await repoManager.setStringNullable(StorageKey.repoman_appLocale, selected);
    if (!mounted) return;
    setState(() => _appLocale = selected);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Future<void> _setDisableMmap(bool disable) async {
    await GitManager.setDisableMmap(disable);
    if (mounted) setState(() {});
  }

  Future<void> _setThemeMode(bool? mode) async {
    await repoManager.setBoolNullable(StorageKey.repoman_themeMode, mode);
    reloadTheme(context);
    if (mounted) setState(() {});
  }

  Future<void> _openDefaultSyncMessageSheet() async {
    final message = await repoManager.getString(StorageKey.repoman_defaultSyncMessage);
    final timeFormat = await repoManager.getString(StorageKey.repoman_defaultSyncMessageTimeFormat);
    if (!mounted) return;
    final result = await showSyncMessageSettingsSheet(
      context,
      title: context.t.defaultSyncMessageTitle,
      subtitle: context.t.syncMessageSheetSubtitle,
      initialMessage: message,
      initialTimeFormat: timeFormat,
      messageLabel: context.t.defaultSyncMessageLabel,
      timeFormatLabel: context.t.defaultSyncMessageTimeFormatLabel,
    );
    if (result == null || !mounted) return;
    await repoManager.setString(StorageKey.repoman_defaultSyncMessage, result.$1);
    await repoManager.setString(StorageKey.repoman_defaultSyncMessageTimeFormat, result.$2);
    if (mounted)
      setState(() {
        _defaultSyncMessageValue = result.$1;
      });
  }

  @override
  void initState() {
    super.initState();
    _loadRepositoryDefaults();
    _loadAppLocale();
    _controller.addListener(() {
      atTop = _controller.offset <= 0;
      if (mounted) setState(() {});
    });

    _landscapeScrollControllerLeft.addListener(() {
      if (_landscapeScrollControllerLeft.offset != _landscapeScrollControllerRight.offset &&
          _landscapeScrollControllerLeft.offset <= _landscapeScrollControllerRight.position.maxScrollExtent) {
        _landscapeScrollControllerRight.jumpTo(_landscapeScrollControllerLeft.offset);
      }
    });
    _landscapeScrollControllerRight.addListener(() {
      if (_landscapeScrollControllerLeft.offset != _landscapeScrollControllerRight.offset &&
          _landscapeScrollControllerRight.offset <= _landscapeScrollControllerLeft.position.maxScrollExtent) {
        _landscapeScrollControllerLeft.jumpTo(_landscapeScrollControllerRight.offset);
      }
    });

    if (widget.onboarding) {
      _blockTouches = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _controller.animateTo(_controller.position.maxScrollExtent / 2, duration: animSlow, curve: Curves.easeInOut);
        if (!mounted) return;
        await Future.delayed(Duration(milliseconds: 200));
        if (!mounted) return;
        setState(() => _blockTouches = false);
        ShowCaseWidget.of(context).startShowCase([_uiSetupGuideKey]);
        while (mounted && !ShowCaseWidget.of(context).isShowCaseCompleted) {
          await Future.delayed(Duration(milliseconds: 100));
        }
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      });
    }
  }

  Widget _themeSegment(
    BuildContext context, {
    required bool selected,
    required VoidCallback onPressed,
    required FaIconData icon,
    required String label,
    required BorderRadius borderRadius,
    IconAlignment iconAlignment = IconAlignment.start,
  }) => AnimatedContainer(
    duration: animFast,
    decoration: BoxDecoration(
      color: selected ? context.colours.tertiaryInfo : context.colours.tertiaryDark,
      borderRadius: borderRadius,
      border: Border.all(color: selected ? Colors.transparent : context.colours.tertiaryInfo, width: 3),
    ),
    clipBehavior: Clip.antiAlias,
    child: TextButton.icon(
      onPressed: onPressed,
      iconAlignment: iconAlignment,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, 44)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceMD)),
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: borderRadius)),
      ),
      icon: FaIcon(icon, color: selected ? context.colours.primaryDark : context.colours.primaryLight, size: textMD),
      label: SizedBox(
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? context.colours.primaryDark : context.colours.primaryLight,
              fontSize: textSM,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _themeToggle(BuildContext context) => FutureBuilder<bool?>(
    future: repoManager.getBoolNullable(StorageKey.repoman_themeMode),
    builder: (context, snapshot) {
      final mode = snapshot.data;
      final dark = mode == true;
      final light = mode == false;
      final system = mode == null;
      final color = system ? context.colours.primaryDark : context.colours.primaryLight;
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _themeSegment(
                context,
                selected: light,
                onPressed: () => _setThemeMode(false),
                icon: light ? FontAwesomeIcons.solidSun : FontAwesomeIcons.sun,
                label: context.t.lightMode.toUpperCase(),
                borderRadius: BorderRadius.only(topLeft: cornerRadiusMD, bottomLeft: cornerRadiusMD),
              ),
            ),
            Expanded(
              child: AnimatedContainer(
                duration: animFast,
                decoration: BoxDecoration(borderRadius: BorderRadius.zero, color: context.colours.tertiaryInfo),
                padding: EdgeInsets.symmetric(vertical: spaceXXXS),
                child: TextButton(
                  onPressed: () => _setThemeMode(null),
                  style: ButtonStyle(
                    minimumSize: WidgetStatePropertyAll(Size(0, 44)),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceXS, horizontal: spaceMD)),
                    backgroundColor: WidgetStatePropertyAll(system ? context.colours.tertiaryInfo : context.colours.tertiaryDark),
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.zero, side: BorderSide.none)),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            context.t.system.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: color, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: spaceXXXS),
                          Transform.flip(
                            flipX: true,
                            child: FaIcon(FontAwesomeIcons.circleHalfStroke, color: color, size: textMD),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _themeSegment(
                context,
                selected: dark,
                onPressed: () => _setThemeMode(true),
                icon: dark ? FontAwesomeIcons.solidMoon : FontAwesomeIcons.moon,
                label: context.t.darkMode.toUpperCase(),
                borderRadius: BorderRadius.only(topRight: cornerRadiusMD, bottomRight: cornerRadiusMD),
                iconAlignment: IconAlignment.end,
              ),
            ),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => AbsorbPointer(absorbing: _blockTouches, child: _buildContent(context));

  Widget _buildContent(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: context.colours.primaryDark,
          systemNavigationBarColor: context.colours.primaryDark,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        leading: getBackButton(context, () => Navigator.of(context).canPop() ? Navigator.pop(context) : null),
        centerTitle: true,
        title: Text(
          context.t.globalSettings.toUpperCase(),
          style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold),
        ),
      ),
      body: BetterOrientationBuilder(
        builder: (context, orientation) => ShaderMask(
          shaderCallback: (Rect rect) {
            return LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [atTop ? Colors.transparent : Colors.black, Colors.transparent, Colors.transparent, Colors.transparent],
              stops: [0.0, 0.1, 0.9, 1.0],
            ).createShader(rect);
          },
          blendMode: BlendMode.dstOut,
          child: SingleChildScrollView(
            scrollDirection: orientation == Orientation.portrait ? Axis.vertical : Axis.horizontal,
            controller: _controller,
            child: Container(
              width: orientation == Orientation.portrait
                  ? null
                  : MediaQuery.of(context).size.width -
                        (MediaQuery.of(context).systemGestureInsets.right == 48 || MediaQuery.of(context).systemGestureInsets.left == 48
                            ? MediaQuery.of(context).systemGestureInsets.right + MediaQuery.of(context).systemGestureInsets.left
                            : 0),
              padding: EdgeInsets.only(left: spaceMD + spaceSM, right: spaceMD + spaceSM),
              child: Flex(
                direction: orientation == Orientation.portrait ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  (orientation == Orientation.portrait
                      ? (List<Widget> children) =>
                            Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.start, children: children)
                      : (List<Widget> children) => Expanded(
                          child: ShaderMask(
                            shaderCallback: (Rect rect) {
                              return LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.transparent, Colors.transparent, Colors.black],
                                stops: [0, 0.05, 0.95, 1.0],
                              ).createShader(rect);
                            },
                            blendMode: BlendMode.dstOut,
                            child: SingleChildScrollView(
                              controller: _landscapeScrollControllerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: children,
                              ),
                            ),
                          ),
                        ))([
                    _themeToggle(context),
                    SizedBox(height: spaceMD),
                    UiSectionLabel(context.t.general),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.earthOceania,
                      title: context.t.language,
                      subtitle: context.t.languageDescription,
                      status: LanguageSheet.labelFor(_appLocale ?? Localizations.localeOf(context).toString()),
                      onTap: _openLanguageSheet,
                    ),
                    SizedBox(height: spaceXS),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.key,
                      title: context.t.signIns,
                      subtitle: context.t.signInsSubtitle,
                      status: '${ref.watch(authProfilesProvider).valueOrNull?.length ?? 0}',
                      onTap: () => showUiSheet<void>(context, builder: (_) => const AuthProfilesSheet(management: true)),
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.folderTree,
                      title: context.t.browseEditDir,
                      subtitle: context.t.browseEditDirDescription,
                      onTap: () async {
                        String? selectedDirectory;
                        if (await requestStoragePerm()) {
                          selectedDirectory = await pickDirectory();
                        }
                        if (selectedDirectory == null) return;

                        await useDirectory(selectedDirectory, (_) async {}, (path) async {
                          await Navigator.of(context).push(createFileExplorerRoute(ref.read(recentCommitsProvider).valueOrNull ?? [], path));
                        });
                      },
                    ),
                    FutureBuilder(
                      future: repoManager.getBool(StorageKey.repoman_editorLineWrap),
                      builder: (context, editorLineWrapSnapshot) {
                        final enabled = editorLineWrapSnapshot.data ?? false;
                        Future<void> toggle(bool value) async {
                          await repoManager.setBool(StorageKey.repoman_editorLineWrap, value);
                          if (mounted) setState(() {});
                        }

                        return UiSettingsRow(
                          icon: FontAwesomeIcons.textWidth,
                          title: context.t.enableLineWrap,
                          subtitle: context.t.enableLineWrapDescription,
                          iconColour: enabled ? context.colours.tertiaryPositive : null,
                          onTap: () => toggle(!enabled),
                          trailing: UiSettingsSwitch(value: enabled, onChanged: toggle),
                        );
                      },
                    ),
                    Builder(
                      builder: (context) {
                        final aiEnabled = ref.watch(aiFeaturesEnabledProvider).valueOrNull ?? true;
                        return UiSettingsRow(
                          icon: FontAwesomeIcons.wandMagicSparkles,
                          title: context.t.enableAiFeatures,
                          subtitle: context.t.enableAiFeaturesDescription,
                          iconColour: aiEnabled ? context.colours.tertiaryPositive : null,
                          onTap: () => ref.read(aiFeaturesEnabledProvider.notifier).set(!aiEnabled),
                          trailing: UiSettingsSwitch(value: aiEnabled, onChanged: (value) => ref.read(aiFeaturesEnabledProvider.notifier).set(value)),
                        );
                      },
                    ),
                    if (Platform.isAndroid)
                      FutureBuilder(
                        future: AccessibilityServiceHelper.isExcludedFromRecents(),
                        builder: (context, excludedFromRecentsSnapshot) {
                          final excluded = excludedFromRecentsSnapshot.data ?? false;
                          Future<void> toggle(bool value) async {
                            await AccessibilityServiceHelper.excludeFromRecents(value);
                            if (mounted) setState(() {});
                          }

                          return UiSettingsRow(
                            icon: FontAwesomeIcons.eyeSlash,
                            title: context.t.excludeFromRecents,
                            subtitle: context.t.excludeFromRecentsDescription,
                            iconColour: excluded ? context.colours.tertiaryPositive : null,
                            onTap: () => toggle(!excluded),
                            trailing: UiSettingsSwitch(value: excluded, onChanged: toggle),
                          );
                        },
                      ),
                    SizedBox(height: spaceSM),
                    UiSectionLabel(context.t.backupRestoreTitle),
                    ButtonSetting(
                      text: context.t.encryptedBackup,
                      icon: FontAwesomeIcons.solidFloppyDisk,
                      onPressed: () async {
                        await EnterBackupRestorePasswordDialog.showDialog(context, true, (text) async {
                          final t = context.t;
                          final repoManagerSettings = await repoManager.getAll();
                          final repoCount = (await repoManager.getStringList(StorageKey.repoman_repoNames)).length;
                          final settingsManagerSettings = <Map<String, String>>[];

                          for (var i = 0; i < repoCount; i++) {
                            final settingsManager = SettingsManager();
                            settingsManager.reinit(repoIndex: i);
                            settingsManagerSettings.add(await settingsManager.getAll());
                          }

                          final Map<String, dynamic> settingsMap = {"repoManager": repoManagerSettings, "settingsManager": settingsManagerSettings};

                          await FilePicker.platform.saveFile(
                            dialogTitle: t.selectBackupLocation,
                            fileName: sprintf(t.backupFileTemplate, [DateTime.now().toLocal().toString().replaceAll(":", "-")]),
                            bytes: utf8.encode(await encryptMap(settingsMap, text)),
                          );
                        });
                      },
                    ),
                    SizedBox(height: spaceMD),
                    ButtonSetting(
                      text: context.t.encryptedRestore,
                      icon: FontAwesomeIcons.arrowRotateLeft,
                      onPressed: () async {
                        if (!await requestStoragePerm(false) && !await requestStoragePerm()) return;
                        FilePickerResult? result = await FilePicker.platform.pickFiles();
                        if (result == null) return;

                        File file = File(result.files.single.path!);

                        await EnterBackupRestorePasswordDialog.showDialog(context, false, (text) async {
                          final t = context.t;
                          Map<String, dynamic> settingsMap = {};
                          try {
                            settingsMap = await decryptMap(file.readAsStringSync(), text);
                          } catch (e) {
                            await Fluttertoast.showToast(msg: t.invalidPassword, toastLength: Toast.LENGTH_LONG, gravity: null);
                            return;
                          }

                          List<dynamic> settingsManagerSettings = settingsMap["settingsManager"];

                          Future<void> importSettings() async {
                            await repoManager.setAll(settingsMap["repoManager"]);

                            for (var i = 0; i < settingsManagerSettings.length; i++) {
                              final settingsManager = SettingsManager();
                              settingsManager.reinit(repoIndex: i);
                              await settingsManager.setAll(settingsManagerSettings[i]);
                            }

                            for (var i = 0; i < settingsManagerSettings.length; i++) {
                              final settingsManager = SettingsManager();
                              settingsManager.reinit(repoIndex: i);
                              await GitManager.clearLocks();

                              if (!await Permission.notification.isGranted && await settingsManager.getBool(StorageKey.setman_syncMessageEnabled)) {
                                await settingsManager.setBool(StorageKey.setman_syncMessageEnabled, false);
                                if (await Permission.notification.request().isGranted) {
                                  await settingsManager.setBool(StorageKey.setman_syncMessageEnabled, true);
                                }
                              }

                              if (Platform.isAndroid) {
                                await registerScheduledSync(i, await settingsManager.getString(StorageKey.setman_schedule));
                              }
                            }

                            await uiSettingsManager.reinit();

                            Navigator.of(context).canPop() ? Navigator.pop(context) : null;
                          }

                          if (settingsManagerSettings.length > 1) {
                            if (ref.read(premiumStatusProvider) != true) {
                              final result = await Navigator.of(context).push(createUnlockPremiumRoute(context, {}));
                              if (result == true) {
                                await importSettings();
                              }
                              return;
                            }
                          }

                          await importSettings();
                        });
                      },
                    ),

                    SizedBox(height: spaceSM),
                    UiSectionLabel(context.t.community),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.bug,
                      title: context.t.reportABug,
                      subtitle: context.t.reportABugDescription,
                      iconColour: context.colours.tertiaryNegative,
                      onTap: () async {
                        await Logger.reportIssue(context, From.GLOBAL_SETTINGS);
                      },
                    ),
                    if (kDebugMode)
                      UiSettingsRow(
                        icon: FontAwesomeIcons.explosion,
                        title: 'Fake Error',
                        subtitle: 'Trigger a sample error for testing',
                        iconColour: context.colours.tertiaryWarning,
                        onTap: () async {
                          final fakeError = _fakeErrors[_fakeErrorIndex++ % _fakeErrors.length];
                          if (fakeError.cloneFailed) {
                            await ErrorSheetDialog.showErrorSheet(context, fakeError.error, null, type: fakeError.type, time: DateTime.now());
                            return;
                          }
                          Logger.logError(fakeError.type, fakeError.error, StackTrace.current);
                          await Logger.dismissError(context);
                        },
                      ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.envelopeOpenText,
                      title: context.t.shareLogs,
                      subtitle: context.t.shareLogsDescription,
                      onTap: _sharingLogs
                          ? null
                          : () async {
                              final t = context.t;
                              final dir = await getTemporaryDirectory();
                              final logsDir = Directory('${dir.path}/logs');
                              final files = !logsDir.existsSync()
                                  ? []
                                  : logsDir.listSync().whereType<File>().where((f) => f.path.endsWith('.log')).toList();

                              if (files.isEmpty || !logsDir.existsSync()) {
                                Fluttertoast.showToast(msg: t.noLogFilesFound, toastLength: Toast.LENGTH_SHORT, gravity: null);
                                return;
                              }

                              setState(() => _sharingLogs = true);
                              try {
                                final zipFile = File('${dir.path}/logs.zip');

                                var encoder = ZipFileEncoder();
                                encoder.create('${dir.path}/logs.zip');

                                for (var file in files) {
                                  await encoder.addFile(file);
                                }
                                await encoder.close();

                                final Email email = Email(
                                  body:
                                      """

                    ${await Logger.generateDeviceInfo()}

                    """,
                                  subject: sprintf(t.logsEmailSubjectTemplate, [Platform.isIOS ? t.ios : t.android]),
                                  recipients: [t.logsEmailRecipient],
                                  attachmentPaths: [zipFile.path],
                                  isHTML: false,
                                );

                                try {
                                  await FlutterEmailSender.send(email);
                                } catch (e, stackStrace) {
                                  if (e.toString().contains("No email clients found!")) {
                                    Fluttertoast.showToast(
                                      msg: "No compatible email app found!\n(Gmail incompatible)",
                                      toastLength: Toast.LENGTH_LONG,
                                      gravity: null,
                                    );
                                    return;
                                  }
                                  Logger.logError(LogType.Global, e, stackStrace);
                                }
                              } finally {
                                if (mounted) setState(() => _sharingLogs = false);
                              }
                            },
                      trailing: _sharingLogs
                          ? SizedBox(
                              width: textMD,
                              height: textMD,
                              child: CircularProgressIndicator(strokeWidth: 2, color: context.colours.primaryLight),
                            )
                          : null,
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.solidHandPointUp,
                      title: context.t.requestAFeature,
                      subtitle: context.t.requestAFeatureDescription,
                      onTap: () async {
                        if (await canLaunchUrl(Uri.parse(githubFeatureTemplate))) {
                          await launchUrl(Uri.parse(githubFeatureTemplate));
                        }
                      },
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.language,
                      title: context.t.improveTranslations,
                      subtitle: context.t.improveTranslationsDescription,
                      onTap: () async {
                        if (await canLaunchUrl(Uri.parse(githubImproveTranslationsDocs))) {
                          await launchUrl(Uri.parse(githubImproveTranslationsDocs));
                        }
                      },
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.discord,
                      title: context.t.joinTheDiscussion,
                      subtitle: context.t.joinTheDiscussionDescription,
                      onTap: () async {
                        if (await canLaunchUrl(Uri.parse(discordLink))) {
                          await launchUrl(Uri.parse(discordLink));
                        }
                      },
                    ),
                    SizedBox(height: spaceSM),
                    UiSectionLabel(context.t.guides),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.solidFileLines,
                      title: context.t.viewDocumentation,
                      subtitle: context.t.viewDocumentationDescription,
                      onTap: () async {
                        launchUrl(Uri.parse(documentationLink));
                      },
                    ),
                    CustomShowcase(
                      globalKey: _uiSetupGuideKey,
                      cornerRadius: cornerRadiusMD,
                      first: true,
                      last: true,
                      richContent: ShowcaseTooltipContent(
                        title: context.t.showcaseSetupGuideTitle,
                        subtitle: context.t.showcaseSetupGuideSubtitle,
                        featureRows: [
                          ShowcaseFeatureRow(icon: FontAwesomeIcons.chalkboardUser, text: context.t.showcaseSetupGuideFeatureSetup),
                          ShowcaseFeatureRow(icon: FontAwesomeIcons.route, text: context.t.showcaseSetupGuideFeatureTour),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          UiSettingsRow(
                            icon: FontAwesomeIcons.chalkboardUser,
                            title: context.t.guidedSetup,
                            subtitle: context.t.guidedSetupDescription,
                            onTap: () async {
                              await repoManager.setInt(StorageKey.repoman_onboardingStep, 0);
                              Navigator.of(context).canPop() ? Navigator.pop(context, "guided_setup") : null;
                            },
                          ),
                          UiSettingsRow(
                            icon: FontAwesomeIcons.route,
                            title: context.t.uiGuide,
                            subtitle: context.t.uiGuideDescription,
                            onTap: () async {
                              await repoManager.setInt(StorageKey.repoman_onboardingStep, 4);
                              Navigator.of(context).canPop() ? Navigator.pop(context, "ui_guide") : null;
                            },
                          ),
                        ],
                      ),
                    ),
                    if (orientation == Orientation.landscape) SizedBox(height: spaceLG),
                  ]),

                  SizedBox(height: spaceLG + spaceMD, width: spaceLG),

                  (orientation == Orientation.portrait
                      ? (List<Widget> children) =>
                            Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.start, children: children)
                      : (List<Widget> children) => Expanded(
                          child: ShaderMask(
                            shaderCallback: (Rect rect) {
                              return LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.transparent, Colors.transparent, Colors.black],
                                stops: [0, 0.05, 0.95, 1.0],
                              ).createShader(rect);
                            },
                            blendMode: BlendMode.dstOut,
                            child: SingleChildScrollView(
                              controller: _landscapeScrollControllerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: children,
                              ),
                            ),
                          ),
                        ))([
                    UiSectionLabel(context.t.repositoryDefaults),
                    SyncClientModeToggle(global: true),
                    SizedBox(height: spaceSM),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.solidMessage,
                      title: context.t.defaultSyncMessageTitle,
                      subtitle: _defaultSyncMessageValue.trim().isEmpty ? context.t.syncMessageSheetSubtitle : _defaultSyncMessageValue,
                      onTap: _openDefaultSyncMessageSheet,
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.solidUser,
                      title: context.t.defaultAuthorTitle,
                      subtitle: _defaultAuthorSummary.isEmpty ? context.t.authorSheetSubtitle : _defaultAuthorSummary,
                      onTap: _openDefaultAuthorSheet,
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.solidComment,
                      title: context.t.postFooterTitle,
                      subtitle: context.t.postFooterSheetSubtitle,
                      status: _defaultPostFooterValue.trim().isEmpty
                          ? context.t.statusOff
                          : (_defaultPostFooterValue == defaultPostFooter ? null : context.t.custom),
                      onTap: _openDefaultPostFooterSheet,
                    ),
                    SizedBox(height: spaceLG),
                    UiSectionLabel(context.t.miscellaneous),
                    FutureBuilder(
                      future: repoManager.getBool(StorageKey.repoman_disableMmap),
                      builder: (context, disableMmapSnapshot) {
                        final disabled = disableMmapSnapshot.data ?? false;
                        return UiSettingsRow(
                          icon: FontAwesomeIcons.solidHardDrive,
                          title: context.t.disableMmap,
                          subtitle: context.t.disableMmapDescription,
                          iconColour: disabled ? context.colours.tertiaryWarning : null,
                          onTap: () => _setDisableMmap(!disabled),
                          trailing: UiSettingsSwitch(value: disabled, onChanged: _setDisableMmap),
                        );
                      },
                    ),
                    Builder(
                      builder: (context) {
                        final hasPremium = ref.watch(premiumStatusProvider);
                        return UiSettingsRow(
                          icon: hasPremium == true ? FontAwesomeIcons.circleDollarToSlot : FontAwesomeIcons.solidGem,
                          title: hasPremium == true ? context.t.contributeTitle : context.t.premiumDialogTitle,
                          subtitle: hasPremium == true ? context.t.supportOurWorkDescription : context.t.unlockPremiumDescription,
                          iconColour: hasPremium == true ? context.colours.tertiaryPositive : context.colours.premiumAccent,
                          onTap: () async {
                            if (hasPremium == true) {
                              await launchUrl(Uri.parse(contributeLink));
                            } else {
                              final result = await Navigator.of(context).push(createUnlockPremiumRoute(context, {}));
                              if (result == true && mounted) setState(() {});
                            }
                          },
                        );
                      },
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.userShield,
                      title: context.t.viewPrivacyPolicy,
                      subtitle: context.t.viewPrivacyPolicyDescription,
                      onTap: () async {
                        launchUrl(Uri.parse(privacyPolicyLink));
                      },
                    ),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.fileContract,
                      title: context.t.viewEula,
                      subtitle: context.t.viewEulaDescription,
                      onTap: () async {
                        launchUrl(Uri.parse(eulaLink));
                      },
                    ),
                    FutureBuilder(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, versionSnapshot) => UiSettingsRow(
                        icon: FontAwesomeIcons.tag,
                        title: context.t.versionLabel,
                        subtitle: context.t.versionDescription,
                        trailing: UiPill(versionSnapshot.data?.version ?? "x.x.xx"),
                      ),
                    ),
                    SizedBox(height: spaceMD),
                    UiSectionLabel(context.t.dangerZone, color: context.colours.tertiaryNegative),
                    UiSettingsRow(
                      icon: FontAwesomeIcons.dumpsterFire,
                      title: context.t.iosClearDataAction,
                      subtitle: context.t.clearAllDataDescription,
                      backgroundColor: context.colours.secondaryNegative,
                      foregroundColor: context.colours.primaryLight,
                      onTap: () async {
                        await ConfirmClearDataDialog.showDialog(context, () async {
                          await uiSettingsManager.storage.deleteAll();
                          await repoManager.storage.deleteAll();
                          await uiSettingsManager.reinit();
                          ref.read(premiumStatusProvider.notifier).set(false);

                          Navigator.of(context).canPop() ? Navigator.pop(context) : null;
                        });
                      },
                    ),
                    SizedBox(height: spaceLG),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@pragma('vm:entry-point')
Route<String?> createGlobalSettingsMainRoute(BuildContext context, Object? args) {
  final args_ = Map<String, dynamic>.from(args as Map);

  return PageRouteBuilder(
    settings: const RouteSettings(name: global_settings_main),
    pageBuilder: (context, animation, secondaryAnimation) =>
        ShowCaseWidget(builder: (context) => GlobalSettingsMain(onboarding: args_["onboarding"] == true)),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
