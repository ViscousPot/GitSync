import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UiPill extends StatelessWidget {
  const UiPill(this.text, {super.key, this.icon, this.color, this.textColor});

  final String text;
  final FaIconData? icon;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS + 1),
    decoration: BoxDecoration(color: color ?? context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          FaIcon(icon!, size: textXXS, color: textColor ?? context.colours.secondaryLight),
          SizedBox(width: spaceXXXS),
        ],
        Text(
          text.toUpperCase(),
          style: TextStyle(color: textColor ?? context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );
}
