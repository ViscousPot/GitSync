import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, Future<void> Function() successCallback, Future<void> Function() callback) {
  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(context.t.authorDetailsPromptTitle, style: uiDialogTitleStyle(context)),
      ),
      content: SingleChildScrollView(
        child: Text(context.t.authorDetailsPromptMessage, style: uiDialogBodyStyle(context)),
      ),
      actions: [
        uiDialogActionButton(
          context,
          context.t.dismiss,
          onPressed: () async {
            Navigator.of(context).maybePop();
            await callback();
          },
        ),
        uiDialogActionButton(
          context,
          context.t.goToSettings,
          icon: FontAwesomeIcons.gear,
          colour: context.colours.primaryPositive,
          textColour: context.colours.primaryDark,
          onPressed: () async {
            Navigator.of(context).maybePop();
            await successCallback();
          },
        ),
      ],
    ),
  );
}
