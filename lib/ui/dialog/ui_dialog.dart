import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

const double uiDialogMaxWidth = 420;

double uiDialogWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return width > uiDialogMaxWidth ? uiDialogMaxWidth : width;
}

TextStyle uiDialogTitleStyle(BuildContext context) => TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold);

TextStyle uiDialogBodyStyle(BuildContext context) => TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textSM);

Widget uiDialogTextField(
  BuildContext context, {
  required TextEditingController controller,
  required String label,
  required String hint,
  bool autofocus = false,
  bool obscure = false,
  ValueChanged<String>? onChanged,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    Text(label.toUpperCase(), style: uiTinyLabelStyle(context)),
    SizedBox(height: spaceXXS),
    TextField(
      contextMenuBuilder: globalContextMenuBuilder,
      controller: controller,
      autofocus: autofocus,
      obscureText: obscure,
      enableSuggestions: !obscure,
      autocorrect: !obscure,
      maxLines: 1,
      onChanged: onChanged,
      style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500),
      cursorColor: context.colours.primaryLight,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD),
        filled: true,
        fillColor: context.colours.secondaryDark,
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
        isCollapsed: true,
        contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
      ),
    ),
  ],
);

Widget uiDialogActionButton(
  BuildContext context,
  String label, {
  FaIconData? icon,
  Color? colour,
  Color? textColour,
  VoidCallback? onPressed,
}) => TextButton.icon(
  onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
  style: ButtonStyle(
    alignment: Alignment.center,
    backgroundColor: WidgetStatePropertyAll(colour ?? Colors.transparent),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
  ),
  icon: icon == null ? null : FaIcon(icon, size: textSM, color: textColour ?? context.colours.primaryLight),
  label: Text(
    label.toUpperCase(),
    style: TextStyle(color: textColour ?? context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
  ),
);

Widget uiWideActionButton(
  BuildContext context,
  String label, {
  FaIconData? icon,
  bool enabled = true,
  bool secondary = false,
  VoidCallback? onPressed,
}) {
  final fg = !enabled ? context.colours.tertiaryLight : (secondary ? context.colours.primaryLight : context.colours.tertiaryDark);
  final bg = !enabled ? context.colours.tertiaryDark : (secondary ? context.colours.tertiaryDark : context.colours.primaryPositive);
  final style = ButtonStyle(
    alignment: Alignment.center,
    backgroundColor: WidgetStatePropertyAll(bg),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
  );
  final child = Text(
    label.toUpperCase(),
    style: TextStyle(color: fg, fontSize: textSM, fontWeight: FontWeight.bold),
  );
  if (icon == null) return SizedBox(width: double.infinity, child: TextButton(onPressed: enabled ? onPressed : null, style: style, child: child));
  return SizedBox(
    width: double.infinity,
    child: TextButton.icon(
      onPressed: enabled ? onPressed : null,
      style: style,
      icon: FaIcon(icon, size: textMD, color: fg),
      label: child,
    ),
  );
}

Widget uiDialogWideActionButton(
  BuildContext context,
  String label, {
  FaIconData? icon,
  VoidCallback? onPressed,
}) {
  final style = ButtonStyle(
    alignment: Alignment.center,
    backgroundColor: WidgetStatePropertyAll(context.colours.primaryPositive),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
  );
  final child = Text(
    label.toUpperCase(),
    style: TextStyle(color: context.colours.primaryDark, fontSize: textSM, fontWeight: FontWeight.bold),
  );
  if (icon == null) return SizedBox(width: double.infinity, child: TextButton(onPressed: onPressed, style: style, child: child));
  return SizedBox(
    width: double.infinity,
    child: TextButton.icon(
      onPressed: onPressed,
      style: style,
      icon: FaIcon(icon, size: textMD, color: context.colours.primaryDark),
      label: child,
    ),
  );
}
