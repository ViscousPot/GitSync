import 'dart:io';

import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';

Future<void> showDialog(BuildContext context, Future<void> Function() callback) {
  if (Platform.isIOS) return Future.value();

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) {
      final paragraphs = context.t.accessibilityServiceDisclosureMessage.split('\n\n');
      return BaseAlertDialog(
        title: SizedBox(
          width: uiDialogWidth(context),
          child: Text(
            context.t.accessibilityServiceDisclosureTitle,
            style: uiDialogTitleStyle(context),
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < paragraphs.length; i++) ...[
                if (i > 0) SizedBox(height: spaceSM),
                Text(
                  paragraphs[i],
                  style: i == paragraphs.length - 1 && paragraphs.length > 1
                      ? TextStyle(color: context.colours.secondaryLight, fontSize: textXS)
                      : uiDialogBodyStyle(context),
                ),
              ],
            ],
          ),
        ),
        actions: <Widget>[
          uiDialogActionButton(context, context.t.cancel),
          uiDialogActionButton(
            context,
            context.t.ok,
            colour: context.colours.primaryPositive,
            textColour: context.colours.primaryDark,
            onPressed: () async {
              Navigator.of(context).canPop() ? Navigator.pop(context) : null;
              await callback();
            },
          ),
        ],
      );
    },
  );
}
