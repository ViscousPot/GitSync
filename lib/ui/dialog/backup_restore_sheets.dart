import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/api/manager/storage_migrations.dart';
import 'package:GitSync/api/notification_settings.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/scheduled_sync_settings.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/page/unlock_premium.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showBackupSheet(BuildContext context) => showUiSheet<void>(context, builder: (_) => const BackupSheet());

Future<bool?> showRestoreSheet(BuildContext context) => showUiSheet<bool>(context, builder: (_) => const RestoreSheet());

class BackupSheet extends StatefulWidget {
  const BackupSheet({super.key});

  @override
  State<BackupSheet> createState() => _BackupSheetState();
}

class _BackupSheetState extends State<BackupSheet> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _saving = false;
  bool _saved = false;
  String? _fileName;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _canSave => _passwordController.text.trim().isNotEmpty && _confirmController.text == _passwordController.text;

  String? _confirmError(BuildContext context) {
    if (_confirmController.text.isEmpty || _confirmController.text == _passwordController.text) return null;
    return context.t.passwordsDoNotMatch;
  }

  Future<void> _save() async {
    if (!_canSave || _saving) return;
    final t = context.t;
    setState(() => _saving = true);
    try {
      final repoManagerSettings = await repoManager.getAll();
      final repoCount = (await repoManager.getStringList(StorageKey.repoman_repoNames)).length;
      final settingsManagerSettings = <Map<String, String>>[];

      for (var i = 0; i < repoCount; i++) {
        final settingsManager = SettingsManager();
        await settingsManager.reinit(repoIndex: i);
        settingsManagerSettings.add(await settingsManager.getAll());
      }

      final Map<String, dynamic> settingsMap = {"repoManager": repoManagerSettings, "settingsManager": settingsManagerSettings};
      final fileName = sprintf(t.backupFileTemplate, [DateTime.now().toLocal().toString().replaceAll(":", "-")]);
      final bytes = Uint8List.fromList(utf8.encode(await encryptMap(settingsMap, _passwordController.text)));
      final savedPath = await FilePicker.platform.saveFile(dialogTitle: t.selectBackupLocation, fileName: fileName, bytes: bytes);
      if (!mounted) return;
      if (savedPath == null) {
        setState(() => _saving = false);
        return;
      }
      setState(() {
        _saving = false;
        _saved = true;
        _fileName = fileName;
      });
    } catch (e, stackTrace) {
      Logger.logError(LogType.Global, e, stackTrace);
      if (!mounted) return;
      setState(() => _saving = false);
      Fluttertoast.showToast(msg: t.backupFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Widget _includedItem(BuildContext context, String title, String description) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: textXL,
        child: FaIcon(FontAwesomeIcons.solidCircleCheck, size: textSM, color: context.colours.tertiaryInfo),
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
            Text(
              description,
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _includedCard(BuildContext context) => Container(
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _includedItem(context, context.t.backupAppSettings, context.t.backupAppSettingsDescription),
        SizedBox(height: spaceXS),
        _includedItem(context, context.t.backupRepositorySettings, context.t.backupRepositorySettingsDescription),
        SizedBox(height: spaceXS),
        _includedItem(context, context.t.backupContainerList, context.t.backupContainerListDescription),
        SizedBox(height: spaceSM),
        Divider(height: 1, color: context.colours.tertiaryDark),
        SizedBox(height: spaceXS),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: textXL,
              child: FaIcon(FontAwesomeIcons.circleMinus, size: textSM, color: context.colours.secondaryLight),
            ),
            SizedBox(width: spaceSM),
            Expanded(
              child: Text(
                context.t.backupExcludesFiles,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_saved) {
      return UiSheetFrame(
        title: t.backupCreatedTitle,
        subtitle: t.backupCreatedDescription,
        maxHeightFactor: 0.88,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(spaceMD),
              decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
              child: Row(
                children: [
                  FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.primaryPositive),
                  SizedBox(width: spaceSM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.encryptedBackup.toUpperCase(),
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: spaceXXXXS),
                        Text(
                          _fileName ?? '',
                          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: spaceMD),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [_SheetActionButton(label: t.done, primary: true, onPressed: () => Navigator.of(context).pop())],
            ),
          ],
        ),
      );
    }

    return UiSheetFrame(
      title: t.encryptedBackup,
      subtitle: t.backupSheetSubtitle,
      maxHeightFactor: 0.88,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.whatGetsBackedUp.toUpperCase(), style: uiTinyLabelStyle(context)),
          SizedBox(height: spaceXS),
          _includedCard(context),
          SizedBox(height: spaceSM),
          _warningCard(
            context,
            title: t.backupPasswordWarningTitle,
            description: t.backupPasswordWarningDescription,
            icon: FontAwesomeIcons.triangleExclamation,
          ),
          SizedBox(height: spaceMD),
          _BackupPasswordField(
            label: t.backupPasswordLabel,
            helper: t.backupPasswordHelper,
            hint: t.backupPasswordHint,
            controller: _passwordController,
            obscure: _obscurePassword,
            showLabel: t.showPassword,
            hideLabel: t.hidePassword,
            onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: spaceSM),
          _BackupPasswordField(
            label: t.confirmBackupPasswordLabel,
            helper: t.confirmBackupPasswordHelper,
            hint: t.confirmBackupPasswordHint,
            controller: _confirmController,
            obscure: _obscureConfirm,
            showLabel: t.showPassword,
            hideLabel: t.hidePassword,
            errorText: _confirmError(context),
            onToggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: spaceMD),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _SheetActionButton(label: t.cancel, onPressed: () => Navigator.of(context).pop()),
              SizedBox(width: spaceXS),
              _SheetActionButton(
                label: _saving ? t.encryptingBackup : t.createBackup,
                primary: true,
                enabled: _canSave,
                loading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _RestoreStep { choose, review, done }

class RestoreSheet extends ConsumerStatefulWidget {
  const RestoreSheet({super.key});

  @override
  ConsumerState<RestoreSheet> createState() => _RestoreSheetState();
}

class _RestoreSheetState extends ConsumerState<RestoreSheet> {
  final _passwordController = TextEditingController();
  _RestoreStep _step = _RestoreStep.choose;
  File? _file;
  String? _fileName;
  bool _obscurePassword = true;
  bool _unlocking = false;
  bool _restoring = false;
  String? _passwordError;
  Map<String, dynamic>? _settingsMap;
  int _repoCount = 0;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (_unlocking || _restoring) return;
    if (!await requestStoragePerm(false) && !await requestStoragePerm()) return;
    final result = await FilePicker.platform.pickFiles();
    final path = result?.files.single.path;
    if (result == null || path == null || !mounted) return;
    setState(() {
      _file = File(path);
      _fileName = result.files.single.name;
      _passwordError = null;
    });
  }

  Future<void> _unlock() async {
    if (_file == null || _passwordController.text.trim().isEmpty || _unlocking) return;
    final t = context.t;
    setState(() {
      _unlocking = true;
      _passwordError = null;
    });
    try {
      final raw = await _file!.readAsString();
      final decoded = await decryptMap(raw, _passwordController.text);
      final repoManagerSettings = decoded["repoManager"];
      final settingsManagerSettings = decoded["settingsManager"];
      if (repoManagerSettings is! Map || settingsManagerSettings is! List || settingsManagerSettings.any((entry) => entry is! Map)) {
        throw const FormatException();
      }
      if (!mounted) return;
      setState(() {
        _unlocking = false;
        _settingsMap = decoded;
        _repoCount = settingsManagerSettings.length;
        _step = _RestoreStep.review;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _unlocking = false;
        _passwordError = t.invalidPassword;
      });
    }
  }

  Future<void> _restore() async {
    final settingsMap = _settingsMap;
    if (_restoring || settingsMap == null) return;
    final t = context.t;
    setState(() => _restoring = true);
    try {
      final repoManagerSettings = Map<String, dynamic>.from(settingsMap["repoManager"] as Map);
      final settingsManagerSettings = List<dynamic>.from(settingsMap["settingsManager"] as List);

      await repoManager.setAll(repoManagerSettings);
      for (var i = 0; i < settingsManagerSettings.length; i++) {
        final settingsManager = SettingsManager();
        await settingsManager.reinit(repoIndex: i);
        await settingsManager.setAll(Map<String, dynamic>.from(settingsManagerSettings[i] as Map));
      }

      for (var i = 0; i < settingsManagerSettings.length; i++) {
        final settingsManager = SettingsManager();
        await settingsManager.reinit(repoIndex: i);
        await GitManager.clearLocks();

        final notifications = await NotificationSettings.load(settingsManager);
        if (!await Permission.notification.isGranted && notifications.enabledCount > 0) {
          if (!await Permission.notification.request().isGranted) {
            await NotificationSettings.disabled.save(settingsManager);
          }
        }

        if (Platform.isAndroid) {
          await registerScheduledSync(i, await settingsManager.getString(StorageKey.setman_schedule));
        }
      }

      await runStorageMigrations();
      await uiSettingsManager.reinit();
      if (!mounted) return;
      setState(() {
        _restoring = false;
        _step = _RestoreStep.done;
      });
    } catch (e, stackTrace) {
      Logger.logError(LogType.Global, e, stackTrace);
      if (!mounted) return;
      setState(() => _restoring = false);
      Fluttertoast.showToast(msg: t.restoreFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Widget _fileCard(BuildContext context) {
    final hasFile = _file != null;
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _pickFile,
        child: Padding(
          padding: EdgeInsets.all(spaceSM),
          child: Row(
            children: [
              FaIcon(hasFile ? FontAwesomeIcons.solidFileLines : FontAwesomeIcons.folderOpen, size: textLG, color: context.colours.tertiaryInfo),
              SizedBox(width: spaceSM),
              Expanded(
                child: hasFile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _fileName ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            context.t.encryptedBackupFile,
                            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                          ),
                        ],
                      )
                    : Text(
                        context.t.selectBackupFile.toUpperCase(),
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
              ),
              SizedBox(width: spaceXS),
              Text(
                (hasFile ? context.t.change : context.t.browse).toUpperCase(),
                style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reviewItem(BuildContext context, String text) => Row(
    children: [
      FaIcon(FontAwesomeIcons.solidCircleCheck, size: textSM, color: context.colours.tertiaryInfo),
      SizedBox(width: spaceSM),
      Expanded(
        child: Text(
          text.toUpperCase(),
          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
        ),
      ),
    ],
  );

  Widget _reviewCard(BuildContext context) {
    final containersLabel = _repoCount == 1 ? context.t.restoreContainersCountSingular : sprintf(context.t.restoreContainersCount, [_repoCount]);
    return Container(
      padding: EdgeInsets.all(spaceSM),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _reviewItem(context, context.t.backupAppSettings),
          SizedBox(height: spaceXS),
          _reviewItem(context, context.t.backupRepositorySettings),
          SizedBox(height: spaceXS),
          _reviewItem(context, containersLabel),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_step == _RestoreStep.review) {
      final hasPremium = ref.watch(premiumStatusProvider) == true;
      final needsPremium = _repoCount > 1 && !hasPremium;
      return UiSheetFrame(
        title: t.reviewRestoreTitle,
        subtitle: t.reviewRestoreDescription,
        maxHeightFactor: 0.88,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _statusCard(context, text: t.backupUnlocked, color: context.colours.primaryPositive),
            SizedBox(height: spaceMD),
            Text(t.whatWillBeRestored.toUpperCase(), style: uiTinyLabelStyle(context)),
            SizedBox(height: spaceXS),
            _reviewCard(context),
            SizedBox(height: spaceSM),
            _warningCard(
              context,
              title: t.restoreCurrentSettingsTitle,
              description: t.restoreCurrentSettingsDescription,
              icon: FontAwesomeIcons.triangleExclamation,
            ),
            if (needsPremium) ...[
              SizedBox(height: spaceSM),
              _warningCard(
                context,
                title: t.restorePremiumRequiredTitle,
                description: t.restorePremiumRequiredDescription,
                icon: FontAwesomeIcons.solidGem,
                background: context.colours.premiumSurface,
                iconColour: context.colours.premiumAccent,
                titleColour: context.colours.premiumAccent,
              ),
            ],
            SizedBox(height: spaceMD),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _SheetActionButton(label: t.cancel, onPressed: () => Navigator.of(context).pop()),
                SizedBox(width: spaceXS),
                if (needsPremium)
                  _SheetActionButton(
                    label: t.premiumDialogTitle,
                    primary: true,
                    onPressed: () async {
                      await pushWorkspaceRoute(context, createUnlockPremiumRoute(context, {}));
                      if (mounted) setState(() {});
                    },
                  )
                else
                  _SheetActionButton(
                    label: _restoring ? t.restoringSettings : t.restoreSettings,
                    destructive: true,
                    loading: _restoring,
                    onPressed: _restore,
                  ),
              ],
            ),
          ],
        ),
      );
    }

    if (_step == _RestoreStep.done) {
      return UiSheetFrame(
        title: t.settingsRestoredTitle,
        subtitle: t.settingsRestoredDescription,
        maxHeightFactor: 0.88,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(spaceMD),
              decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
              child: Row(
                children: [
                  FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.primaryPositive),
                  SizedBox(width: spaceSM),
                  Expanded(
                    child: Text(
                      t.repositoryFilesUnchanged,
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: spaceMD),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [_SheetActionButton(label: t.done, primary: true, onPressed: () => Navigator.of(context).pop(true))],
            ),
          ],
        ),
      );
    }

    final canUnlock = _file != null && _passwordController.text.trim().isNotEmpty;
    return UiSheetFrame(
      title: t.encryptedRestore,
      subtitle: t.restoreSheetSubtitle,
      maxHeightFactor: 0.88,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.backupFileLabel.toUpperCase(), style: uiTinyLabelStyle(context)),
          SizedBox(height: spaceXS),
          _fileCard(context),
          SizedBox(height: spaceMD),
          _BackupPasswordField(
            label: t.restorePasswordLabel,
            helper: t.restorePasswordHelper,
            hint: t.restorePasswordHint,
            controller: _passwordController,
            obscure: _obscurePassword,
            showLabel: t.showPassword,
            hideLabel: t.hidePassword,
            errorText: _passwordError,
            onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
            onChanged: (_) => setState(() {
              if (_passwordError != null) _passwordError = null;
            }),
          ),
          SizedBox(height: spaceMD),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _SheetActionButton(label: t.cancel, onPressed: () => Navigator.of(context).pop()),
              SizedBox(width: spaceXS),
              _SheetActionButton(
                label: _unlocking ? t.unlockingBackup : t.unlockBackup,
                primary: true,
                enabled: canUnlock,
                loading: _unlocking,
                onPressed: _unlock,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Row(
      children: [
        FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: color),
        SizedBox(width: spaceSM),
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

Widget _statusCard(BuildContext context, {required String text, required Color color}) => _StatusCard(text: text, color: color);

Widget _warningCard(
  BuildContext context, {
  required String title,
  required String description,
  required FaIconData icon,
  Color? background,
  Color? iconColour,
  Color? titleColour,
}) => Container(
  padding: EdgeInsets.all(spaceSM),
  decoration: BoxDecoration(color: background ?? context.colours.secondaryWarning.withAlpha(30), borderRadius: BorderRadius.all(cornerRadiusMD)),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: textXL,
        child: FaIcon(icon, size: textSM, color: iconColour ?? context.colours.tertiaryWarning),
      ),
      SizedBox(width: spaceSM),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(color: titleColour ?? context.colours.tertiaryWarning, fontSize: textSM, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: spaceXXXXS),
            Text(
              description,
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
            ),
          ],
        ),
      ),
    ],
  ),
);

class _SheetActionButton extends StatelessWidget {
  const _SheetActionButton({
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.destructive = false,
    this.enabled = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool primary;
  final bool destructive;
  final bool enabled;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final background = !enabled
        ? context.colours.tertiaryDark
        : destructive
        ? context.colours.secondaryNegative
        : primary
        ? context.colours.primaryPositive
        : Colors.transparent;
    final foreground = !enabled
        ? context.colours.tertiaryLight
        : destructive
        ? context.colours.primaryLight
        : primary
        ? context.colours.primaryDark
        : context.colours.primaryLight;
    return TextButton(
      onPressed: enabled && !loading ? onPressed : null,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(background),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            SizedBox(
              width: textSM,
              height: textSM,
              child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
            ),
            SizedBox(width: spaceXS),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(color: foreground, fontSize: textSM, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _BackupPasswordField extends StatefulWidget {
  const _BackupPasswordField({
    required this.label,
    required this.helper,
    required this.hint,
    required this.controller,
    required this.obscure,
    required this.showLabel,
    required this.hideLabel,
    required this.onToggleObscure,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final String helper;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final String showLabel;
  final String hideLabel;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  State<_BackupPasswordField> createState() => _BackupPasswordFieldState();
}

class _BackupPasswordFieldState extends State<_BackupPasswordField> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;
    final hasError = widget.errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label.toUpperCase(),
          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: spaceXXXXS),
        Text(
          widget.helper,
          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
        ),
        SizedBox(height: spaceXXS),
        Container(
          decoration: BoxDecoration(
            color: context.colours.secondaryDark,
            borderRadius: BorderRadius.all(cornerRadiusMD),
            border: Border.all(
              color: hasError
                  ? context.colours.tertiaryNegative
                  : focused
                  ? context.colours.tertiaryInfo
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          padding: EdgeInsets.only(left: spaceSM),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  contextMenuBuilder: globalContextMenuBuilder,
                  controller: widget.controller,
                  focusNode: _focusNode,
                  obscureText: widget.obscure,
                  enableSuggestions: !widget.obscure,
                  autocorrect: !widget.obscure,
                  onChanged: widget.onChanged,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w500),
                  cursorColor: context.colours.primaryLight,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: widget.hint,
                    hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
                    contentPadding: EdgeInsets.symmetric(vertical: spaceSM),
                  ),
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: IconButton(
                    onPressed: widget.onToggleObscure,
                    tooltip: widget.obscure ? widget.showLabel : widget.hideLabel,
                    padding: EdgeInsets.all(spaceXS),
                    constraints: BoxConstraints(),
                    icon: FaIcon(
                      widget.obscure ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                      size: textMD,
                      color: context.colours.secondaryLight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.errorText != null)
          Padding(
            padding: EdgeInsets.only(top: spaceXXS),
            child: Text(
              widget.errorText!,
              style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textXS),
            ),
          ),
      ],
    );
  }
}
