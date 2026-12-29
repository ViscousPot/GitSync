import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/issue_template.dart';
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';

class CreatePrPage extends ConsumerStatefulWidget {
  const CreatePrPage({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  ConsumerState<CreatePrPage> createState() => _CreatePrPageState();
}

class _CreatePrPageState extends ConsumerState<CreatePrPage> {
  List<String> _branches = [];
  List<IssueTemplate> _templates = [];
  IssueTemplate? _selectedTemplate;
  String? _defaultBranch;
  String? _baseBranch;
  String? _headBranch;
  bool _loadingBranches = true;
  bool _submitting = false;
  bool _draft = false;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  (String, String) _parseOwnerRepo() {
    final segments = Uri.parse(widget.remoteWebUrl).pathSegments;
    return (segments[0], segments[1].replaceAll(RegExp(r'\.git$'), ''));
  }

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  Future<void> _fetchData() async {
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      if (mounted) setState(() => _loadingBranches = false);
      return;
    }
    final results = await Future.wait([
      manager.getRepoBranches(widget.accessToken, owner, repo),
      GitManager.getBranchName(),
      manager.getPrTemplates(widget.accessToken, owner, repo),
    ]);
    if (!mounted) return;
    final (branches, defaultBranch) = results[0] as (List<String>, String?);
    final currentBranch = results[1] as String?;
    final templates = results[2] as List<IssueTemplate>;
    String? headBranch;
    if (currentBranch != null && currentBranch != 'main' && currentBranch != 'master' && branches.contains(currentBranch)) {
      headBranch = currentBranch;
    }
    IssueTemplate? selectedTemplate;
    if (templates.length == 1) {
      selectedTemplate = templates.first;
      _bodyController.text = selectedTemplate.body ?? '';
    }
    setState(() {
      _branches = branches;
      _templates = templates;
      _selectedTemplate = selectedTemplate;
      _defaultBranch = defaultBranch;
      _baseBranch = defaultBranch ?? (branches.isNotEmpty ? branches.first : null);
      _headBranch = headBranch;
      _loadingBranches = false;
    });
  }

  void _selectTemplate(IssueTemplate? template) {
    _bodyController.text = template?.body ?? '';
    setState(() => _selectedTemplate = template);
  }

  bool get _canSubmit => _titleController.text.trim().isNotEmpty && _baseBranch != null && _headBranch != null && _baseBranch != _headBranch;

  Future<String?> _generateWithAi() async {
    final diff = (_baseBranch != null && _headBranch != null) ? await GitManager.getCommitDiff(_baseBranch!, _headBranch!) : null;
    final buffer = StringBuffer('Branch: $_headBranch → $_baseBranch\n');
    if (diff != null) {
      buffer.writeln('+${diff.insertions}/-${diff.deletions}');
      buffer.writeln('\nChanged files:');
      buffer.write(formatDiffParts(diff.diffParts));
    }
    if (_selectedTemplate?.body?.isNotEmpty == true) {
      buffer.writeln('\nTemplate:\n${_selectedTemplate!.body}');
    }
    final result = await aiComplete(
      systemPrompt:
          "Generate a pull request title and description. The first line is the title (under 70 chars), then a blank line, then the markdown description. Include a summary section and what changed.",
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

  Future<void> _submitPr() async {
    if (!_canSubmit || _submitting) return;
    final t = context.t;
    setState(() => _submitting = true);
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      setState(() => _submitting = false);
      return;
    }
    final footer = ref.read(postFooterProvider).valueOrNull ?? '';
    final bodyWithFooter = footer.trim().isEmpty ? _bodyController.text : '${_bodyController.text}\n$footer';
    final result = await manager.createPullRequest(
      widget.accessToken,
      owner,
      repo,
      _titleController.text.trim(),
      bodyWithFooter,
      _headBranch!,
      _baseBranch!,
      draft: _draft,
    );
    if (!mounted) return;
    if (result != null && result.isSuccess) {
      Fluttertoast.showToast(msg: t.createPrSuccess, toastLength: Toast.LENGTH_SHORT, gravity: null);
      Navigator.of(context).pop(true);
    } else {
      setState(() => _submitting = false);
      final errorMsg = result?.error;
      Fluttertoast.showToast(
        msg: errorMsg != null && errorMsg.isNotEmpty ? '${context.t.createPrFailed}: $errorMsg' : t.createPrFailed,
        toastLength: Toast.LENGTH_LONG,
        gravity: null,
      );
    }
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

  Widget _branchSelector(BuildContext context, String label, String? selected, ValueChanged<String> onSelect) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900)),
      SizedBox(height: spaceXXS),
      TextButton(
        onPressed: () async {
          final branch = await _showBranchSheet(context, label, selected);
          if (branch != null) onSelect(branch);
        },
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM)),
          minimumSize: WidgetStatePropertyAll(Size.fromHeight(44)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        child: Row(
          children: [
            FaIcon(FontAwesomeIcons.codeBranch, size: textSM, color: context.colours.secondaryLight),
            SizedBox(width: spaceXS),
            Expanded(
              child: Text(
                selected ?? context.t.createPrSelectBranch,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: selected != null ? context.colours.primaryLight : context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
            FaIcon(FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.tertiaryLight),
          ],
        ),
      ),
    ],
  );

