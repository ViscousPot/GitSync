import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as mat;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<(String, String)?> showDialog(BuildContext context, {String? oauthProviderName, Future<void> Function()? onCreateRemote}) {
  final nameController = TextEditingController();
  final urlController = TextEditingController();

  return mat.showDialog<(String, String)>(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final canAdd = nameController.text.trim().isNotEmpty && urlController.text.trim().isNotEmpty;
        return BaseAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.addRemote, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.t.addRemoteDescription, style: uiDialogBodyStyle(context)),
                SizedBox(height: spaceMD),
                if (oauthProviderName != null && onCreateRemote != null) ...[
                  uiDialogWideActionButton(
                    context,
                    sprintf(context.t.createOnProvider, [oauthProviderName.toUpperCase()]),
                    icon: FontAwesomeIcons.plus,
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await onCreateRemote();
                    },
                  ),
                  SizedBox(height: spaceMD),
                  Row(
                    children: [
                      Expanded(child: Container(height: 1, color: context.colours.tertiaryDark)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: spaceSM),
                        child: Text(
                          context.t.orEnterManually.toUpperCase(),
                          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(child: Container(height: 1, color: context.colours.tertiaryDark)),
                    ],
                  ),
                  SizedBox(height: spaceMD),
                ],
                uiDialogTextField(
                  context,
                  controller: nameController,
                  label: context.t.remoteName,
                  hint: context.t.remoteNameHint,
                  onChanged: (_) => setState(() {}),
                ),
                SizedBox(height: spaceSM),
                uiDialogTextField(
                  context,
                  controller: urlController,
                  label: context.t.remoteUrl,
                  hint: context.t.remoteUrlHint,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.add,
              icon: FontAwesomeIcons.plus,
              colour: canAdd ? context.colours.primaryPositive : context.colours.tertiaryDark,
              textColour: canAdd ? context.colours.tertiaryDark : context.colours.tertiaryLight,
              onPressed: () {
                if (!canAdd) return;
                Navigator.of(context).pop((nameController.text.trim(), urlController.text.trim()));
              },
            ),
          ],
        );
      },
    ),
  );
}
