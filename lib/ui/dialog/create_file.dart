import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, Function(String text) callback) {
  final textController = TextEditingController();
  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final value = textController.text.trim();
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.createAFile, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                uiDialogTextField(
                  context,
                  controller: textController,
                  label: context.t.fileName,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.create,
              icon: FontAwesomeIcons.plus,
              colour: value.isNotEmpty ? context.colours.primaryPositive : context.colours.tertiaryDark,
              textColour: value.isNotEmpty ? context.colours.primaryDark : context.colours.tertiaryLight,
              onPressed: () {
                if (value.isEmpty) return;
                Navigator.of(context).pop();
                callback(value);
              },
            ),
          ],
        );
      },
    ),
  );
}
