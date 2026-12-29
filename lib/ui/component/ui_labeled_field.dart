import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';

TextStyle uiTinyLabelStyle(BuildContext context) => TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900);

class UiLabeledField extends StatelessWidget {
  const UiLabeledField({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
    this.leading,
    this.valueColor,
    this.color,
    this.onTap,
    this.ellipsizeStart = false,
    this.border,
    this.borderRadius,
  });

  final String label;
  final String value;
  final Widget? trailing;
  final Widget? leading;
  final Color? valueColor;
  final Color? color;
  final VoidCallback? onTap;
  final bool ellipsizeStart;
  final BorderSide? border;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final valueStyle = TextStyle(color: valueColor ?? context.colours.primaryLight, fontSize: textMD);
    final content = Padding(
      padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXS, bottom: spaceXS),
      child: Row(
        children: [
          if (leading != null) ...[leading!, SizedBox(width: spaceSM)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: uiTinyLabelStyle(context)),
                SizedBox(height: spaceXXXXS),
                if (ellipsizeStart)
                  ExtendedText(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    overflowWidget: TextOverflowWidget(
                      position: TextOverflowPosition.start,
                      child: Text('…', style: valueStyle.copyWith(color: context.colours.tertiaryLight)),
                    ),
                    style: valueStyle,
                  )
                else
                  Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: valueStyle),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
    final shape = RoundedRectangleBorder(borderRadius: borderRadius ?? BorderRadius.all(cornerRadiusMD), side: border ?? BorderSide.none);
    if (onTap == null) {
      return Container(
        decoration: ShapeDecoration(color: color ?? context.colours.secondaryDark, shape: shape),
        child: content,
      );
    }
    return Material(
      color: color ?? context.colours.secondaryDark,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
