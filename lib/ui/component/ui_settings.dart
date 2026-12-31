import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UiSectionLabel extends StatelessWidget {
  const UiSectionLabel(this.text, {super.key, this.trailing, this.color});

  final String text;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: spaceSM, right: spaceSM, top: spaceMD, bottom: spaceXS),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: TextStyle(color: color ?? context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class UiSettingsRow extends StatelessWidget {
  const UiSettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.status,
    this.statusColor,
    this.statusTextColor,
    this.iconColour,
    this.backgroundColor,
    this.foregroundColor,
    this.onTap,
    this.trailing,
  });

  final FaIconData icon;
  final String title;
  final String? subtitle;
  final String? status;
  final Color? statusColor;
  final Color? statusTextColor;
  final Color? iconColour;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: spaceXXXS),
    child: TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(backgroundColor ?? context.colours.secondaryDark),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: textXL,
            child: FaIcon(icon, size: textLG, color: iconColour ?? foregroundColor ?? context.colours.primaryLight),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(color: foregroundColor ?? context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: foregroundColor?.withAlpha(200) ?? context.colours.secondaryLight, fontSize: textXS),
                  ),
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else ...[
            if (status != null) UiPill(status!, color: statusColor, textColor: statusTextColor),
            SizedBox(width: spaceXS),
            FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: foregroundColor ?? context.colours.tertiaryLight),
          ],
        ],
      ),
    ),
  );
}

class UiSettingsSwitch extends StatelessWidget {
  const UiSettingsSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 40,
        height: 24,
        child: AnimatedContainer(
          duration: animFast,
          padding: EdgeInsets.all(spaceXXXXS),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value ? context.colours.secondaryPositive : context.colours.tertiaryLight,
            borderRadius: BorderRadius.all(cornerRadiusMax),
          ),
          child: AnimatedContainer(
            duration: animFast,
            width: 18,
            height: 18,
            decoration: BoxDecoration(color: value ? context.colours.primaryPositive : context.colours.tertiaryDark, shape: BoxShape.circle),
          ),
        ),
      ),
    ),
  );
}

class UiSettingsTextField extends StatefulWidget {
  const UiSettingsTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.helper,
    this.obscure = false,
    this.monospace = false,
    this.minLines = 1,
    this.maxLines = 1,
    this.enabled = true,
    this.autofocus = false,
    this.headerAction,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? helper;
  final bool obscure;
  final bool monospace;
  final int minLines;
  final int maxLines;
  final bool enabled;
  final bool autofocus;
  final Widget? headerAction;
  final ValueChanged<String>? onChanged;

  @override
  State<UiSettingsTextField> createState() => _UiSettingsTextFieldState();
}

class _UiSettingsTextFieldState extends State<UiSettingsTextField> {
  late final FocusNode _focusNode = FocusNode()..addListener(_onFocusChanged);

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;
    final borderColor = focused ? context.colours.tertiaryInfo : Colors.transparent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
            if (widget.headerAction != null) widget.headerAction!,
          ],
        ),
        if (widget.helper != null) ...[
          SizedBox(height: spaceXXXXS),
          Text(
            widget.helper!,
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
          ),
        ],
        SizedBox(height: spaceXXS),
        Container(
          padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: widget.maxLines > 1 ? spaceSM : 0),
          decoration: BoxDecoration(
            color: context.colours.secondaryDark,
            borderRadius: BorderRadius.all(cornerRadiusMD),
            border: Border.all(color: borderColor, width: focused ? 1.5 : 1),
          ),
          child: TextField(
            contextMenuBuilder: globalContextMenuBuilder,
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            obscureText: widget.obscure,
            enableSuggestions: !widget.obscure,
            autocorrect: !widget.obscure,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            onChanged: widget.onChanged,
            style: TextStyle(
              color: widget.enabled ? context.colours.primaryLight : context.colours.tertiaryLight,
              fontSize: textSM,
              fontWeight: FontWeight.w500,
              fontFamily: widget.monospace ? 'monospace' : null,
              height: widget.maxLines > 1 ? 1.4 : null,
            ),
            cursorColor: context.colours.primaryLight,
            decoration: InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              hintText: widget.hint,
              hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontFamily: widget.monospace ? 'monospace' : null),
              contentPadding: EdgeInsets.symmetric(vertical: widget.maxLines > 1 ? 0 : spaceSM),
            ),
          ),
        ),
      ],
    );
  }
}

Widget uiSheetActionButton(BuildContext context, String label, {bool primary = false, bool enabled = true, VoidCallback? onPressed}) => TextButton(
  onPressed: enabled ? onPressed : null,
  style: ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(
      primary ? (enabled ? context.colours.primaryPositive : context.colours.tertiaryDark) : Colors.transparent,
    ),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
  ),
  child: Text(
    label.toUpperCase(),
    style: TextStyle(
      color: !enabled ? context.colours.tertiaryLight : (primary ? context.colours.primaryDark : context.colours.primaryLight),
      fontSize: textSM,
      fontWeight: FontWeight.bold,
    ),
  ),
);

Widget uiSheetActions(BuildContext context, {required bool enabled, required VoidCallback onSave, String? saveLabel}) => Row(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    uiSheetActionButton(context, context.t.cancel, onPressed: () => Navigator.of(context).pop()),
    SizedBox(width: spaceXS),
    uiSheetActionButton(context, saveLabel ?? context.t.save, primary: true, enabled: enabled, onPressed: onSave),
  ],
);

class UiSegmentedOption {
  const UiSegmentedOption({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

class UiSegmentedControl extends StatelessWidget {
  const UiSegmentedControl({super.key, required this.options});

  final List<UiSegmentedOption> options;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) SizedBox(width: spaceXXXS),
        Expanded(
          child: TextButton(
            onPressed: options[i].onTap,
            style: ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(0, 40)),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceMD)),
              backgroundColor: WidgetStatePropertyAll(options[i].selected ? context.colours.tertiaryInfo : context.colours.tertiaryDark),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: i == 0 ? cornerRadiusMD : Radius.zero,
                    bottomLeft: i == 0 ? cornerRadiusMD : Radius.zero,
                    topRight: i == options.length - 1 ? cornerRadiusMD : Radius.zero,
                    bottomRight: i == options.length - 1 ? cornerRadiusMD : Radius.zero,
                  ),
                ),
              ),
            ),
            child: Text(
              options[i].label.toUpperCase(),
              style: TextStyle(
                color: options[i].selected ? context.colours.primaryDark : context.colours.primaryLight,
                fontSize: textSM,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ],
  );
}
