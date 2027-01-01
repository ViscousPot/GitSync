import 'package:GitSync/api/issue_duplicate_finder.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> showDialog(BuildContext context, DuplicateIssue duplicate) async {
  final proceed = await mat.showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(context.t.issueDuplicateTitle, style: uiDialogTitleStyle(context)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t.issueDuplicateMsg, style: uiDialogBodyStyle(context)),
            SizedBox(height: spaceMD),
            Text(
              '#${duplicate.number}',
              style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
            ),
            Text(
              duplicate.title,
              style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
            ),
          ],
        ),
      ),
      actions: [
        uiDialogActionButton(
          context,
          context.t.viewIssue,
          icon: FontAwesomeIcons.squareArrowUpRight,
          onPressed: () async {
            Navigator.of(context).pop(false);
            await launchUrl(Uri.parse(duplicate.htmlUrl));
          },
        ),
        uiDialogActionButton(
          context,
          context.t.sendMessage,
          icon: FontAwesomeIcons.solidPaperPlane,
          colour: context.colours.primaryPositive,
          textColour: context.colours.primaryDark,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );

  return proceed ?? false;
}
