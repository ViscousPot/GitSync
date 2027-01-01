import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, Future<void> Function() deleteContentsCallback, Future<void> Function() cloneCallback) {
  bool overwriting = false;

  return mat.showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) => PopScope(
        canPop: !overwriting,
        child: UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.confirmCloneOverwriteTitle, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.t.confirmCloneOverwriteMsg, style: uiDialogBodyStyle(context)),
                SizedBox(height: spaceSM),
                Text(
                  context.t.confirmCloneOverwriteWarning,
                  style: TextStyle(color: context.colours.tertiaryNegative, fontWeight: FontWeight.bold, fontSize: textSM),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(
              context,
              context.t.cancel,
              enabled: !overwriting,
              textColour: overwriting ? context.colours.tertiaryLight : context.colours.primaryLight,
              onPressed: () => Navigator.of(context).pop(),
            ),
            uiDialogActionButton(
              context,
              context.t.confirmCloneOverwriteAction,
              icon: FontAwesomeIcons.trashCan,
              colour: context.colours.secondaryNegative,
              textColour: context.colours.primaryLight,
              loading: overwriting,
              onPressed: () async {
                setState(() => overwriting = true);
                await deleteContentsCallback();
                if (!context.mounted) return;
                Navigator.of(context).pop();
                await cloneCallback();
              },
            ),
          ],
        ),
      ),
    ),
  );
}
