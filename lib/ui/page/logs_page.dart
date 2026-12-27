import 'dart:async';
import 'dart:io';

import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/values.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sprintf/sprintf.dart';
import 'package:re_editor/re_editor.dart' as ReEditor;

class _LogEntry {
  _LogEntry({
    required this.dateKey,
    required this.time,
    required this.level,
    required this.component,
    required this.message,
    required this.stackLines,
    required this.routine,
  });

  final String dateKey;
  final String time;
  final String level;
  final String component;
  String message;
  List<String> stackLines;
  final bool routine;
}

List<_LogEntry> _parseLogEntries(String raw) {
  final headerPattern = RegExp(r'^(\d{4}-\d{2}-\d{2})\s+(\d{2}:\d{2}:\d{2}\.\d{3})\s+\[(WTF|[IEWDVT])\]\s+([^:]+):\s?(.*)$');
  final entries = <_LogEntry>[];
  _LogEntry? current;
  final extra = <String>[];

  void flush() {
    final entry = current;
    if (entry == null) return;
    var message = entry.message;
    var stack = <String>[];
    if (extra.isNotEmpty) {
      if (entry.level == 'E') {
        final errorIndex = extra.lastIndexWhere((line) {
          final lower = line.trimLeft().toLowerCase();
          return lower.startsWith('error:') || lower.contains('exception:');
        });
        if (errorIndex >= 0) {
          stack = [
            entry.message,
            for (var i = 0; i < extra.length; i++)
              if (i != errorIndex) extra[i].trimRight(),
          ];
          message = extra[errorIndex].trim();
        } else {
          stack = [entry.message, ...extra.map((line) => line.trimRight())];
        }
      } else {
        message = [entry.message, ...extra].where((line) => line.trim().isNotEmpty).join('\n');
      }
    }
    entry.message = message;
    entry.stackLines = stack;
    entries.add(entry);
  }

  for (final line in raw.split('\n')) {
    final match = headerPattern.firstMatch(line);
    if (match != null) {
      flush();
      extra.clear();
      final component = match.group(4)!.trim();
      final message = match.group(5) ?? '';
      final rawLevel = match.group(3)!;
      final routine =
          component == 'GitStatus' ||
          component == 'RecentCommits' ||
          (component == 'SelectDirectory' && (message.contains('Getting local directory') || message.contains('.git folder found')));
      current = _LogEntry(
        dateKey: match.group(1)!,
        time: match.group(2)!,
        level: rawLevel == 'WTF' ? 'E' : rawLevel,
        component: component,
        message: message,
        stackLines: const [],
        routine: routine,
      );
    } else if (current != null && line.trim().isNotEmpty) {
      extra.add(line);
    }
  }
  flush();
  return entries.reversed.toList();
}

class _LogDocument {
  const _LogDocument({required this.lines, required this.errorLines});

  final List<ReEditor.CodeLine> lines;
  final List<int> errorLines;
}

class _LogChunkAnalyzer implements ReEditor.CodeChunkAnalyzer {
  const _LogChunkAnalyzer();

  @override
  List<ReEditor.CodeChunk> run(ReEditor.CodeLines codeLines) {
    final chunks = <ReEditor.CodeChunk>[];
    for (var index = 0; index < codeLines.length; index++) {
      final line = codeLines[index];
      if (line.chunkParent) {
        chunks.add(ReEditor.CodeChunk(index, index + 1));
        continue;
      }
      String? childPrefix;
      if (line.text.startsWith('⋯ ')) {
        childPrefix = '  · ';
      } else if (!line.text.startsWith('└ ') && index + 1 < codeLines.length && codeLines[index + 1].text.startsWith('└ ')) {
        childPrefix = '└ ';
      }
      if (childPrefix == null) continue;
      var end = index + 1;
      while (end < codeLines.length && codeLines[end].text.startsWith(childPrefix)) {
        end++;
      }
      if (end > index + 1) {
        chunks.add(ReEditor.CodeChunk(index, end));
      }
    }
    return chunks;
  }
}

