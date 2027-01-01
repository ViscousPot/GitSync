import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(
  BuildContext context,
  String? branchName,
  List<String>? branchNames,
  Future<void> Function(String branchName, String basedOn) callback,
) async {
  final textController = TextEditingController();
  final branches = branchNames ?? const [];
  String? basedOnBranchName = branchName;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final value = textController.text.trim();
        final duplicate = branches.contains(value);
        final canSave = value.isNotEmpty && !duplicate && basedOnBranchName != null;
        return BaseAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.newBranch, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sprintf(context.t.createBranchBasedOnMsg, [basedOnBranchName ?? context.t.detachedHead]),
                  style: uiDialogBodyStyle(context),
                ),
                SizedBox(height: spaceMD),
                uiDialogTextField(
                  context,
                  controller: textController,
                  label: context.t.createBranchName,
                  hint: context.t.createBranchHint,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                ),
                if (duplicate) ...[
                  SizedBox(height: spaceXS),
                  Text(
                    sprintf(context.t.branchNameExists, [value]),
                    style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textXS, fontWeight: FontWeight.bold),
                  ),
                ],
                SizedBox(height: spaceMD),
                Text(context.t.createBranchBasedOn.toUpperCase(), style: uiTinyLabelStyle(context)),
                SizedBox(height: spaceXXS),
                PopupMenuButton<String>(
                  enabled: branches.isNotEmpty,
                  color: context.colours.secondaryDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
                  onSelected: (branch) => setState(() => basedOnBranchName = branch),
                  itemBuilder: (context) => [
                    for (final branch in branches)
                      PopupMenuItem(
                        value: branch,
                        child: Text(
                          branch,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
                    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            basedOnBranchName ?? context.t.detachedHead,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: basedOnBranchName == null ? context.colours.secondaryLight : context.colours.primaryLight,
                              fontSize: textSM,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        FaIcon(FontAwesomeIcons.caretDown, size: textSM, color: context.colours.secondaryLight),
                      ],
                    ),
                  ),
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
              colour: canSave ? context.colours.primaryPositive : context.colours.tertiaryDark,
              textColour: canSave ? context.colours.primaryDark : context.colours.tertiaryLight,
              onPressed: () async {
                if (!canSave) return;
                Navigator.of(context).pop();
                await callback(value, basedOnBranchName!);
              },
            ),
          ],
        );
      },
    ),
  );
}
