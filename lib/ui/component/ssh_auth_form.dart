import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/dialog/confirm_priv_key_copy.dart' as ConfirmPrivKeyCopyDialog;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SshAuthForm extends StatefulWidget {
  final Future<void> Function(String passphrase, String privateKey) onAuthenticated;
  final BuildContext parentContext;

  const SshAuthForm({super.key, required this.onAuthenticated, required this.parentContext});

  @override
  State<SshAuthForm> createState() => _SshAuthFormState();
}

class _SshAuthFormState extends State<SshAuthForm> {
  final _importPassphraseController = TextEditingController();
  final _importKeyController = TextEditingController();
  final _generatePassphraseController = TextEditingController();
  int _mode = 0;
  bool _busy = false;
  (String, String)? keyPair;
  bool pubKeyCopied = false;
  bool privKeyCopied = false;

  String? _lastCopiedSensitive;

  @override
  void dispose() {
    _maybeClearClipboard();
    _importPassphraseController.dispose();
    _importKeyController.dispose();
    _generatePassphraseController.dispose();
    super.dispose();
  }

  Future<void> _maybeClearClipboard() async {
    final tracked = _lastCopiedSensitive;
    if (tracked == null) return;
    try {
      final current = await Clipboard.getData(Clipboard.kTextPlain);
      if (current?.text == tracked) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
    } catch (_) {}
    _lastCopiedSensitive = null;
  }

  Future<void> _importKey() async {
    final key = _importKeyController.text.trim();
    if (key.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      await widget.onAuthenticated(_importPassphraseController.text, key);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _generateKeys() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final generated = await runGitOperation<(String, String)?>(
        LogType.GenerateKeyPair,
        (event) => event == null || event["result"] == null ? null : (event["result"][0], event["result"][1]),
        {"passphrase": _generatePassphraseController.text},
      );
      if (!mounted) return;
      setState(() {
        keyPair = generated;
        pubKeyCopied = false;
        privKeyCopied = false;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmGeneratedKey() async {
    final pair = keyPair;
    if (pair == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _maybeClearClipboard();
      await widget.onAuthenticated(_generatePassphraseController.text, pair.$1);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _copyPrivateKey() {
    final pair = keyPair;
    if (pair == null) return;
    ConfirmPrivKeyCopyDialog.showDialog(widget.parentContext, () async {
      await Clipboard.setData(ClipboardData(text: pair.$1));
      _lastCopiedSensitive = pair.$1;
      if (mounted) setState(() => privKeyCopied = true);
    });
  }

  Future<void> _copyPublicKey() async {
    final pair = keyPair;
    if (pair == null) return;
    await Clipboard.setData(ClipboardData(text: pair.$2));
    _lastCopiedSensitive = pair.$2;
    if (mounted) setState(() => pubKeyCopied = true);
  }

  Widget _keyRow(
    BuildContext context, {
    required String label,
    required String value,
    required bool enabled,
    required bool copied,
    required VoidCallback onTap,
  }) => UiSettingsRow(
    icon: FontAwesomeIcons.key,
    title: label,
    subtitle: value,
    onTap: enabled ? onTap : null,
    trailing: FaIcon(
      copied ? FontAwesomeIcons.clipboardCheck : FontAwesomeIcons.solidCopy,
      size: textMD,
      color: !enabled ? context.colours.tertiaryLight : (copied ? context.colours.primaryPositive : context.colours.primaryLight),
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
        context.t.sshAuthKeyTypes,
        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
      ),
      SizedBox(height: spaceMD),
      UiSettingsTextField(
        controller: _importPassphraseController,
        label: context.t.passphrase,
        hint: context.t.optionalLabel.toUpperCase(),
        obscure: true,
        enabled: !_busy,
      ),
      SizedBox(height: spaceSM),
      UiSettingsTextField(
        controller: _importKeyController,
        label: context.t.privateKey,
        hint: context.t.sshPrivKeyExample,
        monospace: true,
        minLines: 4,
        maxLines: 8,
        enabled: !_busy,
        onChanged: (_) => setState(() {}),
      ),
      SizedBox(height: spaceMD),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          uiSheetActionButton(
            context,
            context.t.importKey,
            primary: true,
            enabled: _importKeyController.text.trim().isNotEmpty && !_busy,
            onPressed: _importKey,
          ),
        ],
      ),
      if (_busy) ...[SizedBox(height: spaceSM), Center(child: CircularProgressIndicator(color: context.colours.primaryLight))],
    ],
  );

  Widget _generatePanel(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      UiSettingsTextField(
        controller: _generatePassphraseController,
        label: context.t.passphrase,
        hint: context.t.optionalLabel.toUpperCase(),
        obscure: true,
        enabled: !_busy,
        onChanged: (_) {
          if (keyPair != null) {
            setState(() {
              keyPair = null;
              pubKeyCopied = false;
              privKeyCopied = false;
            });
          }
        },
      ),
      SizedBox(height: spaceSM),
      _keyRow(
        context,
        label: context.t.privKey,
        value: keyPair?.$1 ?? context.t.sshPrivKeyExample,
        enabled: keyPair != null && !_busy,
        copied: privKeyCopied,
        onTap: _copyPrivateKey,
      ),
      SizedBox(height: spaceXS),
      _keyRow(
        context,
        label: context.t.pubKey,
        value: keyPair?.$2 ?? context.t.sshPubKeyExample,
        enabled: keyPair != null && !_busy,
        copied: pubKeyCopied,
        onTap: _copyPublicKey,
      ),
      SizedBox(height: spaceMD),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          uiSheetActionButton(
            context,
            keyPair == null ? context.t.generateKeys : context.t.confirmKeySaved,
            primary: true,
            enabled: !_busy && (keyPair == null || pubKeyCopied),
            onPressed: keyPair == null ? _generateKeys : _confirmGeneratedKey,
          ),
        ],
      ),
      if (_busy) ...[SizedBox(height: spaceSM), Center(child: CircularProgressIndicator(color: context.colours.primaryLight))],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: spaceMD),
        UiSegmentedControl(
          options: [
            UiSegmentedOption(label: context.t.importMode, selected: _mode == 0, onTap: _busy ? () {} : () => setState(() => _mode = 0)),
            UiSegmentedOption(label: context.t.generateMode, selected: _mode == 1, onTap: _busy ? () {} : () => setState(() => _mode = 1)),
          ],
        ),
        SizedBox(height: spaceMD),
        if (_mode == 0) _importPanel(context) else _generatePanel(context),
      ],
    );
  }
}
