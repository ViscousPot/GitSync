import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/release.dart';
import 'package:GitSync/type/tag.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_settings.dart';

class CreateReleasePage extends ConsumerStatefulWidget {
  const CreateReleasePage({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    this.initialTagName,
    this.existingRelease,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final String? initialTagName;
  final Release? existingRelease;

  @override
  ConsumerState<CreateReleasePage> createState() => _CreateReleasePageState();
}

class _CreateReleasePageState extends ConsumerState<CreateReleasePage> {
  late final TextEditingController _tagController = TextEditingController(text: widget.existingRelease?.tagName ?? widget.initialTagName ?? '');
  late final TextEditingController _titleController = TextEditingController(text: widget.existingRelease?.name ?? '');
  late final TextEditingController _bodyController = TextEditingController(text: widget.existingRelease?.description ?? '');
  late bool _draft = widget.existingRelease?.isDraft ?? false;
  late bool _prerelease = widget.existingRelease?.isPrerelease ?? false;
  bool _submitting = false;
  List<Tag> _tags = [];

  bool get _editing => widget.existingRelease != null;

  @override
  void initState() {
    super.initState();
    if (!_editing) _loadTags();
  }

  @override
  void dispose() {
    _tagController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  (String, String) _parseOwnerRepo() {
    final segments = Uri.parse(widget.remoteWebUrl).pathSegments;
    return (segments[0], segments[1].replaceAll(RegExp(r'\.git$'), ''));
  }

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  Future<void> _loadTags() async {
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) return;
    await manager.getTags(widget.accessToken, owner, repo, (tags) {
      if (mounted) setState(() => _tags = tags);
    }, (_) {});
  }

  Future<String?> _generateNotes() async {
    final result = await aiComplete(
      systemPrompt: "Generate concise GitHub release notes in markdown for the given tag and title. Include highlights and fixes.",
      userPrompt: 'Tag: ${_tagController.text.trim()}\nTitle: ${_titleController.text.trim()}',
    );
    return result?.trim();
  }

  Future<void> _submit() async {
    if (_submitting || _tagController.text.trim().isEmpty) return;
    setState(() => _submitting = true);
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      setState(() => _submitting = false);
      return;
    }
    final tag = _tagController.text.trim();
    final title = _titleController.text.trim();
    final body = _bodyController.text;
    if (_editing) {
      final (ok, error) = await manager.updateRelease(
        widget.accessToken,
        owner,
        repo,
        widget.existingRelease!.id,
        tagName: tag,
        name: title,
        body: body,
        draft: _draft,
        prerelease: _prerelease,
      );
      if (!mounted) return;
      if (ok) {
        Fluttertoast.showToast(msg: context.t.releaseUpdated, toastLength: Toast.LENGTH_SHORT, gravity: null);
        Navigator.of(context).pop(true);
      } else {
        setState(() => _submitting = false);
        Fluttertoast.showToast(
          msg: error != null && error.isNotEmpty ? '${context.t.releaseUpdateFailed}: $error' : context.t.releaseUpdateFailed,
          toastLength: Toast.LENGTH_LONG,
          gravity: null,
        );
      }
    } else {
      final result = await manager.createRelease(widget.accessToken, owner, repo, tag, title, body, draft: _draft, prerelease: _prerelease);
      if (!mounted) return;
      if (result != null && result.isSuccess) {
        Fluttertoast.showToast(msg: context.t.releaseCreated, toastLength: Toast.LENGTH_SHORT, gravity: null);
        Navigator.of(context).pop(true);
      } else {
        setState(() => _submitting = false);
        final error = result?.error;
        Fluttertoast.showToast(
          msg: error != null && error.isNotEmpty ? '${context.t.createReleaseFailed}: $error' : context.t.createReleaseFailed,
          toastLength: Toast.LENGTH_LONG,
          gravity: null,
        );
      }
    }
  }

  Widget _label(BuildContext context, String label) => Text(label.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900));

  Widget _switchRow(BuildContext context, String label, bool value, ValueChanged<bool> onChanged) => Container(
    padding: EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Row(
      children: [
        Expanded(child: Text(label.toUpperCase(), style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold))),
        UiSettingsSwitch(value: value, onChanged: onChanged),
      ],
    ),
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
        title: Text(
          _editing ? context.t.editRelease : context.t.createRelease,
          style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceXXL),
          children: [
            if (!_editing && _tags.isNotEmpty) ...[
              Text(context.t.releaseTag.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900)),
              SizedBox(height: spaceXXS),
              Wrap(
                spacing: spaceXS,
                runSpacing: spaceXS,
                children: [
                  for (final tag in _tags)
                    TextButton(
                      onPressed: () => setState(() => _tagController.text = tag.name),
                      style: ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(_tagController.text.trim() == tag.name ? context.colours.primaryLight : context.colours.secondaryDark),
                        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
                        minimumSize: WidgetStatePropertyAll(Size.zero),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
                      ),
                      child: Text(
                        tag.name.toUpperCase(),
                        style: TextStyle(
                          color: _tagController.text.trim() == tag.name ? context.colours.primaryDark : context.colours.primaryLight,
                          fontSize: textXS,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: spaceMD),
            ],
            _label(context, context.t.releaseTag),
            SizedBox(height: spaceXXS),
            TextField(
              contextMenuBuilder: globalContextMenuBuilder,
              controller: _tagController,
              maxLines: 1,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: context.colours.secondaryDark,
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusMD), borderSide: BorderSide.none),
                isCollapsed: true,
                hintText: context.t.releaseTagHint,
                hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
                contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
              ),
            ),
            SizedBox(height: spaceMD),
            _label(context, context.t.releaseTitle),
            SizedBox(height: spaceXXS),
            TextField(
              contextMenuBuilder: globalContextMenuBuilder,
              controller: _titleController,
              maxLines: 1,
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: context.colours.secondaryDark,
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusMD), borderSide: BorderSide.none),
                isCollapsed: true,
                hintText: context.t.releaseTitleHint,
                hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
                contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
              ),
            ),
            SizedBox(height: spaceMD),
            _label(context, context.t.releaseNotes),
            SizedBox(height: spaceXXS),
            PrMarkdownEditor(
              controller: _bodyController,
              hint: context.t.releaseNotesHint,
              minLines: 6,
              maxLines: 10,
              onAiDraft: _generateNotes,
            ),
            SizedBox(height: spaceMD),
            _switchRow(context, context.t.draft, _draft, (v) => setState(() => _draft = v)),
            SizedBox(height: spaceXS),
            _switchRow(context, context.t.preRelease, _prerelease, (v) => setState(() => _prerelease = v)),
            SizedBox(height: spaceMD),
            TextButton(
              onPressed: _submitting || _tagController.text.trim().isEmpty ? null : _submit,
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(_submitting || _tagController.text.trim().isEmpty ? context.colours.tertiaryDark : context.colours.primaryPositive),
                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
              ),
              child: _submitting
                  ? SizedBox(width: textMD, height: textMD, child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS))
                  : Text(
                      (_editing ? context.t.save : context.t.createRelease).toUpperCase(),
                      style: TextStyle(
                        color: _tagController.text.trim().isEmpty ? context.colours.tertiaryLight : context.colours.tertiaryDark,
                        fontSize: textMD,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

Route createCreateReleasePageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
  String? initialTagName,
  Release? existingRelease,
}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: "create_release_page"),
    pageBuilder: (context, animation, secondaryAnimation) => CreateReleasePage(
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      accessToken: accessToken,
      githubAppOauth: githubAppOauth,
      initialTagName: initialTagName,
      existingRelease: existingRelease,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
  );
}
