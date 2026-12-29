import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/issue_template_parser.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/issue_template.dart';
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:GitSync/ui/component/post_footer_indicator.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';

class CreateIssuePage extends ConsumerStatefulWidget {
  const CreateIssuePage({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  ConsumerState<CreateIssuePage> createState() => _CreateIssuePageState();
}

class _CreateIssuePageState extends ConsumerState<CreateIssuePage> {
  List<IssueTemplate> _templates = [];
  IssueTemplate? _selectedTemplate;
  bool _loadingTemplates = true;
  bool _submitting = false;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final Map<String, TextEditingController> _fieldControllers = {};
  final Map<String, dynamic> _fieldValues = {};

  @override
  void initState() {
    super.initState();
    _fetchTemplates();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    for (final c in _fieldControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  (String, String) _parseOwnerRepo() {
    final segments = Uri.parse(widget.remoteWebUrl).pathSegments;
    return (segments[0], segments[1].replaceAll(RegExp(r'\.git$'), ''));
  }

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  Future<void> _fetchTemplates() async {
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      if (mounted) setState(() => _loadingTemplates = false);
      return;
    }
    final templates = await manager.getIssueTemplates(widget.accessToken, owner, repo);
    if (!mounted) return;
    setState(() {
      _templates = templates;
      _loadingTemplates = false;
    });
  }

  void _selectTemplate(IssueTemplate? template) {
    for (final c in _fieldControllers.values) {
      c.dispose();
    }
    _fieldControllers.clear();
    _fieldValues.clear();
    if (template != null) {
      _titleController.text = template.title ?? '';
      _bodyController.text = template.body ?? '';
      for (final field in template.fields) {
        if (field.type == IssueTemplateFieldType.input || field.type == IssueTemplateFieldType.textarea) {
          _fieldControllers[field.id] = TextEditingController();
        } else if (field.type == IssueTemplateFieldType.dropdown) {
          _fieldValues[field.id] = null;
        } else if (field.type == IssueTemplateFieldType.checkboxes && field.checkboxes != null) {
          _fieldValues[field.id] = <int, bool>{for (var i = 0; i < field.checkboxes!.length; i++) i: false};
        }
      }
    } else {
      _titleController.clear();
      _bodyController.clear();
    }
    setState(() => _selectedTemplate = template);
  }

  bool get _canSubmit {
    if (_titleController.text.trim().isEmpty) return false;
    final template = _selectedTemplate;
    if (template != null && template.fields.isNotEmpty) {
      for (final field in template.fields) {
        if (!field.required) continue;
        if (field.type == IssueTemplateFieldType.markdown) continue;
        if (field.type == IssueTemplateFieldType.input || field.type == IssueTemplateFieldType.textarea) {
          if ((_fieldControllers[field.id]?.text ?? '').trim().isEmpty) return false;
        } else if (field.type == IssueTemplateFieldType.dropdown) {
          if (_fieldValues[field.id] == null) return false;
        } else if (field.type == IssueTemplateFieldType.checkboxes && field.checkboxes != null) {
          final checks = _fieldValues[field.id] as Map<int, bool>? ?? {};
          for (var i = 0; i < field.checkboxes!.length; i++) {
            if (field.checkboxes![i].required && checks[i] != true) return false;
          }
        }
      }
    }
    return true;
  }

  Future<void> _submitIssue() async {
    if (!_canSubmit || _submitting) return;
    setState(() => _submitting = true);
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      setState(() => _submitting = false);
      return;
    }
    final template = _selectedTemplate;
    String body;
    List<String>? labels;
    List<String>? assignees;
    if (template != null && template.fields.isNotEmpty) {
      final values = <String, dynamic>{};
      for (final field in template.fields) {
        if (field.type == IssueTemplateFieldType.input || field.type == IssueTemplateFieldType.textarea) {
          values[field.id] = _fieldControllers[field.id]?.text ?? '';
        } else {
          values[field.id] = _fieldValues[field.id];
        }
      }
      body = buildIssueBodyFromTemplate(template, values);
      labels = template.labels.isNotEmpty ? template.labels : null;
      assignees = template.assignees.isNotEmpty ? template.assignees : null;
    } else {
      body = _bodyController.text;
      labels = template?.labels.isNotEmpty == true ? template!.labels : null;
      assignees = template?.assignees.isNotEmpty == true ? template!.assignees : null;
    }
    final footer = ref.read(postFooterProvider).valueOrNull ?? '';
    if (footer.trim().isNotEmpty) body = '$body\n$footer';
    final result = await manager.createIssue(widget.accessToken, owner, repo, _titleController.text.trim(), body, labels: labels, assignees: assignees);
    if (!mounted) return;
    if (result != null && result.isSuccess) {
      Fluttertoast.showToast(msg: context.t.createIssueSuccess, toastLength: Toast.LENGTH_SHORT, gravity: null);
      Navigator.of(context).pop(true);
    } else {
      setState(() => _submitting = false);
      final errorMsg = result?.error;
      Fluttertoast.showToast(
        msg: errorMsg != null && errorMsg.isNotEmpty ? '${context.t.createIssueFailed}: $errorMsg' : context.t.createIssueFailed,
        toastLength: Toast.LENGTH_LONG,
        gravity: null,
      );
    }
  }

  Future<String?> _generateWithAi() async {
    final template = _selectedTemplate;
    final buffer = StringBuffer('Issue template: ${template?.name ?? 'Blank'}\n');
    if (template != null) {
      for (final field in template.fields) {
        if (field.type == IssueTemplateFieldType.input || field.type == IssueTemplateFieldType.textarea) {
          buffer.writeln('${field.label}: ${_fieldControllers[field.id]?.text ?? ''}');
        } else if (field.type == IssueTemplateFieldType.dropdown) {
          buffer.writeln('${field.label}: ${_fieldValues[field.id] ?? ''}');
        } else if (field.type == IssueTemplateFieldType.checkboxes && field.checkboxes != null) {
          final checks = _fieldValues[field.id] as Map<int, bool>? ?? {};
          for (var i = 0; i < field.checkboxes!.length; i++) {
            buffer.writeln('- [${checks[i] == true ? 'x' : ' '}] ${field.checkboxes![i].label}');
          }
        }
      }
    }
    final result = await aiComplete(
      systemPrompt: "Generate a GitHub issue title and description. The first line is the title (under 70 chars), then a blank line, then the markdown description.",
      userPrompt: buffer.toString(),
    );
    if (result == null) return null;
    final lines = result.trim().split('\n');
    _titleController.text = lines.first.trim();
    final bodyStart = lines.indexWhere((l) => l.trim().isNotEmpty, 1);
    if (bodyStart != -1) _bodyController.text = lines.sublist(bodyStart).join('\n').trim();
    if (mounted) setState(() {});
    return null;
  }

  Widget _templateChip(BuildContext context, String label, bool selected, VoidCallback onTap) => TextButton(
    onPressed: onTap,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(selected ? context.colours.primaryLight : context.colours.secondaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(color: selected ? context.colours.primaryDark : context.colours.primaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
    ),
  );

  Widget _fieldLabel(BuildContext context, IssueTemplateField field) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(field.label.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900)),
          if (field.required) Padding(
            padding: EdgeInsets.only(left: spaceXXXS),
            child: FaIcon(FontAwesomeIcons.asterisk, size: textXXS, color: context.colours.tertiaryNegative),
          ),
        ],
      ),
      if (field.description != null && field.description!.isNotEmpty) ...[
        SizedBox(height: spaceXXXXS),
        Text(field.description!, style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS)),
      ],
    ],
  );

  Widget _buildField(BuildContext context, IssueTemplateField field) {
    switch (field.type) {
      case IssueTemplateFieldType.markdown:
        return Padding(
          padding: EdgeInsets.only(bottom: spaceMD),
          child: prMarkdown(context, field.value ?? ''),
        );
      case IssueTemplateFieldType.input:
        return Padding(
          padding: EdgeInsets.only(bottom: spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel(context, field),
              SizedBox(height: spaceXXS),
              TextField(
                contextMenuBuilder: globalContextMenuBuilder,
                controller: _fieldControllers[field.id],
                maxLines: 1,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: context.colours.secondaryDark,
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
                  isCollapsed: true,
                  hintText: field.placeholder,
                  hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
                  contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
                ),
              ),
            ],
          ),
        );
      case IssueTemplateFieldType.textarea:
        return Padding(
          padding: EdgeInsets.only(bottom: spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel(context, field),
              SizedBox(height: spaceXXS),
              TextField(
                contextMenuBuilder: globalContextMenuBuilder,
                controller: _fieldControllers[field.id],
                maxLines: 6,
                minLines: 3,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: context.colours.secondaryDark,
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
                  isCollapsed: true,
                  hintText: field.placeholder,
                  hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
                  contentPadding: EdgeInsets.all(spaceSM),
                ),
              ),
            ],
          ),
        );
      case IssueTemplateFieldType.dropdown:
        final selected = _fieldValues[field.id] as String?;
        return Padding(
          padding: EdgeInsets.only(bottom: spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel(context, field),
              SizedBox(height: spaceXXS),
              TextButton(
                onPressed: () async {
                  final option = await showUiSheet<String>(
                    context,
                    builder: (sheetContext) => UiSheetFrame(
                      title: field.label,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final option in field.options ?? <String>[])
                            Padding(
                              padding: EdgeInsets.only(bottom: spaceXXXS),
                              child: TextButton(
                                onPressed: () => Navigator.of(sheetContext).pop(option),
                                style: ButtonStyle(
                                  backgroundColor: WidgetStatePropertyAll(option == selected ? context.colours.tertiaryDark : context.colours.secondaryDark),
                                  alignment: Alignment.centerLeft,
                                  padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
                                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                                ),
                                child: Text(option, style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                  if (option != null) setState(() => _fieldValues[field.id] = option);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                  alignment: Alignment.centerLeft,
                  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM)),
                  minimumSize: WidgetStatePropertyAll(Size.fromHeight(44)),
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selected ?? context.t.createIssueSelectTemplate,
                        style: TextStyle(color: selected != null ? context.colours.primaryLight : context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
                    ),
                    FaIcon(FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.tertiaryLight),
                  ],
                ),
              ),
            ],
          ),
        );
      case IssueTemplateFieldType.checkboxes:
        final checks = (_fieldValues[field.id] as Map<int, bool>?) ?? {};
        return Padding(
          padding: EdgeInsets.only(bottom: spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel(context, field),
              SizedBox(height: spaceXXS),
              for (var i = 0; i < (field.checkboxes?.length ?? 0); i++)
                Padding(
                  padding: EdgeInsets.only(bottom: spaceXXXS),
                  child: Material(
                    color: context.colours.secondaryDark,
                    borderRadius: BorderRadius.all(cornerRadiusSM),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _fieldValues[field.id] = {...checks, i: !(checks[i] ?? false)}),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
                        child: Row(
                          children: [
                            FaIcon(
                              (checks[i] ?? false) ? FontAwesomeIcons.solidSquareCheck : FontAwesomeIcons.squareCheck,
                              size: textMD,
                              color: (checks[i] ?? false) ? context.colours.primaryPositive : context.colours.tertiaryLight,
                            ),
                            SizedBox(width: spaceSM),
                            Expanded(
                              child: Text(
                                field.checkboxes![i].label,
                                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                              ),
                            ),
                            if (field.checkboxes![i].required)
                              FaIcon(FontAwesomeIcons.asterisk, size: textXXS, color: context.colours.tertiaryNegative),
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

  Widget _form(BuildContext context) {
    final template = _selectedTemplate;
    final useTemplateFields = template != null && template.fields.isNotEmpty;
    return ListView(
      padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceXXL),
      children: [
        if (_templates.isNotEmpty) ...[
          Wrap(
            spacing: spaceXS,
            runSpacing: spaceXS,
            children: [
              _templateChip(context, context.t.createIssueBlankIssue, template == null, () => _selectTemplate(null)),
              for (final item in _templates) _templateChip(context, item.name, template == item, () => _selectTemplate(item)),
            ],
          ),
          SizedBox(height: spaceSM),
        ],
        if (template != null && template.description.isNotEmpty) ...[
          Text(template.description, style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold)),
          SizedBox(height: spaceSM),
        ],
        Text(context.t.createIssueTitle.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900)),
        SizedBox(height: spaceXXS),
        AiWandField(
          onPressed: _generateWithAi,
          child: TextField(
            contextMenuBuilder: globalContextMenuBuilder,
            controller: _titleController,
            maxLines: 1,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              fillColor: context.colours.secondaryDark,
              filled: true,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusMD), borderSide: BorderSide.none),
              isCollapsed: true,
              hintText: context.t.createIssueTitleHint,
              hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD),
              contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        SizedBox(height: spaceMD),
        if (useTemplateFields) ...[
          for (final field in template.fields) _buildField(context, field),
        ] else ...[
          Text(context.t.createIssueBody.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900)),
          SizedBox(height: spaceXXS),
          PrMarkdownEditor(
            controller: _bodyController,
            hint: context.t.createIssueBodyHint,
            minLines: 8,
            maxLines: 12,
            onChanged: (_) => setState(() {}),
          ),
        ],
        PostFooterIndicator(),
        SizedBox(height: spaceMD),
        TextButton(
          onPressed: _submitting || !_canSubmit ? null : _submitIssue,
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(_submitting || !_canSubmit ? context.colours.tertiaryDark : context.colours.primaryPositive),
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
          ),
          child: _submitting
              ? SizedBox(width: textMD, height: textMD, child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS))
              : Text(
                  (useTemplateFields ? context.t.createIssue : context.t.createIssueSubmit).toUpperCase(),
                  style: TextStyle(color: _canSubmit ? context.colours.tertiaryDark : context.colours.tertiaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: context.colours.primaryDark,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
        ),
        title: Text(context.t.createIssue, style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL)),
      ),
      body: SafeArea(top: false, child: _loadingTemplates ? Center(child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS)) : _form(context)),
    );
  }
}

Route createCreateIssuePageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: create_issue_page),
    pageBuilder: (context, animation, secondaryAnimation) =>
        CreateIssuePage(gitProvider: gitProvider, remoteWebUrl: remoteWebUrl, accessToken: accessToken, githubAppOauth: githubAppOauth),
    transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
  );
}
