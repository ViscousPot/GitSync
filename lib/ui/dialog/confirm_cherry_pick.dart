import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(
  BuildContext context,
  String commitSha,
  String commitMessage,
  String? currentBranch,
  List<String> branchNames,
  Future<void> Function(String targetBranch) callback,
) {
  bool loading = false;
  String? selectedBranch = currentBranch;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final canSubmit = selectedBranch != null;
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.cherryPickCommit, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RichText(
                  text: TextSpan(
                    style: uiDialogBodyStyle(context),
                    children: [
                      TextSpan(text: "${context.t.cherryPickCommitMsg} "),
                      TextSpan(
                        text: "[${commitSha.substring(0, 7).toUpperCase()}]",
                        style: TextStyle(color: context.colours.tertiaryInfo),
                      ),
                      TextSpan(text: "."),
                    ],
                  ),
                ),
                SizedBox(height: spaceXS),
                Text(
                  commitMessage,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                ),
                SizedBox(height: spaceMD),
                uiDialogBranchSelector(
                  context,
                  label: context.t.cherryPickTargetBranch,
                  value: selectedBranch,
                  branches: branchNames,
                  onSelected: (branch) => setState(() => selectedBranch = branch),
                ),
                SizedBox(height: spaceSM),
                Text(
                  context.t.cherryPickCommitWarning,
                  style: TextStyle(color: context.colours.tertiaryWarning, fontWeight: FontWeight.bold, fontSize: textSM),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.cherryPick,
              icon: FontAwesomeIcons.codeBranch,
              colour: canSubmit ? context.colours.primaryPositive : context.colours.tertiaryDark,
              textColour: canSubmit ? context.colours.primaryDark : context.colours.tertiaryLight,
              loading: loading,
              onPressed: () async {
                if (!canSubmit) return;
                setState(() => loading = true);
                await callback(selectedBranch!);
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
