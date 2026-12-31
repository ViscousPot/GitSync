import 'package:flutter/material.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_settings.dart';

class OAuthTemplateChip extends StatelessWidget {
  const OAuthTemplateChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(selected ? context.colours.primaryLight : context.colours.secondaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(color: selected ? context.colours.primaryDark : context.colours.primaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
    ),
  );
}

class OAuthSwitchRow extends StatelessWidget {
  const OAuthSwitchRow({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label.toUpperCase(),
            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
          ),
        ),
        UiSettingsSwitch(value: value, onChanged: onChanged),
      ],
    ),
  );
}
