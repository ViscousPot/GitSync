import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, Future<void> Function() callback) {
  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(context.t.submodulesFoundTitle, style: uiDialogTitleStyle(context)),
      ),
      content: SingleChildScrollView(
        child: Text(context.t.submodulesFoundMessage, style: uiDialogBodyStyle(context)),
      ),
      actions: [
        uiDialogActionButton(context, context.t.cancel),
        uiDialogActionButton(
          context,
          context.t.submodulesFoundAction,
          icon: FontAwesomeIcons.folderTree,
          colour: context.colours.primaryPositive,
          textColour: context.colours.primaryDark,
          onPressed: () async {
            await callback();
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
        ),
      ],
    ),
  );
}
