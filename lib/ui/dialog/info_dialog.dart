import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext context, String title, String info, [Widget? extra]) {
  return mat.showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) => UiAlertDialog(
      title: Row(
        children: [
          FaIcon(FontAwesomeIcons.circleInfo, color: context.colours.tertiaryInfo, size: textMD),
          SizedBox(width: spaceXS),
          Expanded(child: Text(title, style: uiDialogTitleStyle(context))),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(info, style: uiDialogBodyStyle(context)),
            extra ?? SizedBox.shrink(),
          ],
        ),
      ),
    ),
  );
}
