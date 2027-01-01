import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';

Future<void> showDialog(BuildContext context, {push = false}) async {
  return mat.showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => PopScope(
      child: UiAlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(push ? context.t.forcePushing : context.t.forcePulling, style: uiDialogTitleStyle(context)),
            ),
            SizedBox(
              height: textXL,
              width: textXL,
              child: Center(
                child: CircularProgressIndicator(
                  backgroundColor: context.colours.secondaryLight,
                  color: context.colours.primaryPositive,
                  semanticsLabel: push ? context.t.forcePushProgressLabel : context.t.forcePullProgressLabel,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            context.t.forcePushPullMessage,
            style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textMD, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    ),
  );
}
