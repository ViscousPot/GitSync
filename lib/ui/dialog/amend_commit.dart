import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(
  BuildContext context,
  String commitSha,
  String commitMessage,
  String originalAuthorName,
  String originalAuthorEmail,
  Future<void> Function(String newMessage, String? newAuthorName, String? newAuthorEmail) callback,
) {
  bool loading = false;
  final controller = TextEditingController(text: commitMessage);
  final nameController = TextEditingController(text: originalAuthorName);
  final emailController = TextEditingController(text: originalAuthorEmail);

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        final canSubmit = controller.text.trim().isNotEmpty;
        return UiAlertDialog(
          title: SizedBox(
            width: uiDialogWidth(context),
            child: Text(context.t.amendCommit, style: uiDialogTitleStyle(context)),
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
                      TextSpan(text: "${context.t.amendCommitMsg} "),
                      TextSpan(
                        text: "[${commitSha.substring(0, 7).toUpperCase()}]",
                        style: TextStyle(color: context.colours.tertiaryInfo),
                      ),
                      TextSpan(text: "."),
                    ],
                  ),
                ),
                SizedBox(height: spaceMD),
                uiDialogTextField(
                  context,
                  controller: nameController,
                  label: context.t.authorNameLabel,
                ),
                SizedBox(height: spaceSM),
                uiDialogTextField(
                  context,
                  controller: emailController,
                  label: context.t.authorEmailLabel,
                ),
                SizedBox(height: spaceSM),
                AiWandField(
                  multiline: true,
                  onPressed: () async {
                    final diff = await GitManager.getCommitDiff(commitSha, '$commitSha^');
                    final diffText = diff != null ? formatDiffParts(diff.diffParts) : '';
                    final prompt =
                        "Commit ${commitSha.substring(0, 7)}:\n"
                        "Current message: ${controller.text}\n\n"
                        "Changes (+${diff?.insertions ?? 0}/-${diff?.deletions ?? 0}):\n$diffText";
                    final result = await aiComplete(
                      systemPrompt:
                          "Improve this git commit message based on the actual changes. Use conventional commit format. Output only the improved message, nothing else.",
                      userPrompt: prompt,
                    );
                    if (result != null) {
                      controller.text = result.trim();
                      setState(() {});
                    }
                  },
                  child: TextField(
                    contextMenuBuilder: globalContextMenuBuilder,
                    controller: controller,
                    maxLines: 4,
                    minLines: 3,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textMD),
                    decoration: InputDecoration(
                      fillColor: context.colours.secondaryDark,
                      filled: true,
                      border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
                      isCollapsed: true,
                      label: Text(
                        context.t.commitMessage.toUpperCase(),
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
                  context.t.amendCommitWarning,
                  style: TextStyle(color: context.colours.tertiaryWarning, fontWeight: FontWeight.bold, fontSize: textSM),
                ),
              ],
            ),
          ),
          actions: [
            uiDialogActionButton(context, context.t.cancel),
            uiDialogActionButton(
              context,
              context.t.amend,
              icon: FontAwesomeIcons.penToSquare,
              colour: canSubmit ? context.colours.primaryPositive : context.colours.tertiaryDark,
              textColour: canSubmit ? context.colours.primaryDark : context.colours.tertiaryLight,
              loading: loading,
              onPressed: () async {
                if (!canSubmit) return;
                final newName = nameController.text.trim();
                final newEmail = emailController.text.trim();
                setState(() => loading = true);
                await callback(controller.text.trim(), newName.isNotEmpty ? newName : null, newEmail.isNotEmpty ? newEmail : null);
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