class _PopupMenuItemData {
  const _PopupMenuItemData({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;
}

class _LogContextMenuControllerImpl implements ReEditor.SelectionToolbarController {
  OverlayEntry? _overlayEntry;
  bool _isFirstRender = true;
  bool readonly;

  _LogContextMenuControllerImpl(this.readonly);

  void _removeOverLayEntry() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isFirstRender = true;
  }

  @override
  void hide(BuildContext context) {
    _removeOverLayEntry();
  }

  @override
  void show({required context, required controller, required anchors, renderRect, required layerLink, required ValueNotifier<bool> visibility}) {
    _removeOverLayEntry();
    _overlayEntry ??= OverlayEntry(
      builder: (context) => ReEditor.CodeEditorTapRegion(
        child: ValueListenableBuilder(
          valueListenable: controller,
          builder: (_, _, child) {
            final isNotEmpty = controller.selectedText.isNotEmpty;
            final isAllSelected = controller.isAllSelected;
            final hasSelected = controller.selectedText.isNotEmpty;
            final menus = <_PopupMenuItemData>[
              if (isNotEmpty) _PopupMenuItemData(label: context.t.copy, onPressed: controller.copy),
              if (!readonly) _PopupMenuItemData(label: context.t.paste, onPressed: controller.paste),
              if (isNotEmpty && !readonly) _PopupMenuItemData(label: context.t.cut, onPressed: controller.cut),
              if (hasSelected && !isAllSelected) _PopupMenuItemData(label: context.t.selectAll, onPressed: controller.selectAll),
            ];
            if (_isFirstRender) {
              _isFirstRender = false;
            } else if (controller.selectedText.isEmpty) {
              _removeOverLayEntry();
            }
            return TextSelectionToolbar(
              anchorAbove: anchors.primaryAnchor,
              anchorBelow: anchors.secondaryAnchor ?? Offset.zero,
              toolbarBuilder: (context, child) => Material(
                borderRadius: const BorderRadius.all(cornerRadiusMax),
                clipBehavior: Clip.antiAlias,
                color: context.colours.primaryDark,
                elevation: 1.0,
                type: MaterialType.card,
                child: child,
              ),
              children: menus.asMap().entries.map((entry) {
                return TextSelectionToolbarTextButton(
                  padding: TextSelectionToolbarTextButton.getPadding(entry.key, menus.length),
                  alignment: AlignmentDirectional.centerStart,
                  onPressed: () {
                    if (entry.value.onPressed == null) return;
                    entry.value.onPressed!();
                    _removeOverLayEntry();
                  },
                  child: Text(
                    entry.value.label,
                    style: TextStyle(fontSize: textMD, color: context.colours.primaryLight, fontWeight: FontWeight.w500),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }
}

class _ThumbAwareScrollbar extends RawScrollbar {
  const _ThumbAwareScrollbar({
    required super.controller,
    required super.child,
    super.scrollbarOrientation,
    super.thumbVisibility,
    super.interactive,
    super.thickness,
    super.radius,
    super.minThumbLength,
    super.thumbColor,
    required this.onThumbPressChanged,
  });

  final ValueChanged<bool> onThumbPressChanged;

  @override
  RawScrollbarState<_ThumbAwareScrollbar> createState() => _ThumbAwareScrollbarState();
}

class _ThumbAwareScrollbarState extends RawScrollbarState<_ThumbAwareScrollbar> {
  @override
  void handleThumbPressStart(Offset localPosition) {
    widget.onThumbPressChanged(true);
    super.handleThumbPressStart(localPosition);
  }

  @override
  void handleThumbPressEnd(Offset localPosition, Velocity velocity) {
    widget.onThumbPressChanged(false);
    super.handleThumbPressEnd(localPosition, velocity);
  }
}

enum _LogQueueState { running, queued }

class _LogQueueItem {
  const _LogQueueItem({required this.state, required this.operation});

  final _LogQueueState state;
  final String operation;
}

class LogsPage extends StatefulWidget {
  const LogsPage({super.key, required this.paths, this.deviceInfoEntries = const []});

  final List<String> paths;
  final List<(String, String)> deviceInfoEntries;

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  int _index = 0;
  int _requestedIndex = 0;
  int _requestVersion = 0;
  bool _loading = true;
  String _text = "";
  List<_LogQueueItem> _queueItems = const [];
  Timer? _queueTimer;
  bool _queueExpanded = false;
  bool _deviceExpanded = false;

  @override
  void initState() {
    super.initState();
    _load(_index);
    _loadQueue();
    _queueTimer = Timer.periodic(const Duration(milliseconds: 500), (_) => _loadQueue());
  }

  @override
  void dispose() {
    _queueTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadQueue() async {
    var items = <_LogQueueItem>[];
    try {
      final dir = await getApplicationSupportDirectory();
      final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
      final file = File('${dir.path}/queues/flock_queue_$repoIndex');
      if (await file.exists()) {
        final lines = await file.readAsLines();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;
          final parts = line.split(':');
          if (parts.length < 2) continue;
          final operation = parts[1].trim();
          if (operation.isEmpty) continue;
          items.add(_LogQueueItem(state: i == 0 ? _LogQueueState.running : _LogQueueState.queued, operation: operation));
        }
      }
    } catch (_) {}
    if (!mounted) return;
    final same =
        items.length == _queueItems.length &&
        List.generate(
          items.length,
          (i) => items[i].state == _queueItems[i].state && items[i].operation == _queueItems[i].operation,
        ).every((value) => value);
    if (same) return;
    setState(() {
      _queueItems = items;
      if (items.length <= 1) _queueExpanded = false;
    });
  }

  Future<void> _load(int index) async {
    final requestVersion = ++_requestVersion;
    var content = "";
    if (widget.paths.isNotEmpty && index >= 0 && index < widget.paths.length) {
      try {
        content = await File(widget.paths[index]).readAsString();
      } catch (_) {}
    }
    if (!mounted || requestVersion != _requestVersion) return;
    setState(() {
      _index = index;
      _text = content;
      _loading = false;
    });
  }

  void _go(int delta) {
    final next = _requestedIndex + delta;
    if (next < 0 || next >= widget.paths.length) return;
    setState(() => _requestedIndex = next);
    _load(next);
  }

  Widget _queueStatePill(BuildContext context, _LogQueueState state) {
    final (label, background, foreground) = switch (state) {
      _LogQueueState.running => (context.t.queueRunning, context.colours.secondaryInfo.withAlpha(90), context.colours.tertiaryInfo),
      _LogQueueState.queued => (context.t.queueQueued, context.colours.tertiaryDark, context.colours.primaryLight),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.all(cornerRadiusMax)),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: foreground, fontSize: textXXS, fontWeight: FontWeight.w900),
      ),
    );
  }

  Widget _queueIcon(BuildContext context, _LogQueueState state) => switch (state) {
    _LogQueueState.running => SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: context.colours.tertiaryInfo)),
    _LogQueueState.queued => FaIcon(FontAwesomeIcons.hourglassHalf, size: textSM, color: context.colours.secondaryLight),
  };

  Widget _buildQueueRow(BuildContext context, _LogQueueItem item) => Padding(
    padding: EdgeInsets.symmetric(vertical: spaceXXXS),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 18,
          child: Padding(
            padding: EdgeInsets.only(top: spaceXXXXS),
            child: Center(child: _queueIcon(context, item.state)),
          ),
        ),
        SizedBox(width: spaceXS),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item.operation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(width: spaceXS),
              _queueStatePill(context, item.state),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildQueueCard(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final items = landscape || _queueExpanded ? _queueItems : _queueItems.take(1).toList();
    final canExpand = !landscape && _queueItems.length > 1;
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.all(cornerRadiusMD),
        onTap: canExpand ? () => setState(() => _queueExpanded = !_queueExpanded) : null,
        child: Padding(
          padding: EdgeInsets.only(left: spaceSM, right: spaceSM, top: spaceXS, bottom: spaceXS),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: spaceXXXXS),
                child: Row(
                  children: [
                    Expanded(child: Text(context.t.queueLabel.toUpperCase(), style: uiTinyLabelStyle(context))),
                    if (canExpand) ...[
                      SizedBox(width: spaceXXXS),
                      FaIcon(
                        _queueExpanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown,
                        size: textSM,
                        color: context.colours.secondaryLight,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: spaceXXXS),
              if (_queueItems.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: spaceXXXS),
                  child: Row(
                    children: [
                      FaIcon(FontAwesomeIcons.solidCircleCheck, size: textSM, color: context.colours.secondaryLight),
                      SizedBox(width: spaceXS),
                      Expanded(
                        child: Text(
                          context.t.queueEmpty,
                          style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final item in items) _buildQueueRow(context, item),
            ],
          ),
        ),
      ),
    );
  }

  ({String unit, int rate}) _parseSchedule(String raw) {
    final parts = raw.split('|');
    final unit = parts.isNotEmpty ? parts.first.trim() : 'never';
    final rate = parts.length > 1 ? int.tryParse(parts[1].trim()) ?? 0 : 0;
    return (unit: unit, rate: rate);
  }

  String _scheduleLabel(BuildContext context, String raw) {
    final schedule = _parseSchedule(raw);
    if (schedule.unit == 'never' || schedule.rate <= 0) return context.t.manualOnly;
    final interval = switch ((schedule.unit, schedule.rate)) {
      ('min', 15) => context.t.interval15min,
      ('min', 30) => context.t.interval30min,
      ('hour', 1) => context.t.interval1hour,
      ('hour', 6) => context.t.interval6hours,
      ('hour', 12) => context.t.interval12hours,
      ('day', 1) => context.t.interval1day,
      ('week', 1) => context.t.interval1week,
      _ =>
        '${schedule.rate} ${switch (schedule.unit) {
          'min' => context.t.minutes,
          'hour' => context.t.hours,
          'day' => context.t.days,
          'week' => context.t.weeks,
          _ => schedule.unit,
        }}',
    };
    return sprintf(context.t.scheduledEvery, [interval]);
  }

  String _deviceSummary(List<(String, String)> entries) {
    String find(String needle) => entries.firstWhere((entry) => entry.$1.toLowerCase().contains(needle), orElse: () => ('', '')).$2;
    final model = find('model');
    final platform = find('platform');
    final os = find('os');
    final platformOs = [platform, os].where((value) => value.isNotEmpty).join(' ');
    final summary = [if (model.isNotEmpty) model, if (platformOs.isNotEmpty) platformOs].join(' · ');
    return summary.isNotEmpty ? summary : entries.take(2).map((entry) => entry.$2).join(' · ');
  }

  void _copyDeviceInfo(BuildContext context, List<(String, String)> entries) {
    Clipboard.setData(ClipboardData(text: entries.map((entry) => '${entry.$1}: ${entry.$2}').join('\n')));
    Fluttertoast.showToast(msg: context.t.deviceInfoCopied, toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Widget _buildDeviceCard(BuildContext context) {
    final entries = widget.deviceInfoEntries;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final expanded = landscape || _deviceExpanded;
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.all(cornerRadiusMD),
            onTap: landscape ? null : () => setState(() => _deviceExpanded = !_deviceExpanded),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t.thisDevice.toUpperCase(), style: uiTinyLabelStyle(context)),
                        SizedBox(height: spaceXXXXS),
                        Text(
                          _deviceSummary(entries),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  if (!landscape) ...[
                    SizedBox(width: spaceXS),
                    FaIcon(expanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.secondaryLight),
                  ],
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Padding(
              padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Divider(height: 1, color: context.colours.tertiaryDark),
                  SizedBox(height: spaceXS),
                  for (final entry in entries)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: spaceXXXXS),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 104,
                            child: Text(
                              entry.$1,
                              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            child: entry.$1 == 'Scheduled Sync'
                                ? Builder(
                                    builder: (context) {
                                      final schedule = _parseSchedule(entry.$2);
                                      final enabled = schedule.unit != 'never' && schedule.rate > 0;
                                      return Align(
                                        alignment: Alignment.centerLeft,
                                        child: UiPill(
                                          _scheduleLabel(context, entry.$2),
                                          icon: enabled ? FontAwesomeIcons.clock : FontAwesomeIcons.handPointer,
                                          textColor: enabled ? context.colours.primaryLight : context.colours.secondaryLight,
                                        ),
                                      );
                                    },
                                  )
                                : Text(
                                    entry.$2,
                                    style: TextStyle(color: context.colours.primaryLight, fontSize: textXS),
                                  ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _copyDeviceInfo(context, entries),
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
                    minimumSize: WidgetStatePropertyAll(Size.zero),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                  ),
                  icon: FaIcon(FontAwesomeIcons.copy, size: textSM, color: context.colours.primaryLight),
                  label: Text(
                    context.t.copyDeviceInfo.toUpperCase(),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _body(BuildContext context, Widget editor) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final queueCard = _buildQueueCard(context);
    final deviceCard = widget.deviceInfoEntries.isEmpty ? null : _buildDeviceCard(context);
    if (landscape) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final sideWidth = (constraints.maxWidth * 0.32).clamp(230.0, 320.0);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: sideWidth,
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXS),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      queueCard,
                      SizedBox(height: spaceSM),
                      if (deviceCard != null) ...[deviceCard, SizedBox(height: spaceSM)],
                    ],
                  ),
                ),
              ),
              Container(width: 1, color: context.colours.tertiaryDark),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: spaceXS),
                  child: editor,
                ),
              ),
            ],
          );
        },
      );
    }
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: spaceSM, right: spaceSM),
          child: queueCard,
        ),
        if (deviceCard != null) SizedBox(height: spaceSM),
        if (deviceCard != null)
          Padding(
            padding: EdgeInsets.only(left: spaceSM, right: spaceSM),
            child: deviceCard,
          ),
        SizedBox(height: spaceXS),
        Expanded(child: editor),
      ],
    );
  }

  Widget _navButton(BuildContext context, String label, bool enabled, VoidCallback onPressed) => TextButton(
    onPressed: enabled ? onPressed : null,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? context.colours.tertiaryLight : context.colours.primaryLight,
      ),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(fontSize: textXXS, fontWeight: FontWeight.w900),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final newerEnabled = _requestedIndex > 0;
    final olderEnabled = _requestedIndex < widget.paths.length - 1;
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: context.colours.primaryDark,
          systemNavigationBarColor: context.colours.primaryDark,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        leading: IconButton(
          onPressed: () => (Navigator.of(context).canPop() ? Navigator.pop(context) : null),
          icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
        ),
        title: SizedBox(
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  context.t.logsTitle,
                  style: TextStyle(fontSize: textLG, color: context.colours.primaryLight, fontWeight: FontWeight.bold),
                ),
              ),
              if (widget.paths.length > 1)
                Row(
                  children: [
                    SizedBox(width: spaceXS),
                    _navButton(context, context.t.newer, newerEnabled, () => _go(-1)),
                    SizedBox(width: spaceXS),
                    _navButton(context, context.t.older, olderEnabled, () => _go(1)),
                  ],
                ),
            ],
          ),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.colours.primaryLight))
          : _body(
              context,
              _LogEditor(
                key: ValueKey(widget.paths.isEmpty ? "empty" : widget.paths[_index]),
                text: _text,
                locale: Localizations.localeOf(context).toString(),
              ),
            ),
    );
  }
}

