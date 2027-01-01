import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, Future<void> Function() deleteContentsCallback) {
  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(context.t.clearDataConfirmTitle, style: uiDialogTitleStyle(context)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t.clearDataConfirmMsg, style: uiDialogBodyStyle(context)),
            SizedBox(height: spaceSM),
            Text(
              context.t.confirmCloneOverwriteWarning,
              style: TextStyle(color: context.colours.tertiaryNegative, fontWeight: FontWeight.bold, fontSize: textSM),
            ),
          ],
        ),
      ),
      actions: [
        uiDialogActionButton(context, context.t.cancel),
        uiDialogActionButton(
          context,
          context.t.iosClearDataAction,
          icon: FontAwesomeIcons.trashCan,
          colour: context.colours.secondaryNegative,
          textColour: context.colours.primaryLight,
          onPressed: () async {
            Navigator.of(context).maybePop();
            await deleteContentsCallback();
          },
        ),
      ],
    ),
  );
}
