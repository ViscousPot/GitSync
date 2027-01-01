import 'dart:io';

import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(BuildContext context, List<String> selectedPaths, Future<void> Function() callback) {
  final oldPath = selectedPaths[0];
  final entity = FileSystemEntity.typeSync(oldPath);
  if (entity == FileSystemEntityType.notFound) {
    throw Exception('Path does not exist.');
  }
  String text = sprintf(context.t.confirmFileDirDeleteMsg, [
    entity == FileSystemEntityType.directory ? context.t.directory.toLowerCase() : context.t.file.toLowerCase(),
    p.basename(oldPath),
    sprintf(selectedPaths.length > 1 ? context.t.deleteMultipleSuffix : context.t.deleteSingularSuffix, [selectedPaths.length - 1]),
  ]);

  bool loading = false;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.confirmFileDirDeleteTitle, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(text, style: uiDialogBodyStyle(context)),
                SizedBox(height: spaceMD),
                Text(
                  context.t.thisActionCannotBeUndone,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.delete,
              icon: FontAwesomeIcons.trashCan,
              colour: context.colours.secondaryNegative,
              textColour: context.colours.primaryLight,
              loading: loading,
              onPressed: () async {
                setState(() => loading = true);
                await callback();
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    ),
  );
}