class _LogEditor extends StatefulWidget {
  const _LogEditor({super.key, required this.text, required this.locale});

  final String text;
  final String locale;

  @override
  State<_LogEditor> createState() => _LogEditorState();
}

class _LogEditorState extends State<_LogEditor> with SingleTickerProviderStateMixin {
  late final AnimationController thumbAnimationController;
  late final ReEditor.CodeLineEditingController controller;
  final ScrollController horizontalController = ScrollController();
  final ScrollController verticalController = ScrollController();
  late final List<_LogEntry> _entries;
  late _LogDocument _document;

  bool _showErrors = true;
  bool _showWarnings = false;
  bool _showInfo = false;
  bool _showDebug = false;
  bool _showRoutine = false;
  final Set<String> _expandedKeys = {};
  static final _errorLinePattern = RegExp(r'^\d{2}:\d{2}:\d{2}\.\d{3}\s+E\s+');
  ReEditor.CodeIndicatorValueNotifier? _indicatorNotifier;
  bool _canJump = false;
  bool _indicatorRefreshScheduled = false;

  @override
  void initState() {
    super.initState();
    thumbAnimationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _entries = _parseLogEntries(widget.text);
    _document = _buildDocument();
    controller = ReEditor.CodeLineEditingController(codeLines: ReEditor.CodeLines.of(_document.lines), spanBuilder: _buildSpan);
  }

