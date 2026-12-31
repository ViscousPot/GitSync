import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/type/tag_target.dart';
import 'package:GitSync/ui/component/oauth_features_sidebar.dart';
import 'package:GitSync/ui/component/tag_target_picker.dart';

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
  TagTarget? _target;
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

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  bool get _canSubmit => _target != null && _nameController.text.trim().isNotEmpty;

  Future<void> _fetchBranches() async {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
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
      _target = defaultTagTarget(branches: branches, defaultBranch: defaultBranch);
      _loading = false;
    });
  }

  Future<void> _submit() async {
    final target = _target;
    if (_submitting || _nameController.text.trim().isEmpty || target == null) return;
    setState(() => _submitting = true);
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) {
      setState(() => _submitting = false);
      return;
    }
    final sha = target.isBranch
        ? await manager.getBranchHeadSha(widget.accessToken, owner, repo, target.branch!)
        : target.commit!.sha.length == 40
        ? target.commit!.sha
        : await manager.resolveCommitSha(widget.accessToken, owner, repo, target.commit!.sha);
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

  Future<void> _selectTarget() async {
    final target = await pickTagTarget(
      context,
      manager: _manager,
      accessToken: widget.accessToken,
      remoteWebUrl: widget.remoteWebUrl,
      branches: _branches,
      defaultBranch: _defaultBranch,
      selected: _target,
    );
    if (target != null && mounted) setState(() => _target = target);
  }

  @override
  Widget build(BuildContext context) {
    return OAuthFeaturePageScaffold(
      gitProvider: widget.gitProvider,
      feature: ShowcaseFeature.tags,
      title: context.t.createTag,
      body: SafeArea(
        top: false,
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
              )
            : ListView(
                padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceXXL),
                children: [
                  Text(
                    context.t.tagName.toUpperCase(),
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
                  ),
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
                  Text(
                    context.t.tagTarget.toUpperCase(),
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: spaceXXS),
                  TagTargetField(target: _target, defaultBranch: _defaultBranch, onTap: _selectTarget),
                  SizedBox(height: spaceMD),
                  TextButton(
                    onPressed: _submitting || !_canSubmit ? null : _submit,
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        _submitting || !_canSubmit ? context.colours.tertiaryDark : context.colours.primaryPositive,
                      ),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: _submitting
                        ? SizedBox(
                            width: textMD,
                            height: textMD,
                            child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
                          )
                        : Text(
                            context.t.createTag.toUpperCase(),
                            style: TextStyle(
                              color: !_canSubmit ? context.colours.tertiaryLight : context.colours.tertiaryDark,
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
  return oauthFeaturePageRoute(
    settings: const RouteSettings(name: "create_tag_page"),
    pageBuilder: (context) => CreateTagPage(gitProvider: gitProvider, remoteWebUrl: remoteWebUrl, accessToken: accessToken, githubAppOauth: githubAppOauth),
    
  );
}
