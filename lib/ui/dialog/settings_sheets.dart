import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/dialog/reauth_scope_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<(String, String)?> showAuthorSettingsSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String initialName,
  required String initialEmail,
  required String nameLabel,
  required String emailLabel,
}) => showUiSheet<(String, String)>(
  context,
  builder: (_) => _AuthorSettingsSheet(
    title: title,
    subtitle: subtitle,
    initialName: initialName,
    initialEmail: initialEmail,
    nameLabel: nameLabel,
    emailLabel: emailLabel,
  ),
);

class _AuthorSettingsSheet extends StatefulWidget {
  const _AuthorSettingsSheet({
    required this.title,
    required this.subtitle,
    required this.initialName,
    required this.initialEmail,
    required this.nameLabel,
    required this.emailLabel,
  });

  final String title;
  final String subtitle;
  final String initialName;
  final String initialEmail;
  final String nameLabel;
  final String emailLabel;

  @override
  State<_AuthorSettingsSheet> createState() => _AuthorSettingsSheetState();
}

class _AuthorSettingsSheetState extends State<_AuthorSettingsSheet> {
  late final TextEditingController _nameController = TextEditingController(text: widget.initialName);
  late final TextEditingController _emailController = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool get _canSave => _nameController.text.trim().isNotEmpty && _emailController.text.trim().isNotEmpty;

  void _save() {
    if (!_canSave) return;
    Navigator.of(context).pop((_nameController.text.trim(), _emailController.text.trim()));
  }

  @override
  Widget build(BuildContext context) => UiSheetFrame(
    title: widget.title,
    subtitle: widget.subtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiSettingsTextField(controller: _nameController, label: widget.nameLabel, hint: context.t.authorName, onChanged: (_) => setState(() {})),
        SizedBox(height: spaceSM),
        UiSettingsTextField(controller: _emailController, label: widget.emailLabel, hint: context.t.authorEmail, onChanged: (_) => setState(() {})),
        SizedBox(height: spaceMD),
        uiSheetActions(context, enabled: _canSave, onSave: _save),
      ],
    ),
  );
}

Future<(String, String)?> showSyncMessageSettingsSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String initialMessage,
  required String initialTimeFormat,
  required String messageLabel,
  required String timeFormatLabel,
}) => showUiSheet<(String, String)>(
  context,
  builder: (_) => _SyncMessageSettingsSheet(
    title: title,
    subtitle: subtitle,
    initialMessage: initialMessage,
    initialTimeFormat: initialTimeFormat,
    messageLabel: messageLabel,
    timeFormatLabel: timeFormatLabel,
  ),
);

class _SyncMessageSettingsSheet extends StatefulWidget {
  const _SyncMessageSettingsSheet({
    required this.title,
    required this.subtitle,
    required this.initialMessage,
    required this.initialTimeFormat,
    required this.messageLabel,
    required this.timeFormatLabel,
  });

  final String title;
  final String subtitle;
  final String initialMessage;
  final String initialTimeFormat;
  final String messageLabel;
  final String timeFormatLabel;

  @override
  State<_SyncMessageSettingsSheet> createState() => _SyncMessageSettingsSheetState();
}

class _SyncMessageSettingsSheetState extends State<_SyncMessageSettingsSheet> {
  late final TextEditingController _messageController = TextEditingController(text: widget.initialMessage);
  late final TextEditingController _formatController = TextEditingController(text: widget.initialTimeFormat);

  @override
  void dispose() {
    _messageController.dispose();
    _formatController.dispose();
    super.dispose();
  }

  bool get _canSave => _messageController.text.trim().isNotEmpty && _formatController.text.trim().isNotEmpty;

  void _save() {
    if (!_canSave) return;
    Navigator.of(context).pop((_messageController.text.trim(), _formatController.text.trim()));
  }

