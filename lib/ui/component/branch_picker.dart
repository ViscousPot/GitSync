import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';

Future<String?> showBranchSheet(
  BuildContext context, {
  required String title,
  required List<String> branches,
  String? defaultBranch,
  String? selected,
}) {
  return showUiSheet<String>(
    context,
    builder: (sheetContext) => UiSheetFrame(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final branch in branches)
            OAuthBranchRow(
              branch: branch,
              selected: branch == selected,
              isDefault: branch == defaultBranch,
              onTap: () => Navigator.of(sheetContext).pop(branch),
            ),
        ],
      ),
    ),
  );
}

class OAuthBranchRow extends StatelessWidget {
  const OAuthBranchRow({super.key, required this.branch, required this.selected, required this.isDefault, required this.onTap});

  final String branch;
  final bool selected;
  final bool isDefault;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: spaceXXXS),
    child: TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryDark : context.colours.secondaryDark),
        alignment: Alignment.centerLeft,
        padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      child: Row(
        children: [
          FaIcon(FontAwesomeIcons.codeBranch, size: textMD, color: selected ? context.colours.primaryLight : context.colours.secondaryLight),
          SizedBox(width: spaceSM),
          Expanded(
            child: Text(
              branch,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
            ),
          ),
          if (isDefault) UiPill(context.t.defaultBranch),
        ],
      ),
    ),
  );
}
