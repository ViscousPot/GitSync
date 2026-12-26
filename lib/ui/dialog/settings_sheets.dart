import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:flutter/material.dart';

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
