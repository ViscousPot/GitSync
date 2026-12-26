import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<String?> showAuthRenameDialog(BuildContext context, AuthProfile profile) {
  final controller = TextEditingController(text: profile.label)
    ..selection = TextSelection(baseOffset: 0, extentOffset: profile.label.length);

  return showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final value = controller.text.trim();
        final canSave = value.isNotEmpty && value != profile.label;
        return BaseAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.renameSignIn, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                uiDialogTextField(
                  context,
                  controller: controller,
                  label: context.t.profileName,
                  hint: profile.defaultName,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                ),
                SizedBox(height: spaceXS),
                Text(context.t.renameSignInHelper, style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS)),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.rename,
              icon: FontAwesomeIcons.penToSquare,
              colour: canSave ? context.colours.tertiaryInfo : context.colours.tertiaryDark,
              textColour: canSave ? context.colours.tertiaryDark : context.colours.tertiaryLight,
              onPressed: () {
                if (!canSave) return;
                Navigator.of(context).pop(value);
              },
            ),
          ],
        );
      },
    ),
  );
}

Future<bool?> showAuthDeleteDialog(BuildContext context, AuthProfile profile, List<String> usedBy) => showDialog<bool>(
  context: context,
  builder: (context) => BaseAlertDialog(
    title: SizedBox(
      width: uiDialogWidth(context),
      child: Text(context.t.deleteSignIn, style: uiDialogTitleStyle(context)),
    ),
    content: SizedBox(
      width: uiDialogWidth(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(sprintf(context.t.deleteSignInDescription, [profile.label]), style: uiDialogBodyStyle(context)),
          SizedBox(height: spaceXS),
          Text(
            usedBy.isEmpty
                ? context.t.deleteSignInUnused
                : usedBy.length == 1
                ? sprintf(context.t.deleteSignInUsed, [usedBy.join(', ')])
                : sprintf(context.t.deleteSignInUsedPlural, [usedBy.join(', ')]),
            style: TextStyle(color: usedBy.isEmpty ? context.colours.secondaryLight : context.colours.tertiaryWarning, fontSize: textXS),
          ),
        ],
      ),
    ),
    actions: [
      uiDialogActionButton(context, context.t.cancel),
      uiDialogActionButton(
        context,
        context.t.delete,
        icon: FontAwesomeIcons.trashCan,
        colour: context.colours.tertiaryNegative,
        textColour: context.colours.tertiaryDark,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  ),
);

Future<bool?> showAuthScopeDialog(
  BuildContext context, {
  required String profileLabel,
  required String remoteName,
  required List<String> remoteNames,
}) => showDialog<bool>(
  context: context,
  builder: (context) => BaseAlertDialog(
    title: SizedBox(
      width: uiDialogWidth(context),
      child: Text(context.t.useForAllRemotesTitle, style: uiDialogTitleStyle(context)),
    ),
    content: SizedBox(
      width: uiDialogWidth(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(sprintf(context.t.useForAllRemotesDescription, [profileLabel, remoteName]), style: uiDialogBodyStyle(context)),
          SizedBox(height: spaceSM),
          Wrap(spacing: spaceXXS, runSpacing: spaceXXS, children: [for (final name in remoteNames) UiPill(name)]),
        ],
      ),
    ),
    actions: [
      uiDialogActionButton(
        context,
        sprintf(context.t.onlyRemote, [remoteName]),
        onPressed: () => Navigator.of(context).pop(false),
      ),
      uiDialogActionButton(
        context,
        context.t.allRemotes,
        colour: context.colours.tertiaryInfo,
        textColour: context.colours.tertiaryDark,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  ),
);
