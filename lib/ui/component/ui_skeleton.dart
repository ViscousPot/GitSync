import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';

class UiSkeletonPulse extends StatefulWidget {
  const UiSkeletonPulse({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<UiSkeletonPulse> createState() => _UiSkeletonPulseState();
}

class _UiSkeletonPulseState extends State<UiSkeletonPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: animSlow)..repeat(reverse: true);
  late final Animation<double> _opacity = Tween(begin: 0.45, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _opacity, child: widget.builder(context));
}

Widget uiSkeletonBox(BuildContext context, {double? width, required double height, BorderRadius? radius}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: radius ?? BorderRadius.all(cornerRadiusSM)),
);
