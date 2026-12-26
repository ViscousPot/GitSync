import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UiNavBar extends StatelessWidget {
  const UiNavBar({super.key, required this.selected, required this.onSelected, this.showChat = true});

  final int selected;
  final ValueChanged<int> onSelected;
  final bool showChat;

  @override
  Widget build(BuildContext context) {
    final items = <(FaIconData, String)>[
      if (showChat) (FontAwesomeIcons.solidComment, context.t.tabChat),
      (FontAwesomeIcons.sitemap, context.t.tabHome),
      (FontAwesomeIcons.solidFolderOpen, context.t.tabFiles),
    ];

    Widget item(int index, FaIconData icon, String label) {
      final active = index == selected;
      return Semantics(
        button: true,
        selected: active,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelected(index),
          child: AnimatedContainer(
            duration: animFast,
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(horizontal: active ? spaceMD : spaceMD + spaceXXS, vertical: spaceSM),
            decoration: BoxDecoration(
              color: active ? context.colours.tertiaryDark : Colors.transparent,
              borderRadius: BorderRadius.all(cornerRadiusMax),
            ),
            child: AnimatedSize(
              duration: animFast,
              curve: Curves.easeOutCubic,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FaIcon(icon, color: active ? context.colours.tertiaryInfo : context.colours.secondaryLight, size: textLG),
                  if (active) ...[
                    SizedBox(width: spaceXS),
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: spaceSM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(spaceXXS),
            decoration: BoxDecoration(
              color: context.colours.secondaryDark,
              borderRadius: BorderRadius.all(cornerRadiusMax),
              border: Border.all(color: context.colours.tertiaryDark),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 24, offset: Offset(0, 8))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) SizedBox(width: spaceXXXS),
                  item(i, items[i].$1, items[i].$2),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