  @override
  Widget build(BuildContext context) => UiSheetFrame(
    title: widget.title,
    subtitle: widget.subtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiSettingsTextField(
          controller: _messageController,
          label: widget.messageLabel,
          hint: defaultSyncMessage,
          helper: context.t.syncMessageHelper,
          minLines: 2,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceSM),
        UiSettingsTextField(
          controller: _formatController,
          label: widget.timeFormatLabel,
          hint: defaultSyncMessageTimeFormat,
          helper: context.t.syncMessageTimeFormatHelper,
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceMD),
        uiSheetActions(context, enabled: _canSave, onSave: _save),
      ],
    ),
  );
}

Future<(String, String)?> showIgnoreFilesSettingsSheet(BuildContext context, {required String initialGitIgnore, required String initialExclude}) =>
    showUiSheet<(String, String)>(
      context,
      builder: (_) => _IgnoreFilesSettingsSheet(initialGitIgnore: initialGitIgnore, initialExclude: initialExclude),
    );

class _IgnoreFilesSettingsSheet extends StatefulWidget {
  const _IgnoreFilesSettingsSheet({required this.initialGitIgnore, required this.initialExclude});

  final String initialGitIgnore;
  final String initialExclude;

  @override
  State<_IgnoreFilesSettingsSheet> createState() => _IgnoreFilesSettingsSheetState();
}

class _IgnoreFilesSettingsSheetState extends State<_IgnoreFilesSettingsSheet> {
  late final TextEditingController _gitIgnoreController = TextEditingController(text: widget.initialGitIgnore);
  late final TextEditingController _excludeController = TextEditingController(text: widget.initialExclude);

  @override
  void dispose() {
    _gitIgnoreController.dispose();
    _excludeController.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop((_gitIgnoreController.text, _excludeController.text));

  Future<void> _openEditor(String title, TextEditingController controller) async {
    await pushWorkspaceRoute(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _IgnoreFileEditorPage(title: title, controller: controller),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _openInEditorButton(BuildContext context, VoidCallback onPressed) => TextButton.icon(
    onPressed: onPressed,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
      minimumSize: WidgetStatePropertyAll(Size(0, 36)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
    ),
    icon: FaIcon(FontAwesomeIcons.fileCode, size: textSM, color: context.colours.tertiaryInfo),
    label: Text(
      context.t.openInEditor.toUpperCase(),
      style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
    ),
  );

  @override
  Widget build(BuildContext context) => UiSheetFrame(
    title: context.t.gitIgnoreExcludeTitle,
    subtitle: context.t.ignoreFilesSheetSubtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiSettingsTextField(
          controller: _gitIgnoreController,
          label: context.t.gitIgnore,
          hint: context.t.gitIgnoreHint,
          helper: context.t.ignoreAllDevicesDescription,
          monospace: true,
          minLines: 4,
          maxLines: 8,
          headerAction: _openInEditorButton(context, () => _openEditor(context.t.gitIgnore, _gitIgnoreController)),
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceSM),
        UiSettingsTextField(
          controller: _excludeController,
          label: context.t.gitInfoExclude,
          hint: context.t.gitInfoExcludeHint,
          helper: context.t.ignoreThisDeviceDescription,
          monospace: true,
          minLines: 4,
          maxLines: 8,
          headerAction: _openInEditorButton(context, () => _openEditor(context.t.gitInfoExclude, _excludeController)),
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceMD),
        uiSheetActions(context, enabled: true, onSave: _save),
      ],
    ),
  );
}

class _IgnoreFileEditorPage extends StatefulWidget {
  const _IgnoreFileEditorPage({required this.title, required this.controller});

  final String title;
  final TextEditingController controller;