  @override
  void dispose() {
    _indicatorNotifier?.removeListener(_onIndicatorChanged);
    _indicatorNotifier = null;
    thumbAnimationController.dispose();
    controller.dispose();
    horizontalController.dispose();
    verticalController.dispose();
    super.dispose();
  }

  bool _visible(_LogEntry entry) {
    if (entry.routine) return _showRoutine;
    return switch (entry.level) {
      'E' => _showErrors,
      'W' => _showWarnings,
      'I' => _showInfo,
      _ => _showDebug,
    };
  }

  int _countLevel(String level) => _entries.where((entry) => !entry.routine && entry.level == level).length;

  int get _countRoutine => _entries.where((entry) => entry.routine).length;

  String _formatDate(String dateKey) {
    final date = DateTime.tryParse(dateKey);
    if (date == null) return dateKey;
    try {
      return DateFormat('dd MMM yyyy', widget.locale).format(date).toUpperCase();
    } catch (_) {
      return DateFormat('dd MMM yyyy', 'en').format(date).toUpperCase();
    }
  }

  String _formatEntry(_LogEntry entry) => '${entry.time}  ${entry.level}  ${entry.component}  ${entry.message.replaceAll('\n', ' ')}';

  _LogDocument _buildDocument() {
    final lines = <ReEditor.CodeLine>[];
    final errorLines = <int>[];
    String? lastDate;
    var index = 0;

    while (index < _entries.length) {
      final entry = _entries[index];
      if (!_visible(entry)) {
        index++;
        continue;
      }
      if (entry.dateKey != lastDate) {
        lastDate = entry.dateKey;
        lines.add(ReEditor.CodeLine('── ${_formatDate(entry.dateKey)} ──'));
      }
      if (entry.routine) {
        final group = <_LogEntry>[];
        final date = entry.dateKey;
        while (index < _entries.length && _entries[index].routine && _showRoutine && _entries[index].dateKey == date) {
          group.add(_entries[index]);
          index++;
        }
        if (group.isNotEmpty) {
          final summary =
              '⋯ ${group.length} routine ${group.length == 1 ? 'entry' : 'entries'} · ${group.first.time.substring(0, 8)} - ${group.last.time.substring(0, 8)}';
          final children = [for (final routineEntry in group) ReEditor.CodeLine('  · ${_formatEntry(routineEntry)}')];
          if (_expandedKeys.contains(summary)) {
            lines.add(ReEditor.CodeLine(summary));
            lines.addAll(children);
          } else {
            lines.add(ReEditor.CodeLine(summary, children));
          }
        }
        continue;
      }

      if (entry.level == 'E') errorLines.add(lines.length);
      final formatted = _formatEntry(entry);
      if (entry.level == 'E' && entry.stackLines.isNotEmpty) {
        final children = [for (final stackLine in entry.stackLines) ReEditor.CodeLine('└ $stackLine')];
        if (_expandedKeys.contains(formatted)) {
          lines.add(ReEditor.CodeLine(formatted));
          lines.addAll(children);
        } else {
          lines.add(ReEditor.CodeLine(formatted, children));
        }
      } else {
        lines.add(ReEditor.CodeLine(formatted));
        if (entry.stackLines.isNotEmpty) {
          for (final stackLine in entry.stackLines) {
            lines.add(ReEditor.CodeLine('└ $stackLine'));
          }
        }
      }
      index++;
    }

    return _LogDocument(lines: lines, errorLines: errorLines);
  }

