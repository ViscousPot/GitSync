import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showDialog(
  BuildContext context,
  List<GitManagerRs.Commit> selectedCommits,
  String initialMessage,
  Future<void> Function(String squashMessage) callback,
) {
  bool loading = false;
  final messageController = TextEditingController(text: initialMessage);
  final hasPushed = selectedCommits.any((c) => !c.unpushed);

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final canSubmit = messageController.text.trim().isNotEmpty;
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.squashCommits, style: uiDialogTitleStyle(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sprintf(context.t.squashCommitsMsg, [selectedCommits.length]),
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
                AiWandField(
                  multiline: true,
                  onPressed: () async {
                    final buffer = StringBuffer();
                    for (final commit in selectedCommits) {
                      final shortSha = commit.reference.substring(0, 7);
                      buffer.writeln('$shortSha (+${commit.additions}/-${commit.deletions}): ${commit.commitMessage}');
                      final diff = await GitManager.getCommitDiff(commit.reference, '${commit.reference}^');
                      if (diff != null) {
                        buffer.writeln('Files: ${diff.diffParts.keys.join(", ")}');
                        buffer.write(formatDiffParts(diff.diffParts, maxChars: 2000));
                      }
                      buffer.writeln();
                      if (buffer.length > 4000) break;
                    }
                    final result = await aiComplete(
                      systemPrompt:
                          "Combine these commits into a single squash commit message. Use conventional commit format. Output only the message, nothing else.",
                      userPrompt: buffer.toString(),
                    );
                    if (result != null) {
                      messageController.text = result.trim();
                      setState(() {});
                    }
                  },
                  child: TextField(
                    contextMenuBuilder: globalContextMenuBuilder,
                    controller: messageController,
                    maxLines: 5,
                    minLines: 3,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textMD),
                    decoration: InputDecoration(
                      fillColor: context.colours.secondaryDark,
                      filled: true,
                      border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
                      isCollapsed: true,
                      label: Text(
                        context.t.squashCommitMessage.toUpperCase(),
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      contentPadding: EdgeInsets.only(left: spaceMD, right: spaceXL, top: spaceSM, bottom: spaceSM),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(height: spaceSM),
                Text(
                  context.t.squashCommitsWarning,
                  style: TextStyle(
                    color: hasPushed ? context.colours.tertiaryNegative : context.colours.tertiaryWarning,
                    fontWeight: FontWeight.bold,
                    fontSize: textSM,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.squash,
              icon: FontAwesomeIcons.layerGroup,
              colour: canSubmit ? context.colours.primaryPositive : context.colours.tertiaryDark,
              textColour: canSubmit ? context.colours.primaryDark : context.colours.tertiaryLight,
              loading: loading,
              onPressed: () async {
                if (!canSubmit) return;
                setState(() => loading = true);
                await callback(messageController.text.trim());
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
