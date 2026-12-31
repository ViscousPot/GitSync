import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UiModeToggle extends StatelessWidget {
  const UiModeToggle({super.key, required this.clientModeEnabled, required this.onChanged});

  final bool clientModeEnabled;
  final ValueChanged<bool> onChanged;

  Widget _portraitSegment(
    BuildContext context, {
    required String title,
    required String description,
    required FaIconData icon,
    required bool selected,
    required VoidCallback onPressed,
    required BorderRadius borderRadius,
    bool iconAtEnd = false,
  }) => TextButton.icon(
    onPressed: onPressed,
    iconAlignment: iconAtEnd ? IconAlignment.end : IconAlignment.start,
    style: ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 44)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceMD)),
      backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryInfo : context.colours.tertiaryDark),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: selected ? BorderSide.none : BorderSide(width: 3, color: context.colours.tertiaryInfo),
        ),
      ),
    ),
    icon: FaIcon(icon, color: selected ? context.colours.primaryDark : context.colours.primaryLight, size: textMD),
    label: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? context.colours.primaryDark : context.colours.primaryLight,
              fontSize: textMD,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spaceXXXXS),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? context.colours.primaryDark : context.colours.primaryLight,
              fontSize: textXS,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _landscapeSegment(
    BuildContext context, {
    required String title,
    required String description,
    required FaIconData icon,
    required bool selected,
    required VoidCallback onPressed,
    required BorderRadius borderRadius,
    bool iconAtEnd = false,
  }) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? context.colours.primaryDark : context.colours.primaryLight,
            fontSize: textMD,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: spaceXXXXS),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? context.colours.primaryDark : context.colours.primaryLight,
            fontSize: textXS,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
    final iconWidget = FaIcon(icon, color: selected ? context.colours.primaryDark : context.colours.primaryLight, size: textLG);
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, 44)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceMD)),
        backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryInfo : context.colours.tertiaryDark),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: selected ? BorderSide.none : BorderSide(width: 3, color: context.colours.tertiaryInfo),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!iconAtEnd) ...[iconWidget, SizedBox(width: spaceLG + spaceXS), Flexible(child: content)],
          if (iconAtEnd) ...[Flexible(child: content), SizedBox(width: spaceLG + spaceXS), iconWidget],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    Widget segment({required bool client, required VoidCallback onPressed, required BorderRadius borderRadius, required bool iconAtEnd}) {
      final title = client ? context.t.clientMode : context.t.syncMode;
      final description = client ? context.t.clientModeDescription : context.t.syncModeDescription;
      final icon = client ? FontAwesomeIcons.codeCompare : FontAwesomeIcons.arrowsRotate;
      final selected = client ? clientModeEnabled : !clientModeEnabled;
      return landscape
          ? _landscapeSegment(
              context,
              title: title,
              description: description,
              icon: icon,
              selected: selected,
              onPressed: onPressed,
              borderRadius: borderRadius,
              iconAtEnd: iconAtEnd,
            )
          : _portraitSegment(
              context,
              title: title,
              description: description,
              icon: icon,
              selected: selected,
              onPressed: onPressed,
              borderRadius: borderRadius,
              iconAtEnd: iconAtEnd,
            );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: segment(
              client: false,
              onPressed: () => onChanged(false),
              borderRadius: BorderRadius.only(topLeft: cornerRadiusMD, bottomLeft: cornerRadiusMD),
              iconAtEnd: false,
            ),
          ),
          Expanded(
            child: segment(
              client: true,
              onPressed: () => onChanged(true),
              borderRadius: BorderRadius.only(topRight: cornerRadiusMD, bottomRight: cornerRadiusMD),
              iconAtEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}
