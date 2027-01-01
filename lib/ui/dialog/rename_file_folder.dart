import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(BuildContext context, String originalName, bool fileDir, Function(String text) callback) {
  final textController = TextEditingController(text: originalName)
    ..selection = TextSelection(baseOffset: 0, extentOffset: originalName.length);
  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final value = textController.text.trim();
        final canSave = value.isNotEmpty && value != originalName;
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(
              sprintf(context.t.renameFileDir, [fileDir ? context.t.folder : context.t.file]),
              style: uiDialogTitleStyle(context),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                uiDialogTextField(
                  context,
                  controller: textController,
                  label: fileDir ? context.t.dirName : context.t.fileName,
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
              context.t.rename,
              icon: FontAwesomeIcons.penToSquare,
              colour: canSave ? context.colours.tertiaryInfo : context.colours.tertiaryDark,
              textColour: canSave ? context.colours.primaryDark : context.colours.tertiaryLight,
              onPressed: () {
                if (!canSave) return;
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
