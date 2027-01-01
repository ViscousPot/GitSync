import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(
  BuildContext context,
  List<GitManagerRs.Commit> selectedCommits,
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
            child: Text(context.t.cherryPickCommits, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sprintf(context.t.cherryPickCommitsMsg, [selectedCommits.length]),
                  style: uiDialogBodyStyle(context),
                ),
                SizedBox(height: spaceXS),
                for (final commit in selectedCommits)
                  Padding(
                    padding: EdgeInsets.only(bottom: spaceXXXS),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusXS)),
                          padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
                          child: Text(
                            commit.reference.substring(0, 7).toUpperCase(),
                            style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(width: spaceXS),
                        Expanded(
                          child: Text(
                            commit.commitMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                          ),
                        ),
                      ],
                    ),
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
                  context.t.cherryPickCommitsWarning,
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
