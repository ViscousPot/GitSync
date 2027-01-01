import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/base_alert_dialog.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, String branchName, Future<void> Function() callback) {
  bool loading = false;

  return mat.showDialog(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) => BaseAlertDialog(
        title: SizedBox(
          width: uiDialogWidth(context),
          child: Text(context.t.confirmBranchCheckoutTitle, style: uiDialogTitleStyle(context)),
        ),
        content: SizedBox(
          width: uiDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RichText(
                text: TextSpan(
                  style: uiDialogBodyStyle(context),
                  children: [
                    TextSpan(text: context.t.confirmBranchCheckoutMsgPart1),
                    TextSpan(
                      text: "[$branchName]",
                      style: TextStyle(color: context.colours.tertiaryInfo),
                    ),
                    TextSpan(text: context.t.confirmBranchCheckoutMsgPart2),
                  ],
                ),
              ),
              SizedBox(height: spaceSM),
              Text(
                context.t.unsavedChangesMayBeLost,
                style: TextStyle(color: context.colours.tertiaryNegative, fontWeight: FontWeight.bold, fontSize: textSM),
              ),
            ],
          ),
        ),
        actions: [
          uiDialogActionButton(context, context.t.cancel),
          TextButton.icon(
            onPressed: loading
                ? null
                : () async {
                    setState(() => loading = true);
                    await callback();
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  },
            style: ButtonStyle(
              alignment: Alignment.center,
              backgroundColor: WidgetStatePropertyAll(loading ? context.colours.tertiaryDark : context.colours.primaryPositive),
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
              shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
            ),
            icon: loading
                ? SizedBox(
                    height: textSM,
                    width: textSM,
                    child: CircularProgressIndicator(strokeWidth: 2, color: context.colours.primaryDark),
                  )
                : FaIcon(FontAwesomeIcons.check, size: textSM, color: context.colours.primaryDark),
            label: Text(
              context.t.checkout.toUpperCase(),
              style: TextStyle(
                color: loading ? context.colours.tertiaryLight : context.colours.primaryDark,
                fontSize: textSM,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
