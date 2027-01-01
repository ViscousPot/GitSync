import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(BuildContext context, List<String> selectedFiles, Future<void> Function() callback) {
  final message = selectedFiles.length == 1
      ? sprintf(context.t.discardChangesMsg, [selectedFiles[0]])
      : sprintf(context.t.discardChangesMsg, [""]).replaceAll("\"\"?", "\n\n${selectedFiles.map((file) => " $file").join("\n")}");
  bool loading = false;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) => UiAlertDialog(
        title: SizedBox(
          width: uiDialogWidth(context),
          child: Text(context.t.discardChangesTitle, style: uiDialogTitleStyle(context)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(message, style: uiDialogBodyStyle(context)),
              SizedBox(height: spaceMD),
              Text(
                context.t.thisActionCannotBeUndone,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
              ),
            ],
          ),
        ),
        actions: [
          uiDialogActionButton(
            context,
            context.t.cancel,
            enabled: !loading,
            textColour: loading ? context.colours.tertiaryLight : context.colours.primaryLight,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          uiDialogActionButton(
            context,
            context.t.discardChanges,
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
      ),
    ),
  );
}
