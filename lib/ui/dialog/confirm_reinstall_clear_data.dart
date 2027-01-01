import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../constant/dimens.dart';
import '../../../global.dart';
import '../../../ui/dialog/ui_dialog.dart';
import 'confirm_clear_data.dart' as ConfirmClearDataDialog;

Future<void> showDialog(BuildContext context, Future<void> Function() deleteContentsCallback) {
  bool clearing = false;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) => PopScope(
        canPop: !clearing,
        child: UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.iosClearDataTitle, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.t.iosClearDataMsg, style: uiDialogBodyStyle(context)),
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
              context.t.skip,
              enabled: !clearing,
              textColour: clearing ? context.colours.tertiaryLight : context.colours.primaryLight,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            uiDialogActionButton(
              context,
              context.t.iosClearDataAction,
              icon: FontAwesomeIcons.trashCan,
              colour: context.colours.secondaryNegative,
              textColour: context.colours.primaryLight,
              loading: clearing,
              onPressed: () async {
                await ConfirmClearDataDialog.showDialog(context, () async {
                  setState(() => clearing = true);
                  await deleteContentsCallback();
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                });
              },
            ),
          ],
        ),
      ),
    ),
  );
}
