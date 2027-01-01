import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

import 'confirm_remove_container.dart' as ConfirmRemoveContainer;

Future<void> showDialog(BuildContext context, Function(bool deleteContents) callback) async {
  final containerName = await repoManager.getRepoName(await repoManager.getInt(StorageKey.repoman_repoIndex));
  bool deleteContents = false;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) => UiAlertDialog(
        title: SizedBox(
          width: uiDialogWidth(context),
          child: Text(context.t.confirmRepositoryDelete, style: uiDialogTitleStyle(context)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(sprintf(context.t.confirmRepositoryDeleteMsg, [containerName]), style: uiDialogBodyStyle(context)),
              SizedBox(height: spaceSM),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => deleteContents = !deleteContents),
                child: Row(
                  children: [
                    FaIcon(
                      deleteContents ? FontAwesomeIcons.solidSquareCheck : FontAwesomeIcons.squareCheck,
                      color: context.colours.primaryPositive,
                      size: textLG,
                    ),
                    SizedBox(width: spaceSM),
                    Expanded(
                      child: Text(
                        context.t.deleteRepoDirectoryCheckbox,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spaceSM),
              Text(
                context.t.thisActionCannotBeUndone,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
              ),
            ],
          ),
        ),
        actions: [
          uiDialogActionButton(context, context.t.cancel),
          uiDialogActionButton(
            context,
            context.t.confirm,
            icon: FontAwesomeIcons.trashCan,
            colour: context.colours.secondaryNegative,
            textColour: context.colours.primaryLight,
            onPressed: () async {
              if (deleteContents) {
                var confirmed = false;
                await ConfirmRemoveContainer.showDialog(context, containerName, () async {
                  confirmed = true;
                });
                if (!context.mounted || !confirmed) return;
                await callback(true);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                return;
              }
              await callback(false);
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    ),
  );
}