  Future<String?> _showBranchSheet(BuildContext context, String label, String? selected) {
    return showUiSheet<String>(
      context,
      builder: (sheetContext) => UiSheetFrame(
        title: label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final branch in _branches)
              Padding(
                padding: EdgeInsets.only(bottom: spaceXXXS),
                child: TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(branch),
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(branch == selected ? context.colours.tertiaryDark : context.colours.secondaryDark),
                    alignment: Alignment.centerLeft,
                    padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                  ),
                  child: Row(
                    children: [
                      FaIcon(FontAwesomeIcons.codeBranch, size: textMD, color: branch == selected ? context.colours.primaryLight : context.colours.secondaryLight),
                      SizedBox(width: spaceSM),
                      Expanded(
                        child: Text(
                          branch,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (branch == _defaultBranch) UiPill(sheetContext.t.defaultBranch),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _form(BuildContext context) => ListView(
    padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceXXL),
    children: [
      if (_templates.length > 1) ...[
        Wrap(
          spacing: spaceXS,
          runSpacing: spaceXS,
          children: [
            _templateChip(context, context.t.createIssueBlankIssue, _selectedTemplate == null, () => _selectTemplate(null)),
            for (final template in _templates)
              _templateChip(context, template.name, _selectedTemplate == template, () => _selectTemplate(template)),
          ],
        ),
        SizedBox(height: spaceSM),
      ],
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _branchSelector(context, context.t.createPrBaseBranch, _baseBranch, (b) => setState(() => _baseBranch = b))),
          Padding(
            padding: EdgeInsets.only(top: spaceLG, left: spaceXS, right: spaceXS),
            child: FaIcon(FontAwesomeIcons.arrowRight, size: textSM, color: context.colours.secondaryLight),
          ),
          Expanded(child: _branchSelector(context, context.t.createPrHeadBranch, _headBranch, (b) => setState(() => _headBranch = b))),
        ],
      ),
      SizedBox(height: spaceMD),
      Container(
        padding: EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM),
        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.t.prCreateDraft.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
            UiSettingsSwitch(value: _draft, onChanged: (value) => setState(() => _draft = value)),
          ],
        ),
      ),
      SizedBox(height: spaceMD),
      Text(
        context.t.createPrTitle.toUpperCase(),
        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
      ),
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
            hintText: context.t.createPrTitleHint,
            hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD),
            contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      SizedBox(height: spaceMD),
      Text(
        context.t.createPrBody.toUpperCase(),
        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
      ),
      SizedBox(height: spaceXXS),
      PrMarkdownEditor(
        controller: _bodyController,
        hint: context.t.createPrBodyHint,
        minLines: 8,
        maxLines: 12,
        onChanged: (_) => setState(() {}),
      ),
      SizedBox(height: spaceMD),
      TextButton(
        onPressed: _submitting || !_canSubmit ? null : _submitPr,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(_submitting || !_canSubmit ? context.colours.tertiaryDark : context.colours.primaryPositive),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        child: _submitting
            ? SizedBox(width: textMD, height: textMD, child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS))
            : Text(
                context.t.createPrSubmit.toUpperCase(),
                style: TextStyle(color: _canSubmit ? context.colours.tertiaryDark : context.colours.tertiaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
              ),
      ),
    ],
  );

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
        title: Text(context.t.createPr, style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL)),
      ),
      body: SafeArea(
        top: false,
        child: _loadingBranches
            ? Center(child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS))
            : _form(context),
      ),
    );
  }
}

Route createCreatePrPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: create_pr_page),
    pageBuilder: (context, animation, secondaryAnimation) =>
        CreatePrPage(gitProvider: gitProvider, remoteWebUrl: remoteWebUrl, accessToken: accessToken, githubAppOauth: githubAppOauth),
    transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
  );
}
