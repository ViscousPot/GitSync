import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<bool> _showGuide(BuildContext context, String title, String message) async {
  final result = await mat.showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => UiAlertDialog(
      title: Row(
        children: [
          FaIcon(FontAwesomeIcons.circleInfo, color: context.colours.tertiaryInfo, size: textMD),
          SizedBox(width: spaceXS),
          Expanded(child: Text(title, style: uiDialogTitleStyle(context))),
        ],
      ),
      content: SingleChildScrollView(
        child: Text(message, style: uiDialogBodyStyle(context)),
      ),
      actions: [
        uiDialogActionButton(
          context,
          context.t.continueLabel,
          icon: FontAwesomeIcons.squareArrowUpRight,
          colour: context.colours.primaryPositive,
          textColour: context.colours.primaryDark,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<bool> showLoginGuide(BuildContext context) => _showGuide(context, context.t.githubScopedLoginTitle, context.t.githubScopedLoginMsg);

Future<bool> showRepoSelectionGuide(BuildContext context) => _showGuide(context, context.t.githubScopedRepoTitle, context.t.githubScopedRepoMsg);
