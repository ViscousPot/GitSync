import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as mat;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<String?> showDialog(BuildContext context, {required String currentName, List<String> existingNames = const []}) {
  final nameController = TextEditingController(text: currentName)
    ..selection = TextSelection(baseOffset: 0, extentOffset: currentName.length);

  return mat.showDialog<String>(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final value = nameController.text.trim();
        final duplicate = existingNames.contains(value);
        final canSave = value.isNotEmpty && value != currentName && !duplicate;
        return BaseAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.renameRemote, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(sprintf(context.t.renameRemoteDescription, [currentName]), style: uiDialogBodyStyle(context)),
                SizedBox(height: spaceMD),
                uiDialogTextField(
                  context,
                  controller: nameController,
                  label: context.t.remoteName,
                  hint: context.t.defaultRemote,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                ),
                if (duplicate) ...[
                  SizedBox(height: spaceXS),
                  Text(
                    sprintf(context.t.remoteNameExists, [value]),
                    style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textXS, fontWeight: FontWeight.bold),
                  ),
                ],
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
              textColour: canSave ? context.colours.tertiaryDark : context.colours.tertiaryLight,
              onPressed: () {
                if (!canSave) return;
                Navigator.of(context).pop(value);
              },
            ),
          ],
        );
      },
    ),
  );
}
