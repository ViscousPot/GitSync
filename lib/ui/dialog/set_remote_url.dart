import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as mat;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<String?> showDialog(BuildContext context, {required String remoteName, required String initialUrl}) {
  final urlController = TextEditingController(text: initialUrl);

  return mat.showDialog<String>(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final canSave = urlController.text.trim().isNotEmpty && urlController.text.trim() != initialUrl;
        return BaseAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.editRemoteUrl, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(sprintf(context.t.setRemoteUrlDescription, [remoteName]), style: uiDialogBodyStyle(context)),
                SizedBox(height: spaceMD),
                uiDialogTextField(
                  context,
                  controller: urlController,
                  label: context.t.remoteUrl,
                  hint: context.t.remoteUrlHint,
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
              context.t.save,
              icon: FontAwesomeIcons.check,
              colour: canSave ? context.colours.tertiaryInfo : context.colours.tertiaryDark,
              textColour: canSave ? context.colours.tertiaryDark : context.colours.tertiaryLight,
              onPressed: () {
                if (!canSave) return;
                Navigator.of(context).pop(urlController.text.trim());
              },
            ),
          ],
        );
      },
    ),
  );
}
