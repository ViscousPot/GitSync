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
  String? hint,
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

Widget uiDialogBranchSelector(
  BuildContext context, {
  required String label,
  required String? value,
  required List<String> branches,
  required ValueChanged<String> onSelected,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    Text(label.toUpperCase(), style: uiTinyLabelStyle(context)),
    SizedBox(height: spaceXXS),
    PopupMenuButton<String>(
      enabled: branches.isNotEmpty,
      color: context.colours.secondaryDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final branch in branches)
          PopupMenuItem(
            value: branch,
            child: Text(
              branch,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
            ),
          ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? context.t.detachedHead,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: value == null ? context.colours.secondaryLight : context.colours.primaryLight,
                  fontSize: textSM,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            FaIcon(FontAwesomeIcons.caretDown, size: textSM, color: context.colours.secondaryLight),
          ],
        ),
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
  bool enabled = true,
  bool loading = false,
  VoidCallback? onPressed,
}) {
  final foreground = textColour ?? context.colours.primaryLight;
  return TextButton.icon(
    onPressed: (!enabled || loading) ? null : (onPressed ?? () => Navigator.of(context).maybePop()),
    style: ButtonStyle(
      alignment: Alignment.center,
      backgroundColor: WidgetStatePropertyAll(colour ?? Colors.transparent),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
    ),
    icon: loading
        ? SizedBox(
            width: textSM,
            height: textSM,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : (icon == null ? null : FaIcon(icon, size: textSM, color: foreground)),
    label: Text(
      label.toUpperCase(),
      style: TextStyle(color: foreground, fontSize: textSM, fontWeight: FontWeight.bold),
    ),
  );
}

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

class UiAlertDialog extends StatelessWidget {
  const UiAlertDialog({super.key, required this.title, required this.content, this.actions = const [], this.backgroundColor});

  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: backgroundColor ?? context.colours.primaryDark,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.all(spaceLG),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: uiDialogMaxWidth),
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(left: spaceLG, right: spaceLG, top: spaceLG, bottom: actions.isEmpty ? spaceLG : spaceSM),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title,
                SizedBox(height: spaceSM),
                content,
                if (actions.isNotEmpty) ...[
                  SizedBox(height: spaceMD),
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: spaceXS,
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowDirection: VerticalDirection.down,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
