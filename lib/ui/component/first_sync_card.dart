import 'dart:async';

import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/gitsync_service.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/dialog/sync_settings_sheets.dart' show syncIntervalSummary;
import 'package:sprintf/sprintf.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

String _formatCount(int value) => value.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (match) => '${match[1]},');

enum _FirstSyncStage { none, waitingApp, waitingManual, waitingScheduled, syncing, synced, failed }

class FirstSyncCard extends ConsumerStatefulWidget {
  const FirstSyncCard({super.key, required this.tickKey});

  final GlobalKey tickKey;

  @override
  ConsumerState<FirstSyncCard> createState() => _FirstSyncCardState();
}

class _FirstSyncCardState extends ConsumerState<FirstSyncCard> with SingleTickerProviderStateMixin {
  _FirstSyncStage _firstSyncStage = _FirstSyncStage.none;
  FirstSyncConfig? _config;
  String? _activeSignature;
  String? _scheduledSignature;
  Timer? _firstSyncTimer;
  Timer? _firstSyncDismissTimer;
  Timer? _firstSyncWatchTimer;
  int _firstSyncDismissCountdown = 10;
  late final AnimationController _firstSyncScheduleController;
  final _firstSyncCardKey = GlobalKey();
  double? _firstSyncPointerRight;
  int? _baselineLastSync;
  int _syncedFileCount = 0;
  int _syncedAdditions = 0;
  int _syncedDeletions = 0;
  List<String> _syncedFiles = const [];

