import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showDialog(BuildContext context, String issueUrl, {String? title, String? message}) {
  return mat.showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(title ?? context.t.issueReportSuccessTitle, style: uiDialogTitleStyle(context)),
      ),
      content: SingleChildScrollView(
        child: Text(message ?? context.t.issueReportSuccessMsg, style: uiDialogBodyStyle(context)),
      ),
      actions: [
        uiDialogActionButton(
          context,
          context.t.trackIssue,
          icon: FontAwesomeIcons.squareArrowUpRight,
          colour: context.colours.primaryPositive,
          textColour: context.colours.primaryDark,
          onPressed: () async {
            Navigator.of(context).pop();
            await launchUrl(Uri.parse(issueUrl));
          },
        ),
      ],
    ),
  );
}