  @override
  State<_IgnoreFileEditorPage> createState() => _IgnoreFileEditorPageState();
}

class _IgnoreFileEditorPageState extends State<_IgnoreFileEditorPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colours.primaryDark,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
      ),
      title: Text(
        widget.title,
        style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
      ),
      centerTitle: false,
    ),
    body: Padding(
      padding: EdgeInsets.all(spaceMD),
      child: Container(
        padding: EdgeInsets.all(spaceSM),
        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
        child: TextField(
          contextMenuBuilder: globalContextMenuBuilder,
          controller: widget.controller,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontFamily: 'monospace', height: 1.4),
          cursorColor: context.colours.primaryLight,
          decoration: InputDecoration(
            border: InputBorder.none,
            isCollapsed: true,
            hintText: context.t.fileContentsHint,
            hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontFamily: 'monospace'),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
    ),
  );
}

Future<String?> showPostFooterSettingsSheet(BuildContext context, {required String initial}) =>
    showUiSheet<String>(context, builder: (_) => _PostFooterSettingsSheet(initial: initial));

class _PostFooterSettingsSheet extends StatefulWidget {
  const _PostFooterSettingsSheet({required this.initial});

  final String initial;

  @override
  State<_PostFooterSettingsSheet> createState() => _PostFooterSettingsSheetState();
}

class _PostFooterSettingsSheetState extends State<_PostFooterSettingsSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) => UiSheetFrame(
    title: context.t.postFooterTitle,
    subtitle: context.t.postFooterSheetSubtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiSettingsTextField(
          controller: _controller,
          label: context.t.postFooterLabel,
          hint: context.t.postFooterHint,
          minLines: 4,
          maxLines: 8,
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceMD),
        uiSheetActions(context, enabled: true, onSave: _save),
      ],
    ),
  );
}

Future<void> showCommitSigningSheet(BuildContext context, {required VoidCallback onChanged}) =>
    showUiSheet<void>(context, builder: (_) => CommitSigningSheet(onChanged: onChanged));

class CommitSigningSheet extends ConsumerStatefulWidget {
  const CommitSigningSheet({super.key, required this.onChanged});

  final VoidCallback onChanged;

  @override
  ConsumerState<CommitSigningSheet> createState() => _CommitSigningSheetState();
}

class _CommitSigningSheetState extends ConsumerState<CommitSigningSheet> {
  final _importPassphraseController = TextEditingController();
  final _keyController = TextEditingController();
  final _generatePassphraseController = TextEditingController();

