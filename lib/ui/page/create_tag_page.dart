import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';

class CreateTagPage extends StatefulWidget {
  const CreateTagPage({super.key, required this.gitProvider, required this.remoteWebUrl, required this.accessToken, required this.githubAppOauth});

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;

  @override
  State<CreateTagPage> createState() => _CreateTagPageState();
}

class _CreateTagPageState extends State<CreateTagPage> {
  List<String> _branches = [];
  String? _defaultBranch;
  String? _branch;
  bool _loading = true;
  bool _submitting = false;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchBranches();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  (String, String) _parseOwnerRepo() {
    final segments = Uri.parse(widget.remoteWebUrl).pathSegments;
    return (segments[0], segments[1].replaceAll(RegExp(r'\.git$'), ''));
  }

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  Future<void> _fetchBranches() async {
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final (branches, defaultBranch) = await manager.getRepoBranches(widget.accessToken, owner, repo);
    if (!mounted) return;
    setState(() {
      _branches = branches;
      _defaultBranch = defaultBranch;
      _branch = defaultBranch ?? (branches.isNotEmpty ? branches.first : null);
      _loading = false;
    });
  }

  Future<void> _submit() async {
    if (_submitting || _nameController.text.trim().isEmpty || _branch == null) return;
    setState(() => _submitting = true);
    final (owner, repo) = _parseOwnerRepo();
    final manager = _manager;
    if (manager == null) {
      setState(() => _submitting = false);
      return;
    }
    final sha = await manager.getBranchHeadSha(widget.accessToken, owner, repo, _branch!);
    if (!mounted) return;
    if (sha == null) {
      setState(() => _submitting = false);
      Fluttertoast.showToast(msg: context.t.tagCreateFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
      return;
    }
    final (ok, error) = await manager.createTagRef(widget.accessToken, owner, repo, _nameController.text.trim(), sha);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: context.t.tagCreated, toastLength: Toast.LENGTH_SHORT, gravity: null);
      Navigator.of(context).pop(true);
    } else {
      setState(() => _submitting = false);
      Fluttertoast.showToast(
        msg: error != null && error.isNotEmpty ? '${context.t.tagCreateFailed}: $error' : context.t.tagCreateFailed,
        toastLength: Toast.LENGTH_LONG,
        gravity: null,
      );
    }
  }

  Future<void> _selectBranch() async {
    final branch = await showUiSheet<String>(
      context,
      builder: (sheetContext) => UiSheetFrame(
        title: sheetContext.t.tagTarget,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final branch in _branches)
              Padding(
                padding: EdgeInsets.only(bottom: spaceXXXS),
                child: TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(branch),
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(branch == _branch ? context.colours.tertiaryDark : context.colours.secondaryDark),
                    alignment: Alignment.centerLeft,
                    padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                  ),
                  child: Row(
                    children: [
                      FaIcon(FontAwesomeIcons.codeBranch, size: textMD, color: branch == _branch ? context.colours.primaryLight : context.colours.secondaryLight),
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
    if (branch != null) setState(() => _branch = branch);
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
        title: Text(context.t.createTag, style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL)),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? Center(child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS))
            : ListView(
                padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceXXL),
                children: [
                  Text(context.t.tagName.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900)),
                  SizedBox(height: spaceXXS),
                  TextField(
                    contextMenuBuilder: globalContextMenuBuilder,
                    controller: _nameController,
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
                  Text(context.t.tagTarget.toUpperCase(), style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900)),
                  SizedBox(height: spaceXXS),
                  TextButton(
                    onPressed: _selectBranch,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM)),
                      minimumSize: WidgetStatePropertyAll(Size.fromHeight(44)),
                      alignment: Alignment.centerLeft,
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Row(
                      children: [
                        FaIcon(FontAwesomeIcons.codeBranch, size: textSM, color: context.colours.secondaryLight),
                        SizedBox(width: spaceXS),
                        Expanded(
                          child: Text(
                            _branch ?? context.t.createPrSelectBranch,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                        ),
                        FaIcon(FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.tertiaryLight),
                      ],
                    ),
                  ),
                  SizedBox(height: spaceMD),
                  TextButton(
                    onPressed: _submitting || _nameController.text.trim().isEmpty ? null : _submit,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(_submitting || _nameController.text.trim().isEmpty ? context.colours.tertiaryDark : context.colours.primaryPositive),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: _submitting
                        ? SizedBox(width: textMD, height: textMD, child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS))
                        : Text(
                            context.t.createTag.toUpperCase(),
                            style: TextStyle(
                              color: _nameController.text.trim().isEmpty ? context.colours.tertiaryLight : context.colours.tertiaryDark,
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

Route createCreateTagPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: "create_tag_page"),
    pageBuilder: (context, animation, secondaryAnimation) =>
        CreateTagPage(gitProvider: gitProvider, remoteWebUrl: remoteWebUrl, accessToken: accessToken, githubAppOauth: githubAppOauth),
    transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
  );
}
