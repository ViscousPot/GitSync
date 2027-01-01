import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

class UncommittedFilesPanel extends StatelessWidget {
  const UncommittedFilesPanel({super.key, required this.files, required this.onOpenManualSync, required this.manualSyncEnabled});

  final List<(String, int)> files;
  final VoidCallback onOpenManualSync;
  final bool manualSyncEnabled;

  Widget _fileRow(BuildContext context, (String, int) file) {
    final (icon, colour) = switch (file.$2) {
      2 => (FontAwesomeIcons.solidSquareMinus, context.colours.tertiaryNegative),
      3 => (FontAwesomeIcons.solidSquarePlus, context.colours.tertiaryPositive),
      _ => (FontAwesomeIcons.squarePen, context.colours.tertiaryWarning),
    };

    return Material(
      color: context.colours.primaryDark,
      borderRadius: BorderRadius.all(cornerRadiusSM),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: spaceXS, right: spaceXS, top: spaceXS, bottom: spaceXS),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ExtendedText(
                        file.$1,
                        maxLines: 1,
                        softWrap: false,
                        overflowWidget: TextOverflowWidget(
                          position: TextOverflowPosition.start,
                          child: Text(
                            '…',
                            style: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD),
                          ),
                        ),
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
                      ),
                    ),
                    SizedBox(width: spaceLG),
                    FaIcon(icon, color: colour, size: textMD),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
    ),
    padding: EdgeInsets.only(left: spaceSM, right: spaceSM, top: spaceXS, bottom: spaceXS),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 21,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.t.uncommittedFilesTitle.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
                ),
              ),
              SizedBox(width: spaceXS),
              Text(
                sprintf(context.t.uncommittedFilesCount, [files.length]).toUpperCase(),
                style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        SizedBox(height: spaceXXXS),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: files.length,
            itemBuilder: (context, index) => _fileRow(context, files[index]),
          ),
        ),
        SizedBox(height: spaceSM),
        SizedBox(
          width: double.infinity,
          child: Opacity(
            opacity: manualSyncEnabled ? 1 : 0.5,
            child: TextButton.icon(
              onPressed: manualSyncEnabled ? onOpenManualSync : null,
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
                alignment: Alignment.centerLeft,
                minimumSize: WidgetStatePropertyAll(Size.zero),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
              ),
              icon: FaIcon(
                FontAwesomeIcons.barsStaggered,
                size: textMD,
                color: manualSyncEnabled ? context.colours.tertiaryPositive : context.colours.tertiaryLight,
              ),
              label: Text(
                context.t.openManualSync.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: manualSyncEnabled ? context.colours.primaryLight : context.colours.tertiaryLight,
                  fontSize: textXS,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
