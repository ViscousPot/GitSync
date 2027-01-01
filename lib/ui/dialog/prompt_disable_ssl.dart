import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, Future<void> Function() callback) {
  bool loading = false;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) => UiAlertDialog(
        title: SizedBox(
          width: uiDialogWidth(context),
          child: Text(context.t.disableSslPromptTitle, style: uiDialogTitleStyle(context)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.t.disableSslPromptMsg, style: uiDialogBodyStyle(context)),
              SizedBox(height: spaceMD),
              Text(
                context.t.proceedAnyway,
                style: TextStyle(color: context.colours.tertiaryWarning, fontWeight: FontWeight.bold, fontSize: textSM),
              ),
            ],
          ),
        ),
        actions: [
          uiDialogActionButton(context, context.t.cancel),
          uiDialogActionButton(
            context,
            context.t.disableSsl,
            icon: FontAwesomeIcons.unlock,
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
