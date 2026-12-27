import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as mat;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<bool?> showConfirmUntrackAllDialog(BuildContext context) => mat.showDialog<bool>(
  context: context,
  builder: (BuildContext context) => BaseAlertDialog(
    title: SizedBox(
      width: uiDialogWidth(context),
      child: Text(context.t.untrackAllTitle, style: uiDialogTitleStyle(context)),
    ),
    content: SizedBox(
      width: uiDialogWidth(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t.untrackAllConfirm, style: uiDialogBodyStyle(context)),
          SizedBox(height: spaceXS),
          Text(
            context.t.untrackAllNote,
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
          ),
        ],
      ),
    ),
    actions: [
      uiDialogActionButton(context, context.t.cancel),
      uiDialogActionButton(
        context,
        context.t.untrackAll,
        icon: FontAwesomeIcons.linkSlash,
        colour: context.colours.tertiaryWarning,
        textColour: context.colours.primaryDark,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  ),
);
