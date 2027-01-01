import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(BuildContext context, String branchName, Future<void> Function() callback) {
  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => BaseAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(context.t.deleteBranchAction, style: uiDialogTitleStyle(context)),
      ),
      content: SizedBox(
        width: uiDialogWidth(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(sprintf(context.t.deleteBranchConfirm, [branchName]), style: uiDialogBodyStyle(context)),
            SizedBox(height: spaceXS),
            Text(
              context.t.deleteBranchNote,
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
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
          colour: context.colours.secondaryNegative,
          textColour: context.colours.primaryLight,
          onPressed: () async {
            Navigator.of(context).pop();
            await callback();
          },
        ),
      ],
    ),
  );
}
