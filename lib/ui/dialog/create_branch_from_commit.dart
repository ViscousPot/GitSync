import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(BuildContext context, String commitSha, Future<void> Function(String branchName) callback) async {
  final textController = TextEditingController();

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final value = textController.text.trim();
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.createBranchFromCommit, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sprintf(context.t.createBranchFromCommitMsg, [commitSha.substring(0, 7).toUpperCase()]),
                  style: uiDialogBodyStyle(context),
                ),
                SizedBox(height: spaceMD),
                uiDialogTextField(
                  context,
                  controller: textController,
                  label: context.t.createBranchName,
                  hint: context.t.createBranchHint,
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
              onPressed: () async {
                if (value.isEmpty) return;
                Navigator.of(context).pop();
                await callback(value);
              },
            ),
          ],
        );
      },
    ),
  );
}
