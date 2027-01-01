import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, String commitSha, String commitMessage, Future<void> Function() callback) {
  bool loading = false;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) => UiAlertDialog(
        title: SizedBox(
          width: uiDialogWidth(context),
          child: Text(context.t.checkoutCommit, style: uiDialogTitleStyle(context)),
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
                    TextSpan(text: "${context.t.checkoutCommitMsg} "),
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
              SizedBox(height: spaceSM),
              Text(
                context.t.checkoutCommitDetachedWarning,
                style: TextStyle(color: context.colours.tertiaryWarning, fontWeight: FontWeight.bold, fontSize: textSM),
              ),
              SizedBox(height: spaceXS),
              Text(
                context.t.unsavedChangesMayBeLost,
                style: TextStyle(color: context.colours.tertiaryNegative, fontWeight: FontWeight.bold, fontSize: textSM),
              ),
            ],
          ),
        ),
        actions: [
          uiDialogActionButton(context, context.t.cancel),
          uiDialogActionButton(
            context,
            context.t.checkout,
            icon: FontAwesomeIcons.check,
            colour: context.colours.primaryPositive,
            textColour: context.colours.primaryDark,
            loading: loading,
            onPressed: () async {
              setState(() => loading = true);
              await callback();
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    ),
  );
}