  bool _loading = true;
  bool _busy = false;
  String? _signingKey;
  AuthProfile? _profile;
  GitProvider? _provider;
  int _mode = 0;
  String? _pendingPrivateKey;
  String? _pendingPublicKey;
  String _pendingPassphrase = "";

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _importPassphraseController.dispose();
    _keyController.dispose();
    _generatePassphraseController.dispose();
    _pendingPrivateKey = null;
    _pendingPublicKey = null;
    super.dispose();
  }

  Future<void> _load() async {
    final key = await uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);
    final profile = await uiSettingsManager.getActiveAuthProfile();
    final provider = profile?.provider ?? await uiSettingsManager.getGitProvider();
    if (!mounted) return;
    setState(() {
      _signingKey = key;
      _profile = profile;
      _provider = provider;
      _loading = false;
    });
  }

  bool get _usingAuthKey => _provider == GitProvider.SSH && _signingKey == "";

  bool get _hasCustomKey => _signingKey != null && _signingKey!.isNotEmpty;

  bool get _enabled => _usingAuthKey || _hasCustomKey;

  bool get _supportsUpload => _profile != null && _profile!.provider.isOAuthProvider;

  Future<void> _saveKey(String key, String passphrase) async {
    await uiSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningKey, key);
    await uiSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningPassphrase, passphrase);
    if (mounted) setState(() => _signingKey = key);
    widget.onChanged();
  }

  Future<void> _removeKey() async {
    await uiSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningKey, null);
    await uiSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningPassphrase, null);
    _pendingPrivateKey = null;
    _pendingPublicKey = null;
    _pendingPassphrase = "";
    if (mounted) {
      setState(() {
        _signingKey = null;
        _keyController.clear();
        _importPassphraseController.clear();
      });
    }
    widget.onChanged();
  }

  Future<void> _setUseAuthKey(bool value) async {
    await uiSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningKey, value ? "" : null);
    await uiSettingsManager.setStringNullable(StorageKey.setman_gitCommitSigningPassphrase, null);
    if (mounted) setState(() => _signingKey = value ? "" : null);
    widget.onChanged();
  }

  Future<void> _importKey() async {
    if (_busy) return;
    final key = _keyController.text;
    if (key.trim().isEmpty) return;
    final passphrase = _importPassphraseController.text;
    setState(() => _busy = true);
    try {
      await _saveKey(key, passphrase);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _generateAndUpload() async {
    if (_busy) return;
    final t = context.t;
    final messengerContext = context;
    setState(() => _busy = true);
    try {
      final profile = _profile ?? await uiSettingsManager.getActiveAuthProfile();
      if (profile == null || !profile.provider.isOAuthProvider) {
        throw Exception(t.signingKeyUploadUnavailable);
      }
      final manager = GitProviderManager.getGitProviderManager(profile.provider, profile.scopedOauth);
      if (manager == null || !manager.supportsSshSigningKeyUpload) {
        throw Exception(t.signingKeyUploadUnavailable);
      }

      final passphrase = _generatePassphraseController.text;
      var privateKey = _pendingPrivateKey;
      var publicKey = _pendingPublicKey;
      if (privateKey == null || publicKey == null || _pendingPassphrase != passphrase) {
        final keyPair = await runGitOperation<(String, String)?>(
          LogType.GenerateKeyPair,
          (event) => event == null || event["result"] == null ? null : (event["result"][0] as String, event["result"][1] as String),
          {"passphrase": passphrase},
        );
        if (keyPair == null) throw Exception(t.signingKeyUploadFailed);
        privateKey = keyPair.$1;
        publicKey = keyPair.$2;
        _pendingPrivateKey = privateKey;
        _pendingPublicKey = publicKey;
        _pendingPassphrase = passphrase;
      }
      final privateKeyToSave = privateKey;
      final publicKeyToUpload = publicKey;

      final title = "GitSync ${DateTime.now().toLocal().toString().split(" ").first}";
      await runWithOAuthScopes<void>(
        messengerContext,
        profile: profile,
        action: (token) async {
          await manager.uploadSshSigningKey(token, title, publicKeyToUpload.trim());
        },
      );

      await _saveKey(privateKeyToSave, passphrase);
      _pendingPrivateKey = null;
      _pendingPublicKey = null;
      _pendingPassphrase = "";
      if (!mounted) return;
      Fluttertoast.showToast(msg: t.signingKeyGeneratedUploaded, toastLength: Toast.LENGTH_SHORT, gravity: null);
      Navigator.of(context).pop();
    } on OAuthScopeCancelledException {
      return;
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString().replaceFirst("Exception: ", ""), toastLength: Toast.LENGTH_LONG, gravity: null);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _importedCard(BuildContext context) => Container(
    padding: EdgeInsets.only(left: spaceSM, right: spaceXXS, top: spaceXXS, bottom: spaceXXS),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Row(
      children: [
        FaIcon(FontAwesomeIcons.key, color: context.colours.primaryPositive, size: textMD),
        SizedBox(width: spaceSM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (_usingAuthKey ? context.t.authKeyInUse : context.t.commitKeyImported).toUpperCase(),
                style: TextStyle(color: context.colours.primaryPositive, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
              Text(
                _usingAuthKey ? context.t.authKeySigningDescription : context.t.keyImportedDescription,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: context.t.delete,
          onPressed: _busy ? null : _removeKey,
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.all(spaceXS)),
            minimumSize: WidgetStatePropertyAll(Size.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: FaIcon(FontAwesomeIcons.trash, size: textSM, color: context.colours.tertiaryNegative),
        ),
      ],
    ),
  );

  Widget _importPanel(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.t.importPrivateKeyMsg,
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
      ),
      SizedBox(height: spaceXS),
      Text(
        context.t.commitSigningKeyTypes,
        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
      ),
      SizedBox(height: spaceMD),
      UiSettingsTextField(
        controller: _importPassphraseController,
        label: context.t.passphrase,
        hint: context.t.optionalLabel.toUpperCase(),
        obscure: true,
      ),
      SizedBox(height: spaceSM),
      UiSettingsTextField(
        controller: _keyController,
        label: context.t.privateKey,
        hint: context.t.sshPrivKeyExample,
        monospace: true,
        minLines: 4,
        maxLines: 8,
        enabled: !_busy,
        onChanged: (_) => setState(() {}),
      ),
      SizedBox(height: spaceMD),
      uiSheetActions(
        context,
        enabled: _keyController.text.trim().isNotEmpty && !_busy,
        onSave: _importKey,
        saveLabel: _enabled ? context.t.replaceKey : context.t.importCommitKey,
      ),
    ],
  );

  Widget _generatePanel(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        sprintf(context.t.generateKeyDescription, [(_profile?.label ?? _provider?.name ?? "").toString()]),
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
      ),
      SizedBox(height: spaceMD),
      UiSettingsTextField(
        controller: _generatePassphraseController,
        label: context.t.passphrase,
        hint: context.t.generateKeyPassphraseHint,
        obscure: true,
        enabled: !_busy,
        onChanged: (_) {
          _pendingPrivateKey = null;
          _pendingPublicKey = null;
        },
      ),
      SizedBox(height: spaceMD),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          uiSheetActionButton(context, context.t.cancel, onPressed: _busy ? null : () => Navigator.of(context).pop()),
          SizedBox(width: spaceXS),
          uiSheetActionButton(context, context.t.generateSigningKey, primary: true, enabled: !_busy, onPressed: _generateAndUpload),
        ],
      ),
      if (_busy) ...[SizedBox(height: spaceSM), Center(child: CircularProgressIndicator(color: context.colours.primaryLight))],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final status = UiPill(
      _enabled ? context.t.statusOn : context.t.statusOff,
      color: _enabled ? context.colours.secondaryPositive.withAlpha(90) : null,
      textColor: _enabled ? context.colours.tertiaryPositive : context.colours.secondaryLight,
    );
    return UiSheetFrame(
      title: context.t.commitSigningTitle,
      subtitle: context.t.commitSigningSheetSubtitle,
      titleTrailing: _loading ? null : status,
      child: _loading
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: spaceXL),
              child: Center(child: CircularProgressIndicator(color: context.colours.primaryLight)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_enabled) ...[_importedCard(context), SizedBox(height: spaceMD)],
                if (_provider == GitProvider.SSH) ...[
                  UiSettingsRow(
                    icon: FontAwesomeIcons.key,
                    title: context.t.useSshKey,
                    subtitle: context.t.authKeyToggleSubtitle,
                    onTap: _busy ? null : () => _setUseAuthKey(!_usingAuthKey),
                    trailing: UiSettingsSwitch(value: _usingAuthKey, onChanged: _busy ? (_) {} : _setUseAuthKey),
                  ),
                  SizedBox(height: spaceMD),
                ],
                if (_supportsUpload) ...[
                  UiSegmentedControl(
                    options: [
                      UiSegmentedOption(label: context.t.importMode, selected: _mode == 0, onTap: _busy ? () {} : () => setState(() => _mode = 0)),
                      UiSegmentedOption(label: context.t.generateMode, selected: _mode == 1, onTap: _busy ? () {} : () => setState(() => _mode = 1)),
                    ],
                  ),
                  SizedBox(height: spaceMD),
                ],
                if (_mode == 1 && _supportsUpload) _generatePanel(context) else _importPanel(context),
              ],
            ),
    );
  }
}