  @override
  void initState() {
    super.initState();
    _firstSyncScheduleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _firstSyncStage == _FirstSyncStage.waitingScheduled) _startFirstSync();
      });
  }

  @override
  void dispose() {
    _firstSyncTimer?.cancel();
    _firstSyncDismissTimer?.cancel();
    _firstSyncWatchTimer?.cancel();
    _firstSyncScheduleController.dispose();
    super.dispose();
  }

  void _cancelTimers() {
    _firstSyncTimer?.cancel();
    _firstSyncDismissTimer?.cancel();
    _firstSyncWatchTimer?.cancel();
  }

  void _applyConfig(FirstSyncConfig config) {
    _cancelTimers();
    _activeSignature = config.signature;
    _config = config;
    _baselineLastSync = ref.read(lastSyncTimeProvider).valueOrNull;
    _firstSyncDismissCountdown = 10;
    _firstSyncScheduleController.stop();
    final stage = switch (config.mode) {
      'app' => _FirstSyncStage.waitingApp,
      'scheduled' => _FirstSyncStage.waitingScheduled,
      'manual' => _FirstSyncStage.waitingManual,
      _ => _FirstSyncStage.none,
    };
    setState(() => _firstSyncStage = stage);
    if (stage == _FirstSyncStage.waitingScheduled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _firstSyncStage != _FirstSyncStage.waitingScheduled) return;
        _firstSyncScheduleController.forward(from: 0);
      });
    }
  }

  void _resetState() {
    _cancelTimers();
    _firstSyncScheduleController.stop();
    _activeSignature = null;
    _config = null;
    _baselineLastSync = null;
    if (!mounted) return;
    setState(() {
      _firstSyncDismissCountdown = 10;
      _firstSyncStage = _FirstSyncStage.none;
      });
  }

  void _enterFirstSyncSynced() {
    _firstSyncDismissTimer?.cancel();
    _firstSyncDismissCountdown = 10;
    _firstSyncDismissTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _firstSyncStage != _FirstSyncStage.synced) {
        timer.cancel();
        return;
      }
      if (_firstSyncDismissCountdown <= 1) {
        timer.cancel();
        _dismissFirstSync();
        return;
      }
      setState(() => _firstSyncDismissCountdown--);
    });
  }

  Future<void> _loadSyncedStats() async {
    try {
      await ref.read(recentCommitsProvider.notifier).refresh();
      final commits = ref.read(recentCommitsProvider).valueOrNull ?? const [];
      if (commits.isEmpty) {
        if (mounted) setState(() => _syncedFileCount = 0);
        return;
      }
      final latest = commits.first;
      final diff = await GitManager.getCommitDiff(latest.reference, '${latest.reference}^');
      if (!mounted) return;
      final files = diff?.diffParts.keys.toList() ?? const <String>[];
      setState(() {
        _syncedFileCount = files.length;
        _syncedAdditions = diff?.insertions ?? latest.additions;
        _syncedDeletions = diff?.deletions ?? latest.deletions;
        _syncedFiles = files;
      });
    } catch (_) {
      if (mounted) setState(() => _syncedFileCount = 0);
    }
  }

  void _markSynced() {
    _cancelTimers();
    _firstSyncScheduleController.stop();
    if (!mounted) return;
    setState(() {
      _firstSyncStage = _FirstSyncStage.synced;
    });
    _enterFirstSyncSynced();
    _loadSyncedStats();
  }

  void _startFirstSync() {
    if (_firstSyncStage != _FirstSyncStage.waitingApp &&
        _firstSyncStage != _FirstSyncStage.waitingManual &&
        _firstSyncStage != _FirstSyncStage.waitingScheduled &&
        _firstSyncStage != _FirstSyncStage.failed) {
      return;
    }
    _cancelTimers();
    _firstSyncScheduleController.stop();
    setState(() {
        _firstSyncStage = _FirstSyncStage.syncing;
    });
    FlutterBackgroundService().invoke(GitsyncService.FORCE_SYNC);
    _firstSyncWatchTimer = Timer.periodic(const Duration(milliseconds: 500), (_) async {
      final erroring = (await repoManager.getStringNullable(StorageKey.repoman_erroring))?.isNotEmpty == true;
      if (!mounted || _firstSyncStage != _FirstSyncStage.syncing) return;
      if (erroring) {
        _firstSyncWatchTimer?.cancel();
        setState(() => _firstSyncStage = _FirstSyncStage.failed);
      }
    });
  }

  Future<void> _dismissFirstSync() async {
    _cancelTimers();
    _firstSyncScheduleController.stop();
    _activeSignature = null;
    _config = null;
    _baselineLastSync = null;
    if (!mounted) return;
    setState(() {
      _firstSyncDismissCountdown = 10;
      _firstSyncStage = _FirstSyncStage.none;
      });
    try {
      final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
      final manager = await SettingsManager.scoped(index);
      await manager.setString(StorageKey.setman_firstSyncMode, 'none');
    } catch (_) {}
    if (mounted) ref.invalidate(firstSyncConfigProvider);
  }

  void _scheduleFirstSyncPointerMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _firstSyncStage != _FirstSyncStage.synced) return;
      final tickBox = widget.tickKey.currentContext?.findRenderObject() as RenderBox?;
      final cardBox = _firstSyncCardKey.currentContext?.findRenderObject() as RenderBox?;
      if (tickBox == null || cardBox == null || !tickBox.attached || !cardBox.attached || !tickBox.hasSize || !cardBox.hasSize) return;
      final tickCenter = tickBox.size.center(Offset.zero);
      final tickInCard = cardBox.globalToLocal(tickBox.localToGlobal(tickCenter));
      final maxRight = (cardBox.size.width - 16).clamp(0.0, double.infinity);
      final next = (cardBox.size.width - tickInCard.dx - 8).clamp(0.0, maxRight);
      if (_firstSyncPointerRight == null || (_firstSyncPointerRight! - next).abs() > 0.5) {
        setState(() => _firstSyncPointerRight = next);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(firstSyncConfigProvider).valueOrNull;
    if (config != null && config.signature != _activeSignature && config.signature != _scheduledSignature) {
      _scheduledSignature = config.signature;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scheduledSignature = null;
        if (!mounted) return;
        if (ref.read(firstSyncConfigProvider).valueOrNull?.signature == config.signature) _applyConfig(config);
      });
    } else if (config == null && _activeSignature != null && _firstSyncStage != _FirstSyncStage.none) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (ref.read(firstSyncConfigProvider).valueOrNull == null) _resetState();
      });
    }
    ref.listen<AsyncValue<int?>>(lastSyncTimeProvider, (previous, next) {
      final value = next.valueOrNull;
      if (value != null && value != _baselineLastSync && _firstSyncStage != _FirstSyncStage.none && _firstSyncStage != _FirstSyncStage.synced) {
        _markSynced();
      }
    });
    return _firstSyncSection(context);
  }

  Widget _firstSyncSection(BuildContext context) {
    final active = _firstSyncStage != _FirstSyncStage.none;
    return AnimatedSwitcher(
      duration: animMedium,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        axisAlignment: -1,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: active
          ? KeyedSubtree(key: const ValueKey('firstSyncCard'), child: _firstSyncCard(context))
          : const SizedBox(key: ValueKey('firstSyncGone')),
    );
  }

  Widget _firstSyncCard(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final clientModeEnabled = ref.watch(clientModeEnabledProvider).valueOrNull ?? false;
    final remoteName = ref.watch(remoteNameProvider).valueOrNull ?? 'origin';

    Widget shell({required Widget child, required Color background, bool pointer = false}) {
      final card = Container(
        key: _firstSyncCardKey,
        padding: EdgeInsets.all(landscape ? spaceSM : spaceMD),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.all(cornerRadiusMD)),
        child: child,
      );
      final padded = Padding(
        padding: EdgeInsets.only(top: spaceSM, bottom: landscape ? spaceSM : spaceMD),
        child: card,
      );
      if (!pointer) return padded;
      const pointerWidth = spaceMD;
      const pointerHeight = spaceXS;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          padded,
          Positioned(
            top: spaceSM - pointerHeight,
            right: _firstSyncPointerRight ?? spaceMD + spaceXS,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size(pointerWidth, pointerHeight),
                painter: _UpPointerPainter(color: background),
              ),
            ),
          ),
        ],
      );
    }

    Widget label(BuildContext context, String text, Color colour) => Text(
      text,
      style: TextStyle(color: colour, fontSize: textXXS, fontWeight: FontWeight.w900),
    );

    Widget button(BuildContext context, String text, FaIconData icon, VoidCallback? onPressed, {bool secondary = false, bool compact = false}) {
      final child = TextButton.icon(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(secondary ? context.colours.tertiaryDark : context.colours.primaryPositive),
          padding: WidgetStatePropertyAll(
            compact
                ? EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXS)
                : EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM + spaceXXXS),
          ),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        icon: FaIcon(icon, size: compact ? textSM : textMD, color: secondary ? context.colours.primaryLight : context.colours.primaryDark),
        label: Text(
          text.toUpperCase(),
          style: TextStyle(
            color: secondary ? context.colours.primaryLight : context.colours.primaryDark,
            fontSize: compact ? textSM : textMD,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      return compact ? child : SizedBox(width: double.infinity, child: child);
    }

    Widget statusWell(String text) => Container(
      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
      child: Row(
        children: [
          SizedBox(
            width: textMD,
            height: textMD,
            child: CircularProgressIndicator(strokeWidth: 2, color: context.colours.tertiaryInfo),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    Widget doneButton(BuildContext context) => TextButton(
      onPressed: _dismissFirstSync,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      child: Text(
        sprintf(context.t.firstSyncDoneCountdown, [_firstSyncDismissCountdown]),
        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
      ),
    );

    final promptSurface = context.colours.secondaryInfo.withAlpha(50);
    final successSurface = context.colours.secondaryPositive.withAlpha(65);
    final errorSurface = context.colours.secondaryNegative.withAlpha(55);

    if (_firstSyncStage == _FirstSyncStage.synced) {
      _scheduleFirstSyncPointerMeasure();
      final fileCount = _syncedFileCount;
      final additions = _syncedAdditions;
      final deletions = _syncedDeletions;
      final visibleFiles = fileCount <= 0 ? const <String>[] : _syncedFiles.take(3).take(fileCount).toList();
      final moreFiles = fileCount - visibleFiles.length;
      final changes = Container(
        padding: EdgeInsets.all(spaceSM),
        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
        child: fileCount == 0
            ? Row(
                children: [
                  FaIcon(FontAwesomeIcons.solidCircleCheck, size: textMD, color: context.colours.tertiaryPositive),
                  SizedBox(width: spaceXS),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.t.firstSyncNoFilesChanged,
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: spaceXXXXS),
                        Text(
                          context.t.firstSyncUpToDate,
                          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          sprintf(fileCount == 1 ? context.t.firstSyncFileChanged : context.t.firstSyncFilesChanged, [fileCount]),
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (additions > 0)
                        Text(
                          '+${_formatCount(additions)}',
                          style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textMD, fontWeight: FontWeight.w900),
                        ),
                      if (additions > 0 && deletions > 0) SizedBox(width: spaceXS),
                      if (deletions > 0)
                        Text(
                          '-${_formatCount(deletions)}',
                          style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textMD, fontWeight: FontWeight.w900),
                        ),
                    ],
                  ),
                  if (visibleFiles.isNotEmpty) ...[
                    SizedBox(height: spaceXS),
                    for (var i = 0; i < visibleFiles.length; i++) ...[
                      if (i > 0) SizedBox(height: spaceXXS),
                      Row(
                        children: [
                          FaIcon(FontAwesomeIcons.solidFileLines, size: textSM, color: context.colours.secondaryLight),
                          SizedBox(width: spaceXS),
                          Expanded(
                            child: Text(
                              visibleFiles[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (moreFiles > 0) ...[
                      SizedBox(height: spaceXS),
                      Text(
                        sprintf(moreFiles == 1 ? context.t.firstSyncMoreFile : context.t.firstSyncMoreFiles, [moreFiles]),
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ],
              ),
      );
      if (landscape) {
        return shell(
          background: successSurface,
          pointer: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.tertiaryPositive),
                        SizedBox(width: spaceSM),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              label(context, context.t.firstSyncComplete, context.colours.tertiaryPositive),
                              SizedBox(height: spaceXXXXS),
                              Text(
                                context.t.firstSyncSyncedJustNow,
                                style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spaceSM),
                    doneButton(context),
                  ],
                ),
              ),
              SizedBox(width: spaceMD),
              Expanded(flex: 6, child: changes),
            ],
          ),
        );
      }
      return shell(
        background: successSurface,
        pointer: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.tertiaryPositive),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label(context, context.t.firstSyncComplete, context.colours.tertiaryPositive),
                      SizedBox(height: spaceXXXXS),
                      Text(
                        context.t.firstSyncSyncedJustNow,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: spaceSM),
            changes,
            SizedBox(height: spaceXS),
            Align(alignment: Alignment.centerRight, child: doneButton(context)),
          ],
        ),
      );
    }

    if (_firstSyncStage == _FirstSyncStage.failed) {
      final header = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: textXXL + spaceXS,
            height: textXXL + spaceXS,
            decoration: BoxDecoration(color: context.colours.secondaryDark, shape: BoxShape.circle),
            child: Center(
              child: FaIcon(FontAwesomeIcons.triangleExclamation, size: textLG, color: context.colours.tertiaryNegative),
            ),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(context, context.t.firstSyncFailed, context.colours.tertiaryNegative),
                SizedBox(height: spaceXXXXS),
                Text(
                  context.t.firstSyncCouldntSync,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold, height: 1.2),
                ),
                SizedBox(height: spaceXXS),
                Text(
                  context.t.firstSyncFailedBody,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w500, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      );
      if (landscape) {
        return shell(
          background: errorSurface,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: header),
              SizedBox(width: spaceMD),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    button(context, context.t.firstSyncTryAgain, FontAwesomeIcons.arrowRotateRight, _startFirstSync),
                    SizedBox(height: spaceXXS),
                    Center(child: _linkButton(context, context.t.firstSyncSkipForNow, _dismissFirstSync, colour: context.colours.secondaryLight)),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      return shell(
        background: errorSurface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            SizedBox(height: spaceSM),
            button(context, context.t.firstSyncTryAgain, FontAwesomeIcons.arrowRotateRight, _startFirstSync),
            SizedBox(height: spaceXXS),
            Center(child: _linkButton(context, context.t.firstSyncSkipForNow, _dismissFirstSync, colour: context.colours.secondaryLight)),
          ],
        ),
      );
    }

    if (_firstSyncStage == _FirstSyncStage.waitingScheduled) {
      final intervalText = syncIntervalSummary(context, _config?.scheduleUnit ?? 'min', _config?.scheduleRate ?? 15);
      final animation = AnimatedBuilder(
        animation: _firstSyncScheduleController,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                Builder(
                  builder: (context) {
                    final raw = (_firstSyncScheduleController.value * 1.5 - i * 0.18) % 1.0;
                    final pulse = raw <= 0.5 ? raw * 2 : (1 - raw) * 2;
                    return Transform.translate(
                      offset: Offset(2.5 * pulse, 0),
                      child: Opacity(
                        opacity: 0.35 + 0.65 * pulse,
                        child: FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: context.colours.tertiaryInfo),
                      ),
                    );
                  },
                ),
              ],
              SizedBox(width: spaceSM),
              UiPill(
                sprintf(context.t.scheduledEvery, [intervalText]),
                icon: FontAwesomeIcons.clock,
                color: context.colours.secondaryInfo.withAlpha(60),
                textColor: context.colours.tertiaryInfo,
              ),
            ],
          );
        },
      );
      final header = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: textXXL + spaceXS,
            height: textXXL + spaceXS,
            decoration: BoxDecoration(color: context.colours.secondaryDark, shape: BoxShape.circle),
            child: Center(
              child: FaIcon(FontAwesomeIcons.solidClock, size: textLG, color: context.colours.tertiaryInfo),
            ),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(context, context.t.firstSyncLabel, context.colours.tertiaryInfo),
                SizedBox(height: spaceXXXXS),
                Text(
                  context.t.firstSyncNextScheduled,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold, height: 1.2),
                ),
                SizedBox(height: spaceXXS),
                Text(
                  context.t.firstSyncScheduledFastForward,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w500, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      );
      if (landscape) {
        return shell(
          background: promptSurface,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: header),
              SizedBox(width: spaceMD),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
                      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                      child: Center(
                        child: FittedBox(fit: BoxFit.scaleDown, child: animation),
                      ),
                    ),
                    SizedBox(height: spaceXS),
                    Center(child: _linkButton(context, context.t.firstSyncSkipForNow, _dismissFirstSync, colour: context.colours.secondaryLight)),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      return shell(
        background: promptSurface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            SizedBox(height: spaceSM),
            Container(
              padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceMD),
              decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
              child: Center(child: animation),
            ),
            SizedBox(height: spaceXS),
            Center(child: _linkButton(context, context.t.firstSyncSkipForNow, _dismissFirstSync, colour: context.colours.secondaryLight)),
          ],
        ),
      );
    }

    if (_firstSyncStage == _FirstSyncStage.syncing) {
      final scheduled = _config?.mode == 'scheduled';
      return shell(
        background: promptSurface,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: spaceXXXXS),
              child: SizedBox(
                width: textXXL,
                height: textXXL,
                child: CircularProgressIndicator(strokeWidth: 3, color: context.colours.tertiaryInfo),
              ),
            ),
            SizedBox(width: spaceSM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label(context, context.t.firstSyncLabel, context.colours.tertiaryInfo),
                  SizedBox(height: spaceXXXXS),
                  Text(
                    scheduled ? context.t.firstSyncRunningScheduled : context.t.firstSyncSyncingFirst,
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold, height: 1.2),
                  ),
                  SizedBox(height: spaceXXS),
                  Text(
                    scheduled ? context.t.firstSyncScheduledRunning : sprintf(context.t.firstSyncSendingFile, [remoteName]),
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final isApp = _firstSyncStage == _FirstSyncStage.waitingApp;
    final apps = (_config?.apps ?? const []).isEmpty ? const ['Obsidian'] : (_config?.apps ?? const []).toList();
    final appsLabel = apps.length == 1
        ? apps.first
        : apps.length == 2
        ? sprintf(context.t.firstSyncJoinApps, [apps[0], apps[1]])
        : sprintf(context.t.firstSyncJoinApps, [apps.sublist(0, apps.length - 1).join(', '), apps.last]);
    final syncLabel = (clientModeEnabled ? context.t.syncAllChanges : context.t.syncNow).toUpperCase();
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: textXXL + spaceXS,
          height: textXXL + spaceXS,
          decoration: BoxDecoration(color: context.colours.secondaryDark, shape: BoxShape.circle),
          child: Center(
            child: FaIcon(
              isApp ? FontAwesomeIcons.mobileScreenButton : FontAwesomeIcons.handPointer,
              size: textLG,
              color: context.colours.tertiaryInfo,
            ),
          ),
        ),
        SizedBox(width: spaceSM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label(context, context.t.firstSyncLabel, context.colours.tertiaryInfo),
              SizedBox(height: spaceXXXXS),
              Text(
                isApp ? context.t.firstSyncSeeItWork : context.t.firstSyncFinishWithSync,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold, height: 1.2),
              ),
              SizedBox(height: spaceXXS),
              Text(
                isApp ? sprintf(context.t.firstSyncOpenAppPrompt, [appsLabel]) : sprintf(context.t.firstSyncTapSyncPrompt, [syncLabel]),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w500, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
    final status = statusWell(isApp ? sprintf(context.t.firstSyncWaitingApp, [appsLabel]) : sprintf(context.t.firstSyncWaitingTap, [syncLabel]));
    if (landscape) {
      return shell(
        background: promptSurface,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 5, child: header),
            SizedBox(width: spaceMD),
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  status,
                  if (isApp) ...[
                    SizedBox(height: spaceXS),
                    for (var i = 0; i < apps.length; i += 2) ...[
                      if (i > 0) SizedBox(height: spaceXS),
                      Row(
                        children: [
                          Expanded(
                            child: button(context, sprintf(context.t.firstSyncOpenApp, [apps[i]]), FontAwesomeIcons.arrowUpRightFromSquare, _startFirstSync, compact: true),
                          ),
                          if (i + 1 < apps.length) ...[
                            SizedBox(width: spaceXS),
                            Expanded(
                              child: button(context, sprintf(context.t.firstSyncOpenApp, [apps[i + 1]]), FontAwesomeIcons.arrowUpRightFromSquare, _startFirstSync, compact: true),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                  SizedBox(height: spaceXS),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _linkButton(context, context.t.firstSyncSkipForNow, _dismissFirstSync, colour: context.colours.secondaryLight),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return shell(
      background: promptSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          SizedBox(height: spaceSM),
          status,
          if (isApp) ...[
            SizedBox(height: spaceSM),
            for (var i = 0; i < apps.length; i++) ...[
              if (i > 0) SizedBox(height: spaceXS),
              button(context, sprintf(context.t.firstSyncOpenApp, [apps[i]]), FontAwesomeIcons.arrowUpRightFromSquare, _startFirstSync),
            ],
          ],
          SizedBox(height: spaceXXS),
          Center(child: _linkButton(context, context.t.firstSyncSkipForNow, _dismissFirstSync, colour: context.colours.secondaryLight)),
        ],
      ),
    );
  }


  Widget _linkButton(BuildContext context, String label, VoidCallback onPressed, {Color? colour}) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(color: colour ?? context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
    ),
  );

}

class _UpPointerPainter extends CustomPainter {
  const _UpPointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _UpPointerPainter oldDelegate) => oldDelegate.color != color;
}
