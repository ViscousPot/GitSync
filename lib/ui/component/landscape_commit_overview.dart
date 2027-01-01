import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/ui/component/uncommitted_files_panel.dart';
import 'package:flutter/material.dart';

class LandscapeCommitOverview extends StatefulWidget {
  const LandscapeCommitOverview({
    super.key,
    required this.commitCard,
    required this.files,
    required this.onOpenManualSync,
    required this.manualSyncEnabled,
  });

  final Widget commitCard;
  final List<(String, int)> files;
  final VoidCallback onOpenManualSync;
  final bool manualSyncEnabled;

  @override
  State<LandscapeCommitOverview> createState() => _LandscapeCommitOverviewState();
}

class _LandscapeCommitOverviewState extends State<LandscapeCommitOverview> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  late List<(String, int)> _files;

  @override
  void initState() {
    super.initState();
    _files = widget.files;
    _controller = AnimationController(
      vsync: this,
      duration: animMedium,
      value: widget.files.isNotEmpty ? 1 : 0,
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
  }

  @override
  void didUpdateWidget(LandscapeCommitOverview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.files.isEmpty) {
      if (_controller.value > 0) _controller.reverse();
    } else {
      _files = widget.files;
      if (_controller.value < 1) _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 330,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final panelWidth = (constraints.maxWidth - spaceSM) / 2;
        final revealedWidth = panelWidth + spaceSM;
        return AnimatedBuilder(
          animation: _curve,
          builder: (context, _) {
            final t = _curve.value;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: widget.commitCard),
                ClipRect(
                  child: SizedBox(
                    width: revealedWidth * t,
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: revealedWidth,
                      maxWidth: revealedWidth,
                      child: Padding(
                        padding: EdgeInsets.only(left: spaceSM),
                        child: Opacity(
                          opacity: t,
                          child: UncommittedFilesPanel(files: _files, onOpenManualSync: widget.onOpenManualSync, manualSyncEnabled: widget.manualSyncEnabled),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );
}
