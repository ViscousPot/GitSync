import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as mat;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<bool?> showDialog(BuildContext context, {required String remoteName}) => mat.showDialog<bool>(
  context: context,
  builder: (BuildContext context) => BaseAlertDialog(
    title: SizedBox(
      width: uiDialogWidth(context),
      child: Text(context.t.removeRemote, style: uiDialogTitleStyle(context)),
    ),
    content: SizedBox(
      width: uiDialogWidth(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(sprintf(context.t.removeRemoteDescription, [remoteName]), style: uiDialogBodyStyle(context)),
          SizedBox(height: spaceXS),
          Text(context.t.removeRemoteNote, style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS)),
        ],
      ),
    ),
    actions: [
      uiDialogActionButton(context, context.t.cancel),
      uiDialogActionButton(
        context,
        context.t.remove,
        icon: FontAwesomeIcons.trashCan,
        colour: context.colours.tertiaryNegative,
        textColour: context.colours.tertiaryDark,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  ),
);
