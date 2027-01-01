import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, Function() callback, {push = false}) {
  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(push ? context.t.confirmForcePush : context.t.confirmForcePull, style: uiDialogTitleStyle(context)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(push ? context.t.confirmForcePushMsg : context.t.confirmForcePullMsg, style: uiDialogBodyStyle(context)),
            SizedBox(height: spaceSM),
            Text(
              context.t.localHistoryOverwriteWarning,
              style: TextStyle(color: context.colours.tertiaryNegative, fontWeight: FontWeight.bold, fontSize: textSM),
            ),
          ],
        ),
      ),
      actions: [
        uiDialogActionButton(context, context.t.cancel),
        uiDialogActionButton(
          context,
          push ? context.t.forcePush : context.t.forcePull,
          icon: push ? FontAwesomeIcons.arrowUpFromBracket : FontAwesomeIcons.cloudArrowDown,
          colour: context.colours.secondaryNegative,
          textColour: context.colours.primaryLight,
          onPressed: () {
            Navigator.of(context).maybePop();
            callback();
          },
        ),
      ],
    ),
  );
}
