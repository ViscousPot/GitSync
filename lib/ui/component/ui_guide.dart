import 'dart:math' as math;

import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:sprintf/sprintf.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UiGuideStep {
  const UiGuideStep({
    required this.targetKey,
    required this.icon,
    required this.tag,
    required this.title,
    this.body = '',
    this.points = const [],
    this.radius = 16,
  });

  final GlobalKey targetKey;
  final FaIconData icon;
  final String tag;
  final String title;
  final String body;
  final List<String> points;
  final double radius;
}

class UiGuideOverlay extends StatefulWidget {
  const UiGuideOverlay({super.key, required this.steps, required this.onFinished, this.onStepChanged});

  final List<UiGuideStep> steps;
  final VoidCallback onFinished;
  final ValueChanged<int>? onStepChanged;

  @override
  State<UiGuideOverlay> createState() => _UiGuideOverlayState();
}

class _UiGuideOverlayState extends State<UiGuideOverlay> with SingleTickerProviderStateMixin {
  final _overlayKey = GlobalKey();
  late final AnimationController _pulse;
  int _index = 0;
  Rect? _targetRect;
  bool _measuring = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
    _scheduleMeasure(scrollIntoView: false);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _scheduleMeasure({required bool scrollIntoView}) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _measuring) return;
      _measuring = true;
      final step = widget.steps[_index];
      final targetContext = step.targetKey.currentContext;
      if (targetContext == null) {
        _measuring = false;
        _advanceMissing();
        return;
      }
      if (scrollIntoView) {
        try {
          await Scrollable.ensureVisible(targetContext, alignment: 0.45, duration: animMedium, curve: Curves.easeOutCubic);
        } catch (_) {}
        if (!mounted) {
          _measuring = false;
          return;
        }
      }
      _measuring = false;
      _measure();
    });
  }

  void _measure() {
    if (!mounted) return;
    final overlayBox = _overlayKey.currentContext?.findRenderObject() as RenderBox?;
    final targetBox = widget.steps[_index].targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlayBox == null || targetBox == null || !overlayBox.hasSize || !targetBox.hasSize) {
      _advanceMissing();
      return;
    }
    final topLeft = overlayBox.globalToLocal(targetBox.localToGlobal(Offset.zero));
    final rect = topLeft & targetBox.size;
    if (rect.width <= 0 || rect.height <= 0) {
      _advanceMissing();
      return;
    }
    setState(() => _targetRect = rect);
  }

  void _advanceMissing() {
    if (!mounted) return;
    if (_index + 1 < widget.steps.length) {
      _setStep(_index + 1);
    } else {
      widget.onFinished();
    }
  }

  void _setStep(int index) {
    setState(() {
      _index = index;
      _targetRect = null;
    });
    widget.onStepChanged?.call(index);
    _scheduleMeasure(scrollIntoView: true);
  }

  void _goTo(int index) {
    if (index < 0) return;
    if (index >= widget.steps.length) {
      widget.onFinished();
      return;
    }
    _setStep(index);
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_index];
    final rect = _targetRect;
    final colours = context.colours;
    return SizedBox.expand(
      key: _overlayKey,
      child: rect == null
          ? const SizedBox.shrink()
          : LayoutBuilder(
              builder: (context, constraints) {
                final screen = Offset.zero & constraints.biggest;
                final target = rect.inflate(spaceXS).intersect(screen);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _goTo(_index + 1),
                        child: CustomPaint(
                          painter: _GuidePainter(target: target, radius: step.radius, pulse: _pulse, borderColour: colours.tertiaryInfo),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomSingleChildLayout(
                        delegate: _CalloutLayoutDelegate(target: target, margin: spaceMD, gap: spaceSM),
                        child: _GuideCallout(
                          step: step,
                          index: _index,
                          count: widget.steps.length,
                          onBack: _index > 0 ? () => _goTo(_index - 1) : null,
                          onNext: () => _goTo(_index + 1),
                          onSkip: widget.onFinished,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter({required this.target, required this.radius, required this.pulse, required this.borderColour}) : super(repaint: pulse);

  final Rect target;
  final double radius;
  final Animation<double> pulse;
  final Color borderColour;

  @override
  void paint(Canvas canvas, Size size) {
    final cutout = RRect.fromRectAndRadius(target, Radius.circular(radius));
    final scrim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(cutout);
    canvas.drawPath(scrim, Paint()..color = Colors.black.withValues(alpha: 0.72));

    final t = pulse.value;
    final glow = RRect.fromRectAndRadius(target.inflate(1.5 + t * 2.5), Radius.circular(radius + 2));
    canvas.drawRRect(
      glow,
      Paint()
        ..color = borderColour.withAlpha((40 + t * 65).round())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawRRect(
      cutout,
      Paint()
        ..color = borderColour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _GuidePainter oldDelegate) =>
      oldDelegate.target != target || oldDelegate.radius != radius || oldDelegate.borderColour != borderColour;
}

class _CalloutLayoutDelegate extends SingleChildLayoutDelegate {
  _CalloutLayoutDelegate({required this.target, required this.margin, required this.gap});

  final Rect target;
  final double margin;
  final double gap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => BoxConstraints(maxWidth: math.min(380, constraints.maxWidth - margin * 2));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxX = math.max(margin, size.width - margin - childSize.width);
    final x = (target.center.dx - childSize.width / 2).clamp(margin, maxX).toDouble();
    final below = target.bottom + gap;
    final above = target.top - gap - childSize.height;
    final fitsBelow = below + childSize.height <= size.height - margin;
    final fitsAbove = above >= margin;
    double y;
    if (fitsBelow) {
      y = below;
    } else if (fitsAbove) {
      y = above;
    } else {
      final spaceBelow = size.height - margin - below;
      final spaceAbove = target.top - gap - margin;
      y = spaceBelow >= spaceAbove ? (size.height - margin - childSize.height) : margin;
    }
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(covariant _CalloutLayoutDelegate oldDelegate) =>
      oldDelegate.target != target || oldDelegate.margin != margin || oldDelegate.gap != gap;
}

class _GuideCallout extends StatelessWidget {
  const _GuideCallout({
    required this.step,
    required this.index,
    required this.count,
    required this.onBack,
    required this.onNext,
    required this.onSkip,
  });

  final UiGuideStep step;
  final int index;
  final int count;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  Widget _navButton(
    BuildContext context, {
    required String label,
    required FaIconData icon,
    required VoidCallback? onPressed,
    required bool filled,
    bool iconAtEnd = false,
  }) {
    final colours = context.colours;
    final foreground = filled ? colours.tertiaryDark : colours.primaryLight;
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(filled ? colours.tertiaryInfo : colours.tertiaryDark),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!iconAtEnd) ...[FaIcon(icon, size: textXS, color: foreground), SizedBox(width: spaceXXS)],
          Text(
            label,
            style: TextStyle(color: foreground, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
          if (iconAtEnd) ...[SizedBox(width: spaceXXS), FaIcon(icon, size: textXS, color: foreground)],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colours = context.colours;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(
          color: colours.secondaryDark,
          borderRadius: BorderRadius.all(cornerRadiusMD),
          border: Border.all(color: colours.tertiaryDark),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 32, offset: Offset(0, 14))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.all(cornerRadiusMD),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(spaceMD, spaceMD, spaceMD, 0),
                child: Row(
                  children: [
                    for (var i = 0; i < count; i++) ...[
                      if (i > 0) SizedBox(width: spaceXXXS),
                      Expanded(
                        child: AnimatedContainer(
                          duration: animFast,
                          height: 3,
                          decoration: BoxDecoration(
                            color: i < index
                                ? colours.tertiaryInfo.withAlpha(120)
                                : i == index
                                ? colours.tertiaryInfo
                                : colours.tertiaryDark,
                            borderRadius: BorderRadius.all(cornerRadiusMax),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(spaceMD, spaceSM, spaceMD, spaceMD),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        FaIcon(step.icon, size: textXS, color: colours.tertiaryInfo),
                        SizedBox(width: spaceXXS),
                        Expanded(
                          child: Text(
                            step.tag,
                            style: TextStyle(color: colours.tertiaryInfo, fontSize: textXXS, fontWeight: FontWeight.w900, letterSpacing: 0.6),
                          ),
                        ),
                        Text(
                          sprintf(context.t.uiGuideStepProgress, [index + 1, count]),
                          style: TextStyle(color: colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900, fontFamily: 'RobotoMono'),
                        ),
                        SizedBox(width: spaceXS),
                        InkWell(
                          onTap: onSkip,
                          borderRadius: BorderRadius.all(cornerRadiusSM),
                          child: Padding(
                            padding: EdgeInsets.all(spaceXXXS),
                            child: FaIcon(FontAwesomeIcons.xmark, size: textXS, color: colours.secondaryLight),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spaceSM),
                    Text(
                      step.title,
                      style: TextStyle(color: colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold, height: 1.15),
                    ),
                    if (step.body.isNotEmpty) ...[
                      SizedBox(height: spaceXS),
                      Text(
                        step.body,
                        style: TextStyle(color: colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.w500, height: 1.4),
                      ),
                    ],
                    if (step.points.isNotEmpty) ...[
                      SizedBox(height: step.body.isEmpty ? spaceSM : spaceXS),
                      Column(
                        children: [
                          for (var i = 0; i < step.points.length; i++) ...[
                            if (i > 0) SizedBox(height: spaceXXS),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: spaceXXS),
                                  child: Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(color: colours.tertiaryInfo, shape: BoxShape.circle),
                                  ),
                                ),
                                SizedBox(width: spaceXS),
                                Expanded(
                                  child: Text(
                                    step.points[i],
                                    style: TextStyle(color: colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.w500, height: 1.35),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ],
                    SizedBox(height: spaceMD),
                    Row(
                      children: [
                        TextButton(
                          onPressed: onSkip,
                          style: ButtonStyle(
                            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXS)),
                            minimumSize: WidgetStatePropertyAll(Size.zero),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            context.t.uiGuideSkipTour.toUpperCase(),
                            style: TextStyle(color: colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                          ),
                        ),
                        Spacer(),
                        if (onBack != null) ...[
                          _navButton(context, label: context.t.backLabel.toUpperCase(), icon: FontAwesomeIcons.chevronLeft, onPressed: onBack, filled: false),
                          SizedBox(width: spaceXS),
                        ],
                        _navButton(
                          context,
                          label: (index == count - 1 ? context.t.finish : context.t.next).toUpperCase(),
                          icon: index == count - 1 ? FontAwesomeIcons.check : FontAwesomeIcons.chevronRight,
                          onPressed: onNext,
                          filled: true,
                          iconAtEnd: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
