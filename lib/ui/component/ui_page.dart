import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UiPage extends StatelessWidget {
  const UiPage({super.key, required this.title, required this.child, this.actions = const [], this.onBack});

  final String title;
  final Widget child;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colours.primaryDark,
    appBar: AppBar(
      backgroundColor: context.colours.primaryDark,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
        icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
      ),
      title: Text(
        title,
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
      ),
      actions: actions,
    ),
    body: child,
  );
}