  void _captureExpansionState() {
    final lines = controller.codeLines;
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.chunkParent) {
        _expandedKeys.remove(line.text);
        continue;
      }
      if (line.text.startsWith('└ ') || line.text.startsWith('  · ')) continue;
      if (i + 1 < lines.length) {
        final next = lines[i + 1];
        if (next.text.startsWith('└ ') || (line.text.startsWith('⋯ ') && next.text.startsWith('  · '))) {
          _expandedKeys.add(line.text);
        }
      }
    }
  }

  void _applyFilterChange(VoidCallback change) {
    _captureExpansionState();
    setState(() {
      change();
      _document = _buildDocument();
    });
    controller.codeLines = ReEditor.CodeLines.of(_document.lines);
    controller.forceRepaint();
    if (verticalController.hasClients) verticalController.jumpTo(0);
    _onIndicatorChanged();
  }

  int? _nextErrorLine() {
    final lines = controller.codeLines;
    final errors = <int>[];
    for (var i = 0; i < lines.length; i++) {
      if (_errorLinePattern.hasMatch(lines[i].text)) errors.add(i);
    }
    if (errors.isEmpty) return null;
    final paragraphs = _indicatorNotifier?.value?.paragraphs;
    if (paragraphs == null || paragraphs.isEmpty) return errors.first;
    final lastVisible = paragraphs.last.index;
    for (final line in errors) {
      if (line > lastVisible) return line;
    }
    return null;
  }

  void _attachIndicator(ReEditor.CodeIndicatorValueNotifier notifier) {
    if (identical(_indicatorNotifier, notifier)) return;
    _indicatorNotifier?.removeListener(_onIndicatorChanged);
    _indicatorNotifier = notifier;
    notifier.addListener(_onIndicatorChanged);
    _onIndicatorChanged();
  }

  void _onIndicatorChanged() {
    if (_indicatorRefreshScheduled) return;
    _indicatorRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _indicatorRefreshScheduled = false;
      if (!mounted) return;
      final canJump = _nextErrorLine() != null;
      if (canJump != _canJump) setState(() => _canJump = canJump);
    });
  }

  void _jumpToNextError() {
    final lineIndex = _nextErrorLine();
    if (lineIndex == null || lineIndex >= controller.codeLines.length) return;
    controller.selection = ReEditor.CodeLineSelection.collapsed(index: lineIndex, offset: 0);
    controller.makeCursorCenterIfInvisible();
  }

  TextSpan _buildSpan({
    required BuildContext context,
    required int index,
    required ReEditor.CodeLine codeLine,
    required TextSpan textSpan,
    required TextStyle style,
  }) {
    final text = codeLine.text;
    if (text.startsWith('── ')) {
      return TextSpan(
        text: text,
        style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
      );
    }
    if (text.startsWith('⋯ ')) {
      return TextSpan(
        text: text,
        style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
      );
    }
    if (text.startsWith('└ ') || text.startsWith('  · ')) {
      return TextSpan(
        text: text,
        style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontFamily: 'RobotoMono'),
      );
    }
    final match = RegExp(r'^(\d{2}:\d{2}:\d{2}\.\d{3})\s+([IEWDVT])\s+(\S+)\s+(.*)$').firstMatch(text);
    if (match == null) {
      return TextSpan(text: text, style: style);
    }
    final level = match.group(2)!;
    final levelColour = switch (level) {
      'E' => context.colours.tertiaryNegative,
      'W' => context.colours.tertiaryWarning,
      'I' => context.colours.tertiaryPositive,
      _ => context.colours.secondaryLight,
    };
    final message = match.group(4)!;
    final messageStyle = TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500, fontFamily: 'RobotoMono');
    final spans = <InlineSpan>[
      TextSpan(
        text: match.group(1),
        style: TextStyle(color: context.colours.tertiaryInfo.withAlpha(190), fontSize: textXS, fontWeight: FontWeight.bold, fontFamily: 'Roboto'),
      ),
      const TextSpan(text: '  '),
      TextSpan(
        text: level,
        style: TextStyle(color: levelColour, fontSize: textXS, fontWeight: FontWeight.w900, fontFamily: 'Roboto'),
      ),
      const TextSpan(text: '  '),
      TextSpan(
        text: match.group(3),
        style: TextStyle(color: context.colours.primaryPositive, fontSize: textSM, fontWeight: FontWeight.bold, fontFamily: 'Roboto'),
      ),
      const TextSpan(text: '  '),
      TextSpan(text: message, style: messageStyle),
    ];
    return TextSpan(children: spans);
  }

  Widget _filterChip(
    BuildContext context, {
    required String label,
    required int count,
    required bool selected,
    required Color colour,
    required VoidCallback onTap,
  }) => TextButton(
    onPressed: onTap,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(selected ? colour.withAlpha(40) : context.colours.tertiaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXXXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(cornerRadiusMax),
          side: selected ? BorderSide.none : BorderSide(color: context.colours.tertiaryLight.withAlpha(90), width: 1.5),
        ),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FaIcon(
          selected ? FontAwesomeIcons.solidCircleCheck : FontAwesomeIcons.circle,
          size: textSM,
          color: selected ? colour : context.colours.tertiaryLight,
        ),
        SizedBox(width: spaceXXXS),
        Text(
          '${label.toUpperCase()} $count',
          style: TextStyle(color: selected ? colour : context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );

  Widget _buildJumpButton(BuildContext context) {
    final enabled = _canJump;
    final background = enabled ? context.colours.secondaryNegative : context.colours.tertiaryDark;
    final foreground = enabled ? context.colours.primaryLight : context.colours.tertiaryLight;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: background,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        elevation: enabled ? 6 : 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? _jumpToNextError : null,
          borderRadius: BorderRadius.all(cornerRadiusMD),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spaceMD + spaceXS, vertical: spaceSM + spaceXS),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(FontAwesomeIcons.arrowDown, size: textMD, color: foreground),
                SizedBox(width: spaceXS),
                Text(
                  context.t.jumpToNextError.toUpperCase(),
                  style: TextStyle(color: foreground, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    final errors = _countLevel('E');
    final warnings = _countLevel('W');
    final info = _countLevel('I');
    final debug = _countLevel('D') + _countLevel('V') + _countLevel('T');
    final routine = _countRoutine;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spaceSM),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _filterChip(
              context,
              label: context.t.logLevelErrors,
              count: errors,
              selected: _showErrors,
              colour: context.colours.tertiaryNegative,
              onTap: () => _applyFilterChange(() => _showErrors = !_showErrors),
            ),
            SizedBox(width: spaceXS),
            _filterChip(
              context,
              label: context.t.logLevelWarnings,
              count: warnings,
              selected: _showWarnings,
              colour: context.colours.tertiaryWarning,
              onTap: () => _applyFilterChange(() => _showWarnings = !_showWarnings),
            ),
            SizedBox(width: spaceXS),
            _filterChip(
              context,
              label: context.t.logLevelInfo,
              count: info,
              selected: _showInfo,
              colour: context.colours.tertiaryInfo,
              onTap: () => _applyFilterChange(() => _showInfo = !_showInfo),
            ),
            SizedBox(width: spaceXS),
            _filterChip(
              context,
              label: context.t.logLevelRoutine,
              count: routine,
              selected: _showRoutine,
              colour: context.colours.tertiaryInfo,
              onTap: () => _applyFilterChange(() => _showRoutine = !_showRoutine),
            ),
            SizedBox(width: spaceXS),
            _filterChip(
              context,
              label: context.t.logLevelDebug,
              count: debug,
              selected: _showDebug,
              colour: context.colours.secondaryLight,
              onTap: () => _applyFilterChange(() => _showDebug = !_showDebug),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languages = (extensionToLanguageMap["txt"]!).map((key, value) => MapEntry(key, ReEditor.CodeHighlightThemeMode(mode: value)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildToolbar(context),
        SizedBox(height: spaceXS),
        Expanded(
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusMD), color: context.colours.tertiaryDark),
            margin: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
            clipBehavior: Clip.hardEdge,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(right: spaceXS, top: spaceXXXXS),
                    child: _document.lines.isEmpty
                        ? Center(
                            child: Text(
                              _entries.isEmpty ? context.t.noLogEntries : context.t.noMatchingLogEntries,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                            ),
                          )
                        : ReEditor.CodeEditor(
                            controller: controller,
                            scrollController: ReEditor.CodeScrollController(
                              verticalScroller: verticalController,
                              horizontalScroller: horizontalController,
                            ),
                            wordWrap: true,
                            scrollbarBuilder: (context, child, details) {
                              if (details.direction != AxisDirection.down) {
                                return Scrollbar(controller: details.controller, scrollbarOrientation: ScrollbarOrientation.bottom, child: child);
                              }
                              return AnimatedBuilder(
                                animation: thumbAnimationController,
                                builder: (context, _) {
                                  final double t = Curves.easeOut.transform(thumbAnimationController.value);
                                  return _ThumbAwareScrollbar(
                                    onThumbPressChanged: (pressed) {
                                      if (pressed) {
                                        thumbAnimationController.forward();
                                      } else {
                                        thumbAnimationController.reverse();
                                      }
                                    },
                                    controller: details.controller,
                                    scrollbarOrientation: ScrollbarOrientation.right,
                                    thumbVisibility: true,
                                    interactive: true,
                                    thickness: spaceXS + (spaceMD - spaceXS) * t,
                                    radius: cornerRadiusSM,
                                    minThumbLength: spaceLG,
                                    thumbColor: Color.lerp(context.colours.secondaryLight, context.colours.primaryInfo, t),
                                    child: child,
                                  );
                                },
                                child: child,
                              );
                            },
                            chunkAnalyzer: const _LogChunkAnalyzer(),
                            style: ReEditor.CodeEditorStyle(
                              textColor: context.colours.tertiaryLight,
                              fontSize: textMD,
                              fontFamily: "RobotoMono",
                              codeTheme: ReEditor.CodeHighlightTheme(
                                languages: languages,
                                theme: {
                                  'root': TextStyle(color: context.colours.primaryLight),
                                  'comment': TextStyle(color: context.colours.secondaryLight),
                                  'quote': TextStyle(color: context.colours.tertiaryInfo),
                                  'variable': TextStyle(color: context.colours.secondaryWarning),
                                  'template-variable': TextStyle(color: context.colours.secondaryWarning),
                                  'tag': TextStyle(color: context.colours.secondaryWarning),
                                  'name': TextStyle(color: context.colours.secondaryWarning),
                                  'selector-id': TextStyle(color: context.colours.secondaryWarning),
                                  'selector-class': TextStyle(color: context.colours.secondaryWarning),
                                  'regexp': TextStyle(color: context.colours.secondaryWarning),
                                  'number': TextStyle(color: context.colours.primaryWarning),
                                  'built_in': TextStyle(color: context.colours.primaryWarning),
                                  'builtin-name': TextStyle(color: context.colours.primaryWarning),
                                  'literal': TextStyle(color: context.colours.primaryWarning),
                                  'type': TextStyle(color: context.colours.primaryWarning),
                                  'params': TextStyle(color: context.colours.primaryWarning),
                                  'meta': TextStyle(color: context.colours.primaryWarning),
                                  'link': TextStyle(color: context.colours.primaryWarning),
                                  'attribute': TextStyle(color: context.colours.tertiaryInfo),
                                  'string': TextStyle(color: context.colours.primaryPositive),
                                  'symbol': TextStyle(color: context.colours.primaryPositive),
                                  'bullet': TextStyle(color: context.colours.primaryPositive),
                                  'title': TextStyle(color: context.colours.tertiaryInfo, fontWeight: FontWeight.w500),
                                  'section': TextStyle(color: context.colours.tertiaryInfo, fontWeight: FontWeight.w500),
                                  'keyword': TextStyle(color: context.colours.tertiaryNegative),
                                  'selector-tag': TextStyle(color: context.colours.tertiaryNegative),
                                  'emphasis': TextStyle(fontStyle: FontStyle.italic),
                                  'strong': TextStyle(fontWeight: FontWeight.bold),
                                  'logRoot': TextStyle(color: context.colours.primaryLight, fontFamily: "Roboto"),
                                  'logComment': TextStyle(color: context.colours.secondaryLight, fontFamily: "Roboto"),
                                  'logDate': TextStyle(color: context.colours.tertiaryInfo.withAlpha(170), fontFamily: "Roboto"),
                                  'logTime': TextStyle(color: context.colours.tertiaryInfo, fontFamily: "Roboto"),
                                  'logLevel': TextStyle(color: context.colours.tertiaryPositive, fontFamily: "Roboto"),
                                  'logComponent': TextStyle(color: context.colours.primaryPositive, fontFamily: "Roboto"),
                                  'logError': TextStyle(color: context.colours.tertiaryNegative, fontFamily: "Roboto"),
                                  'diffRoot': TextStyle(color: context.colours.tertiaryLight),
                                  'diffHunkHeader': TextStyle(
                                    backgroundColor: context.colours.tertiaryDark,
                                    color: context.colours.tertiaryLight,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: "Roboto",
                                  ),
                                  'eof': TextStyle(
                                    backgroundColor: context.colours.tertiaryDark,
                                    color: context.colours.tertiaryLight,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: "Roboto",
                                  ),
                                  'diffHide': TextStyle(wordSpacing: 0, fontSize: 0, fontFamily: "Roboto"),
                                  'addition': TextStyle(color: context.colours.tertiaryPositive, fontWeight: FontWeight.w400),
                                  'deletion': TextStyle(color: context.colours.tertiaryNegative, fontWeight: FontWeight.w400),
                                },
                              ),
                            ),
                            readOnly: true,
                            showCursorWhenReadOnly: true,
                            toolbarController: _LogContextMenuControllerImpl(true),
                            indicatorBuilder: (context, editingController, chunkController, notifier) {
                              _attachIndicator(notifier);
                              return Row(
                                children: [ReEditor.DefaultCodeChunkIndicator(width: 20, controller: chunkController, notifier: notifier)],
                              );
                            },
                          ),
                  ),
                ),
                if (_document.errorLines.isNotEmpty) Positioned(right: spaceMD, bottom: spaceMD, child: _buildJumpButton(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Route<void> createLogsPageRoute(List<String> paths, {List<(String, String)> deviceInfoEntries = const []}) => PageRouteBuilder<void>(
  pageBuilder: (context, animation, secondaryAnimation) => LogsPage(paths: paths, deviceInfoEntries: deviceInfoEntries),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: Curves.ease));
    return SlideTransition(position: animation.drive(tween), child: child);
  },
);
