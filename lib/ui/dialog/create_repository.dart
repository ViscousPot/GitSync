import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CreateRepoResult {
  final bool createLocal;
  final bool createRemote;
  final String? repoName;
  final bool isPrivate;
  final bool initMainBranch;

  const CreateRepoResult({required this.createLocal, required this.createRemote, this.repoName, this.isPrivate = true, this.initMainBranch = true});
}

Future<CreateRepoResult?> showDialog(
  BuildContext context, {
  required bool hasOAuth,
  required String? providerName,
  required bool repoAlreadyExists,
  required String defaultRepoName,
}) async {
  return mat.showDialog<CreateRepoResult>(
    context: context,
    builder: (BuildContext context) {
      if (!hasOAuth && !repoAlreadyExists) {
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.createNewRepository, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.t.noGitRepoFoundMsg, style: uiDialogBodyStyle(context)),
                SizedBox(height: spaceMD),
                Text(
                  context.t.remoteSetupLaterMsg.toUpperCase(),
                  style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.create,
              icon: FontAwesomeIcons.plus,
              colour: context.colours.primaryPositive,
              textColour: context.colours.primaryDark,
              onPressed: () => Navigator.of(context).pop(CreateRepoResult(createLocal: true, createRemote: false)),
            ),
          ],
        );
      }

      return _OAuthCreateRepoDialog(repoAlreadyExists: repoAlreadyExists, providerName: providerName, defaultRepoName: defaultRepoName);
    },
  );
}

class _OAuthCreateRepoDialog extends StatefulWidget {
  final bool repoAlreadyExists;
  final String? providerName;
  final String defaultRepoName;

  const _OAuthCreateRepoDialog({required this.repoAlreadyExists, required this.providerName, required this.defaultRepoName});

  @override
  State<_OAuthCreateRepoDialog> createState() => _OAuthCreateRepoDialogState();
}

class _OAuthCreateRepoDialogState extends State<_OAuthCreateRepoDialog> {
  late final TextEditingController _nameController;
  bool _isPrivate = true;
  bool _initMainBranch = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.defaultRepoName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Widget _segment(BuildContext context, String label, bool selected, VoidCallback onTap) => TextButton(
    onPressed: onTap,
    style: ButtonStyle(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
      backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryInfo : context.colours.secondaryDark),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
    ),
    child: Text(
      label.toUpperCase(),
      textAlign: TextAlign.center,
      style: TextStyle(
        color: selected ? context.colours.primaryDark : context.colours.secondaryLight,
        fontSize: textSM,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final repoNameEmpty = _nameController.text.trim().isEmpty;

    return UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(
          widget.repoAlreadyExists ? context.t.createRemoteRepo : context.t.createNewRepository,
          style: uiDialogTitleStyle(context),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.repoAlreadyExists ? context.t.noRemoteDetectedMsg : context.t.noGitRepoFoundMsg,
              style: uiDialogBodyStyle(context),
            ),
            SizedBox(height: spaceMD),
            uiDialogTextField(
              context,
              controller: _nameController,
              label: context.t.repoName,
              hint: context.t.repoName,
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: spaceMD),
            Row(
              children: [
                Expanded(child: _segment(context, context.t.repoPrivate, _isPrivate, () => setState(() => _isPrivate = true))),
                SizedBox(width: spaceXS),
                Expanded(child: _segment(context, context.t.repoPublic, !_isPrivate, () => setState(() => _isPrivate = false))),
              ],
            ),
            SizedBox(height: spaceMD),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _initMainBranch = !_initMainBranch),
              child: Row(
                children: [
                  FaIcon(
                    _initMainBranch ? FontAwesomeIcons.solidSquareCheck : FontAwesomeIcons.squareCheck,
                    color: context.colours.primaryPositive,
                    size: textLG,
                  ),
                  SizedBox(width: spaceSM),
                  Expanded(
                    child: Text(
                      context.t.initMainBranch,
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        uiDialogActionButton(
          context,
          widget.repoAlreadyExists ? context.t.cancel : context.t.createLocalOnly,
          colour: context.colours.tertiaryDark,
          onPressed: () {
            if (widget.repoAlreadyExists) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pop(CreateRepoResult(createLocal: true, createRemote: false));
            }
          },
        ),
        uiDialogActionButton(
          context,
          context.t.createAndLinkRemote,
          icon: FontAwesomeIcons.link,
          colour: repoNameEmpty ? context.colours.tertiaryDark : context.colours.primaryPositive,
          textColour: repoNameEmpty ? context.colours.tertiaryLight : context.colours.primaryDark,
          onPressed: () {
            if (repoNameEmpty) return;
            Navigator.of(context).pop(
              CreateRepoResult(
                createLocal: !widget.repoAlreadyExists,
                createRemote: true,
                repoName: _nameController.text.trim(),
                isPrivate: _isPrivate,
                initMainBranch: _initMainBranch,
              ),
            );
          },
        ),
      ],
    );
  }
}
