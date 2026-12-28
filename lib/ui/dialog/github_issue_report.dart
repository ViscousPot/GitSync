import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_device_card.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/info_dialog.dart' as InfoDialog;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(
  BuildContext context,
  Future<void> Function(String, String, String, bool) report, {
  String? initialTitle,
  List<(String, String)>? deviceInfoEntries,
}) => showUiSheet<void>(
  context,
  builder: (_) => _ReportBugSheet(initialTitle: initialTitle, deviceInfoEntries: deviceInfoEntries ?? const <(String, String)>[], report: report),
);

class _ReportBugSheet extends StatefulWidget {
  const _ReportBugSheet({required this.initialTitle, required this.deviceInfoEntries, required this.report});

  final String? initialTitle;
  final List<(String, String)> deviceInfoEntries;
  final Future<void> Function(String, String, String, bool) report;

  @override
  State<_ReportBugSheet> createState() => _ReportBugSheetState();
}

class _ReportBugSheetState extends State<_ReportBugSheet> {
  late final TextEditingController _titleController = TextEditingController(text: widget.initialTitle);
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _minimalReproController = TextEditingController();
  bool _includeLogFiles = true;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _minimalReproController.dispose();
    super.dispose();
  }

  bool get _canReport =>
      _titleController.text.trim().isNotEmpty && _descriptionController.text.trim().isNotEmpty && _minimalReproController.text.trim().isNotEmpty;

  Future<void> _toggleLogFiles(bool value) async {
    if (_includeLogFiles == value) return;
    setState(() => _includeLogFiles = value);
    if (!value) {
      await InfoDialog.showDialog(context, context.t.includeLogFiles, context.t.includeLogFilesDescription);
    }
  }

  Future<void> _submit() async {
    if (!_canReport) return;
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final minimalRepro = _minimalReproController.text.trim();
    final includeLogFiles = _includeLogFiles;
    Navigator.of(context).pop();
    await widget.report(title, description, minimalRepro, includeLogFiles);
  }

  Widget _logFilesRow(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => _toggleLogFiles(!_includeLogFiles),
    child: Container(
      padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXXXS, bottom: spaceXXXS),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Row(
        children: [
          SizedBox(
            width: textXL,
            child: FaIcon(
              FontAwesomeIcons.fileLines,
              size: textLG,
              color: _includeLogFiles ? context.colours.tertiaryInfo : context.colours.secondaryLight,
            ),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Text(
              context.t.includeLogs.toUpperCase(),
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            onPressed: () => openLogViewer(context, deviceInfoEntries: widget.deviceInfoEntries),
            tooltip: context.t.logsTitle,
            style: ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.all(spaceXXXS)),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: FaIcon(FontAwesomeIcons.eye, size: textMD, color: context.colours.tertiaryInfo),
          ),
          SizedBox(width: spaceXXXS),
          UiSettingsSwitch(value: _includeLogFiles, onChanged: _toggleLogFiles),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => UiSheetFrame(
    title: context.t.reportABug,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.deviceInfoEntries.isNotEmpty) ...[UiDeviceCard(entries: widget.deviceInfoEntries), SizedBox(height: spaceSM)],
        _logFilesRow(context),
        SizedBox(height: spaceMD),
        UiSettingsTextField(
          controller: _titleController,
          label: context.t.issueReportTitleTitle,
          hint: '',
          helper: context.t.issueReportTitleDesc,
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceSM),
        UiSettingsTextField(
          controller: _descriptionController,
          label: context.t.issueReportDescTitle,
          hint: '',
          helper: context.t.issueReportDescDesc,
          minLines: 3,
          maxLines: 5,
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceSM),
        UiSettingsTextField(
          controller: _minimalReproController,
          label: context.t.issueReportMinimalReproTitle,
          hint: '',
          helper: context.t.issueReportMinimalReproDesc,
          minLines: 3,
          maxLines: 5,
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spaceMD),
        uiSheetActions(context, enabled: _canReport, onSave: _submit, saveLabel: context.t.report),
      ],
    ),
  );
}
