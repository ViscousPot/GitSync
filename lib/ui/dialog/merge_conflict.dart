import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/gitsync_service.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/main.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mmap2/mmap2.dart';
import 'package:mmap2_flutter/mmap2_flutter.dart';
import 'package:open_file/open_file.dart';
import '../../../constant/dimens.dart';

typedef SelectedLine = ({bool isLocal, int lineIndex});

final demoConflictSections = [
  (
    0,
    """
$conflictStart HEAD.txt
- Flashlight
$conflictSeparator
- Headlamp
$conflictEnd 77976da35a11db4580b80ae27e8d65caf5208086:gear-update.txt
""",
  ),
  (1, "- First aid kit"),
  (2, "- Map & compass"),
  (3, ""),
  (4, "## Clothing"),
  (5, "- Waterproof jacket"),
  (6, "- Extra socks"),
  (7, "- Hat and gloves"),
  (8, ""),
  (9, "## Food"),
  (10, "- Trail mix"),
  (11, "- Instant noodles"),
  (12, "- Granola bars"),
  (13, "- Water bottles"),
  (14, ""),
  (15, "## Misc"),
  (16, "- Matches/lighter"),
  (17, "- Pocket knife"),
  (18, "- Notebook & pen"),
];

Future<void> showDialog(
  BuildContext parentContext,
  List<(String, GitManagerRs.ConflictType)> originalConflictingPaths, {
  Future<void> Function(Route<void> route)? pushRoute,
}) async {
  try {
    await Logger.notificationsPlugin.cancel(mergeConflictNotificationId);
  } catch (e) {
    print(e);
  }

  final clientModeEnabled = await uiSettingsManager.getClientModeEnabled();
  final syncMessage = await uiSettingsManager.getSyncMessage();
  final editorLineWrap = await repoManager.getBool(StorageKey.repoman_editorLineWrap);
  MmapFlutter.initialize();
  if (!parentContext.mounted) return;

  final route = PageRouteBuilder<void>(
    settings: const RouteSettings(name: "merge_conflict"),
    transitionDuration: animMedium,
    reverseTransitionDuration: animMedium,
    pageBuilder: (_, _, _) => MergeConflictPage(
      conflictingPaths: originalConflictingPaths,
      clientModeEnabled: clientModeEnabled,
      syncMessage: syncMessage,
      editorLineWrap: editorLineWrap,
    ),
    transitionsBuilder: (_, animation, _, child) => SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.ease)),
      child: child,
    ),
  );
  if (pushRoute != null) {
    await pushRoute(route);
  } else {
    await Navigator.of(parentContext, rootNavigator: true).push<void>(route);
  }
}

class MergeConflictPage extends ConsumerStatefulWidget {
  const MergeConflictPage({
    super.key,
    required this.conflictingPaths,
    required this.clientModeEnabled,
    required this.syncMessage,
    required this.editorLineWrap,
  });

  final List<(String, GitManagerRs.ConflictType)> conflictingPaths;
  final bool clientModeEnabled;
  final String syncMessage;
  final bool editorLineWrap;

  @override
  ConsumerState<MergeConflictPage> createState() => _MergeConflictPageState();
}

class _MergeConflictPageState extends ConsumerState<MergeConflictPage> {
  final _commitMessageController = TextEditingController();
  final _scrollController = ScrollController();
  late final List<(String, GitManagerRs.ConflictType)> _conflictingPaths = [...widget.conflictingPaths];
  late final List<(String, GitManagerRs.ConflictType)> _originalConflictingPaths = [...widget.conflictingPaths];
  final Map<int, Set<SelectedLine>> _selectedLines = {};
  final Set<String> _resolvedFiles = {};

  List<(int, String)> _conflictSections = [];
  int _conflictIndex = 0;
  bool _updating = false;
  bool _loadingSections = true;
  bool _isMerging = false;
  bool _isAborting = false;
  bool _isResolvingConflict = false;
  Mmap? _writeMmap;

  @override
  void initState() {
    super.initState();
    _updateConflictSections();
  }

  @override
  void dispose() {
    _closeMmap();
    _commitMessageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _isLandscape => MediaQuery.orientationOf(context) == Orientation.landscape;
  bool get _currentHasConflict => _conflictSections.any((section) => section.$2.contains(conflictStart));
  bool get _allFilesResolved => !_loadingSections && _conflictingPaths.isNotEmpty && List.generate(_conflictingPaths.length, _fileHasConflict).every((value) => !value);
  bool get _hasOtherUnresolved => List.generate(_conflictingPaths.length, _fileHasConflict).asMap().entries.any((entry) => entry.key != _conflictIndex && entry.value);

  bool _fileHasConflict(int index) {
    if (index == _conflictIndex) return _currentHasConflict;
    return !_resolvedFiles.contains(_conflictingPaths[index].$1);
  }

  int? _nextUnresolvedIndex() {
    for (var offset = 1; offset < _conflictingPaths.length; offset++) {
      final candidate = (_conflictIndex + offset) % _conflictingPaths.length;
      if (_fileHasConflict(candidate)) return candidate;
    }
    return null;
  }

  void _mapFile(String filePath) {
    _writeMmap?.close();
    _writeMmap = null;
    try {
      _writeMmap = Mmap.fromFile(filePath, mode: AccessMode.write);
    } catch (_) {}
  }

  void _closeMmap() {
    _writeMmap?.sync();
    _writeMmap?.close();
    _writeMmap = null;
  }

  Future<void> _updateConflictSections() async {
    if (_updating) return;
    _updating = true;
    _selectedLines.clear();
    try {
      if (_conflictingPaths.isEmpty) {
        if (mounted) {
          setState(() {
            _conflictSections = [];
            _loadingSections = false;
          });
        }
        return;
      }
      if (demo) {
        if (mounted) {
          setState(() {
            _conflictSections = demoConflictSections;
            _loadingSections = false;
          });
        }
        return;
      }

      final bookmarkPath = await uiSettingsManager.getString(StorageKey.setman_gitDirPath);
      if (bookmarkPath.isEmpty) {
        if (mounted) setState(() => _loadingSections = false);
        return;
      }

      final currentPath = _conflictingPaths[_conflictIndex].$1;
      await useDirectory(bookmarkPath, (bookmarkPath) async => await uiSettingsManager.setGitDirPath(bookmarkPath, true), (path) async {
        final filePath = "$path/$currentPath";
        _closeMmap();
        _mapFile(filePath);
        if (_writeMmap == null) return;

        final conflictStringSections = <String>[];
        final lines = utf8.decode(_writeMmap!.writableData, allowMalformed: true).split('\n');
        final conflictBuffer = StringBuffer();
        var inConflict = false;

        for (final line in lines) {
          if (line.trim().startsWith(conflictStart)) {
            inConflict = true;
            conflictBuffer.writeln(line);
          } else if (line.trim().startsWith(conflictEnd)) {
            conflictBuffer.writeln(line);
            conflictStringSections.add(conflictBuffer.toString());
            conflictBuffer.clear();
            inConflict = false;
          } else if (inConflict) {
            conflictBuffer.writeln(line);
          } else {
            conflictStringSections.add(line);
          }
        }
        if (conflictBuffer.isNotEmpty) conflictStringSections.add(conflictBuffer.toString());

        final sections = conflictStringSections.indexed.toList();
        final hasConflict = sections.any((section) => section.$2.contains(conflictStart));
        if (!mounted) return;
        setState(() {
          _conflictSections = sections;
          _loadingSections = false;
          if (hasConflict) {
            _resolvedFiles.remove(currentPath);
          } else {
            _resolvedFiles.add(currentPath);
          }
        });
      });
    } catch (e) {
      print(e);
      if (mounted) setState(() => _loadingSections = false);
    } finally {
      _updating = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _refreshConflictSectionIndices() async {
    if (demo || _conflictingPaths.isEmpty) {
      if (mounted) {
        setState(() {
          _conflictSections = _conflictSections.indexed.map((entry) => (entry.$1, entry.$2.$2)).toList();
        });
      }
      return;
    }
    final bookmarkPath = await uiSettingsManager.getString(StorageKey.setman_gitDirPath);
    if (bookmarkPath.isEmpty) return;
    final currentPath = _conflictingPaths[_conflictIndex].$1;
    await useDirectory(bookmarkPath, (bookmarkPath) async => await uiSettingsManager.setGitDirPath(bookmarkPath, true), (path) async {
      final filePath = "$path/$currentPath";
      final text = _conflictSections.map((section) => section.$2).join('\n');
      final newBytes = Uint8List.fromList(utf8.encode(text));

      if (_writeMmap != null && _writeMmap!.isOpen) {
        if (newBytes.length != _writeMmap!.writableData.length) {
          File(filePath).writeAsStringSync(text);
          _mapFile(filePath);
        } else {
          _writeMmap!.writableData.setAll(0, newBytes);
          _writeMmap!.sync();
        }
      } else {
        File(filePath).writeAsStringSync(text);
      }

      final hasConflict = _conflictSections.any((section) => section.$2.contains(conflictStart));
      if (mounted) {
        setState(() {
          _conflictSections = _conflictSections.indexed.map((entry) => (entry.$1, entry.$2.$2)).toList();
          if (hasConflict) {
            _resolvedFiles.remove(currentPath);
          } else {
            _resolvedFiles.add(currentPath);
          }
        });
      }
    });
  }

  ({List<String> local, List<String> remote}) _parseConflict(String text) {
    final lines = text.split('\n');
    final startIndex = lines.indexWhere((line) => line.contains(conflictStart));
    final midIndex = lines.indexWhere((line) => line.contains(conflictSeparator));
    final endIndex = lines.indexWhere((line) => line.contains(conflictEnd));
    if (startIndex < 0 || midIndex < 0 || endIndex < 0) {
      return (local: [text], remote: <String>[]);
    }
    return (local: lines.sublist(startIndex + 1, midIndex), remote: lines.sublist(midIndex + 1, endIndex));
  }

  Future<void> _resolveSectionAt(int sectionIndex, String mode) async {
    if (_isResolvingConflict || sectionIndex < 0 || sectionIndex >= _conflictSections.length) return;
    final section = _conflictSections[sectionIndex];
    final parsed = _parseConflict(section.$2);
    final replacement = switch (mode) {
      'local' => parsed.local,
      'remote' => parsed.remote,
      _ => [...parsed.local, ...parsed.remote],
    };
    setState(() {
      _isResolvingConflict = true;
      _selectedLines.remove(section.$1);
      _conflictSections.removeAt(sectionIndex);
      _conflictSections.insertAll(sectionIndex, replacement.indexed.map((line) => (0, line.$2)).toList());
    });
    await _refreshConflictSectionIndices();
    if (!mounted) return;
    setState(() => _isResolvingConflict = false);
  }

  Future<void> _resolveAll(String mode) async {
    if (_isResolvingConflict || _isMerging) return;
    setState(() => _isResolvingConflict = true);
    _selectedLines.clear();
    for (var index = _conflictSections.length - 1; index >= 0; index--) {
      if (!_conflictSections[index].$2.contains(conflictStart)) continue;
      final parsed = _parseConflict(_conflictSections[index].$2);
      final replacement = switch (mode) {
        'local' => parsed.local,
        'remote' => parsed.remote,
        _ => [...parsed.local, ...parsed.remote],
      };
      _conflictSections.removeAt(index);
      _conflictSections.insertAll(index, replacement.indexed.map((line) => (0, line.$2)).toList());
    }
    await _refreshConflictSectionIndices();
    if (!mounted) return;
    setState(() => _isResolvingConflict = false);
  }

  Future<void> _keepSelected(int sectionIndex) async {
    if (_isResolvingConflict || sectionIndex < 0 || sectionIndex >= _conflictSections.length) return;
    final section = _conflictSections[sectionIndex];
    final selected = _selectedLines[section.$1];
    if (selected == null || selected.isEmpty) return;
    final parsed = _parseConflict(section.$2);
    final kept = <String>[];
    for (final item in selected.where((line) => line.isLocal).toList()..sort((a, b) => a.lineIndex.compareTo(b.lineIndex))) {
      if (item.lineIndex < parsed.local.length) kept.add(parsed.local[item.lineIndex]);
    }
    for (final item in selected.where((line) => !line.isLocal).toList()..sort((a, b) => a.lineIndex.compareTo(b.lineIndex))) {
      if (item.lineIndex < parsed.remote.length) kept.add(parsed.remote[item.lineIndex]);
    }
    setState(() {
      _isResolvingConflict = true;
      _conflictSections.removeAt(sectionIndex);
      _conflictSections.insertAll(sectionIndex, kept.indexed.map((line) => (0, line.$2)).toList());
      _selectedLines.clear();
    });
    await _refreshConflictSectionIndices();
    if (!mounted) return;
    setState(() => _isResolvingConflict = false);
  }

  void _toggleLineSelection(int sectionKey, bool isLocal, int lineIndex) {
    final key = (isLocal: isLocal, lineIndex: lineIndex);
    final selected = _selectedLines.putIfAbsent(sectionKey, () => {});
    if (!selected.remove(key)) selected.add(key);
    if (selected.isEmpty) _selectedLines.remove(sectionKey);
    setState(() {});
  }

  void _clearSelection(int sectionKey) {
    setState(() => _selectedLines.remove(sectionKey));
  }

  Future<void> _selectFile(int index) async {
    if (_isMerging || _isAborting || _updating) return;
    if (index == _conflictIndex || index < 0 || index >= _conflictingPaths.length) return;
    setState(() {
      _conflictIndex = index;
      _selectedLines.clear();
      _conflictSections = [];
      _loadingSections = true;
    });
    await _updateConflictSections();
    if (mounted && _scrollController.hasClients) _scrollController.jumpTo(0);
  }

  Future<void> _goToFile(int delta) async {
    final next = (_conflictIndex + delta).clamp(0, _conflictingPaths.length - 1);
    await _selectFile(next);
  }

  String _padNumber(int number) {
    final targetLength = _conflictSections.length.toString().length;
    return number.toString().padLeft(targetLength, '0');
  }

  Future<void> _abort() async {
    if (_isMerging || _isAborting) return;
    setState(() => _isAborting = true);
    _closeMmap();
    await runGitOperation(LogType.AbortMerge, (event) => event);
    if (!mounted) return;
    setState(() => _isAborting = false);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Future<void> _mergeOrNext() async {
    if (_isMerging || _isAborting || _isResolvingConflict || _currentHasConflict) return;
    if (_allFilesResolved) {
      setState(() => _isMerging = true);
      _closeMmap();
      FlutterBackgroundService().invoke(GitsyncService.MERGE, {
        COMMIT_MESSAGE: _commitMessageController.text.isEmpty ? widget.syncMessage : _commitMessageController.text,
        CONFLICTING_PATHS: _originalConflictingPaths.map((path) => path.$1).join(conflictSeparator),
      });
      return;
    }
    final next = _nextUnresolvedIndex();
    if (next != null) await _selectFile(next);
  }

  Future<void> _generateCommitMessage() async {
    final buffer = StringBuffer('Merge conflict resolution.\n\nConflicting files:\n');
    for (final path in _originalConflictingPaths) {
      buffer.writeln('- ${path.$1}');
      final diff = await GitManager.getWorkdirFileDiff(path.$1);
      if (diff != null && diff.lines.isNotEmpty) {
        buffer.writeln('+${diff.insertions}/-${diff.deletions}');
        for (final line in diff.lines) {
          if (buffer.length > 4000) break;
          if (line.origin == 'H') {
            buffer.writeln(line.content);
          } else {
            buffer.writeln('${line.origin}${line.content}');
          }
        }
      }
      buffer.writeln();
      if (buffer.length > 4000) break;
    }
    final result = await aiComplete(
      systemPrompt: "Generate a merge conflict resolution commit message. Output only the commit message, nothing else.",
      userPrompt: buffer.toString(),
    );
    if (result != null && mounted) {
      setState(() => _commitMessageController.text = result.trim());
    }
  }

  Future<void> _openCurrentFile() async {
    if (_conflictingPaths.isEmpty) return;
    final dirPath = (await uiSettingsManager.getGitDirPath())?.$2;
    if (dirPath == null) return;
    await OpenFile.open("$dirPath/${_conflictingPaths[_conflictIndex].$1}");
  }

  Widget _smallOutlineButton(BuildContext context, {required String label, required Color colour, required VoidCallback? onPressed}) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(Colors.transparent),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: WidgetStatePropertyAll(EdgeInsets.zero),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide(color: colour, width: 1.5)),
      ),
    ),
    child: Text(label.toUpperCase(), style: TextStyle(color: colour, fontWeight: FontWeight.bold, fontSize: textXS)),
  );

  Widget _filledSmallButton(BuildContext context, {required String label, required Color background, required VoidCallback? onPressed}) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(background),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: WidgetStatePropertyAll(EdgeInsets.zero),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(color: context.colours.secondaryDark, fontWeight: FontWeight.bold, fontSize: textXS),
    ),
  );

  Widget _conflictLine(BuildContext context, {required int sectionKey, required bool isLocal, required int lineIndex, required String line, required String lineNumber}) {
    final colour = isLocal ? context.colours.tertiaryInfo : context.colours.tertiaryWarning;
    final selected = _selectedLines[sectionKey]?.contains((isLocal: isLocal, lineIndex: lineIndex)) ?? false;
    return GestureDetector(
      onTap: () => _toggleLineSelection(sectionKey, isLocal, lineIndex),
      child: Container(
        color: selected ? colour.withValues(alpha: 0.25) : Colors.transparent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lineNumber, style: TextStyle(color: colour, fontSize: textMD, fontWeight: FontWeight.bold)),
            SizedBox(width: spaceSM),
            Expanded(
              child: Text(
                line.trim(),
                style: TextStyle(color: colour, fontSize: textMD, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                maxLines: widget.editorLineWrap ? null : 1,
                overflow: widget.editorLineWrap ? null : TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, int index) {
    if (index < 0 || index >= _conflictSections.length) return SizedBox.shrink();
    final item = _conflictSections[index];
    if (item.$2.contains(conflictStart)) {
      final parsed = _parseConflict(item.$2);
      final sectionKey = item.$1;
      final hasSelection = _selectedLines.containsKey(sectionKey) && _selectedLines[sectionKey]!.isNotEmpty;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: spaceSM, top: spaceSM),
            child: Text(
              context.t.keepChanges.toUpperCase(),
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: spaceXXS),
          if (hasSelection)
            Row(
              children: [
                Expanded(
                  child: _filledSmallButton(
                    context,
                    label: context.t.clearSelection,
                    background: context.colours.tertiaryDark,
                    onPressed: _isResolvingConflict ? null : () => _clearSelection(sectionKey),
                  ),
                ),
                SizedBox(width: spaceXXS),
                Expanded(
                  child: _filledSmallButton(
                    context,
                    label: context.t.keepSelected,
                    background: context.colours.tertiaryPositive,
                    onPressed: _isResolvingConflict ? null : () => _keepSelected(index),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _filledSmallButton(
                    context,
                    label: context.t.current,
                    background: context.colours.tertiaryInfo,
                    onPressed: _isResolvingConflict ? null : () => _resolveSectionAt(index, 'local'),
                  ),
                ),
                SizedBox(width: spaceXXS),
                Expanded(
                  child: _filledSmallButton(
                    context,
                    label: context.t.both,
                    background: context.colours.tertiaryLight,
                    onPressed: _isResolvingConflict ? null : () => _resolveSectionAt(index, 'both'),
                  ),
                ),
                SizedBox(width: spaceXXS),
                Expanded(
                  child: _filledSmallButton(
                    context,
                    label: context.t.incoming,
                    background: context.colours.tertiaryWarning,
                    onPressed: _isResolvingConflict ? null : () => _resolveSectionAt(index, 'remote'),
                  ),
                ),
              ],
            ),
          SizedBox(height: spaceXS),
          for (final line in parsed.local.indexed)
            _conflictLine(
              context,
              sectionKey: sectionKey,
              isLocal: true,
              lineIndex: line.$1,
              line: line.$2,
              lineNumber: _padNumber(sectionKey + line.$1 + 1),
            ),
          for (final line in parsed.remote.indexed)
            _conflictLine(
              context,
              sectionKey: sectionKey,
              isLocal: false,
              lineIndex: line.$1,
              line: line.$2,
              lineNumber: _padNumber(sectionKey + line.$1 + 1),
            ),
          SizedBox(height: spaceSM),
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spaceXXXXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _padNumber(item.$1 + 1),
            style: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Text(
              item.$2.trim(),
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textMD, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
              maxLines: widget.editorLineWrap ? null : 1,
              overflow: widget.editorLineWrap ? null : TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: spaceXXXS, right: spaceXS),
    child: SizedBox(
      height: 44,
      child: Row(
        children: [
          IconButton(
            onPressed: _isMerging || _isAborting ? null : () => Navigator.of(context).maybePop(),
            style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap, padding: WidgetStatePropertyAll(EdgeInsets.all(spaceXS))),
            constraints: BoxConstraints(),
            icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXS),
              child: Text(
                context.t.mergeConflict.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(width: spaceLG),
        ],
      ),
    ),
  );

  Widget _buildCommitField(BuildContext context) {
    final aiEnabled = ref.watch(aiFeaturesEnabledProvider).valueOrNull ?? true;
    return AiWandField(
      multiline: true,
      enabled: _conflictingPaths.isNotEmpty && !_isMerging,
      onPressed: _generateCommitMessage,
      child: TextField(
        contextMenuBuilder: globalContextMenuBuilder,
        controller: _commitMessageController,
        maxLines: null,
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textMD),
        decoration: InputDecoration(
          fillColor: context.colours.secondaryDark,
          filled: true,
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
          hintText: widget.syncMessage,
          hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
          isCollapsed: true,
          label: Text(
            context.t.commitMessage.toUpperCase(),
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding: EdgeInsets.only(left: spaceMD, right: aiEnabled ? spaceXL : spaceMD, top: spaceSM, bottom: spaceSM),
          isDense: true,
        ),
        onChanged: (_) {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _buildFileToolbar(BuildContext context, {required bool showArrows}) => Row(
    children: [
      Expanded(
        child: TextButton.icon(
          onPressed: _isMerging || _isAborting ? null : _openCurrentFile,
          style: ButtonStyle(
            alignment: Alignment.centerLeft,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
          ),
          icon: FaIcon(FontAwesomeIcons.squareArrowUpRight, color: context.colours.primaryLight, size: textMD),
          label: Text(
            _conflictingPaths.isEmpty ? "-" : _conflictingPaths[_conflictIndex].$1.split('/').last.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      if (showArrows) ...[
        SizedBox(width: spaceXXS),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous file',
              onPressed: _conflictIndex > 0 && !_isMerging && !_isAborting && !_updating ? () => _goToFile(-1) : null,
              icon: FaIcon(FontAwesomeIcons.caretLeft),
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
              ),
              color: context.colours.primaryLight,
              disabledColor: context.colours.tertiaryLight,
              iconSize: textSM,
            ),
            SizedBox(width: spaceXS),
            IconButton(
              tooltip: 'Next file',
              onPressed: _conflictIndex < _conflictingPaths.length - 1 && !_isMerging && !_isAborting && !_updating ? () => _goToFile(1) : null,
              icon: FaIcon(FontAwesomeIcons.caretRight),
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
              ),
              color: context.colours.primaryLight,
              disabledColor: context.colours.tertiaryLight,
              iconSize: textSM,
            ),
          ],
        ),
      ],
    ],
  );

  Widget _buildResolveAll(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: spaceXXS, top: spaceXXS),
    child: Row(
      children: [
        Text(
          context.t.resolveAll.toUpperCase(),
          style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
        ),
        SizedBox(width: spaceXS),
        Expanded(
          child: _smallOutlineButton(
            context,
            label: context.t.allCurrent,
            colour: context.colours.tertiaryInfo,
            onPressed: _isMerging || _isResolvingConflict ? null : () => _resolveAll('local'),
          ),
        ),
        SizedBox(width: spaceXXS),
        Expanded(
          child: _smallOutlineButton(
            context,
            label: context.t.both,
            colour: context.colours.tertiaryLight,
            onPressed: _isMerging || _isResolvingConflict ? null : () => _resolveAll('both'),
          ),
        ),
        SizedBox(width: spaceXXS),
        Expanded(
          child: _smallOutlineButton(
            context,
            label: context.t.allIncoming,
            colour: context.colours.tertiaryWarning,
            onPressed: _isMerging || _isResolvingConflict ? null : () => _resolveAll('remote'),
          ),
        ),
      ],
    ),
  );

  Widget _buildEditorList(BuildContext context) => Stack(
    children: [
      Padding(
        padding: EdgeInsets.all(spaceXS),
        child: _loadingSections
            ? Center(child: CircularProgressIndicator(color: context.colours.primaryLight))
            : ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.zero,
                itemCount: _conflictSections.length,
                itemBuilder: (context, index) => _section(context, index),
              ),
      ),
      if (_isResolvingConflict)
        Positioned.fill(
          child: Container(
            color: context.colours.secondaryDark.withValues(alpha: 0.7),
            child: Center(child: CircularProgressIndicator(color: context.colours.primaryLight)),
          ),
        ),
    ],
  );

  Widget _buildEditorPanel(BuildContext context, {required bool showArrows}) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusSM), color: context.colours.secondaryDark),
    padding: EdgeInsets.only(left: spaceXXS, right: spaceXXS, bottom: spaceXXS, top: spaceXXXS),
    child: Column(
      children: [
        _buildFileToolbar(context, showArrows: showArrows),
        if (_currentHasConflict) _buildResolveAll(context),
        Expanded(child: _buildEditorList(context)),
      ],
    ),
  );

  Widget _buildFileSidebarRow(BuildContext context, int index) {
    final file = _conflictingPaths[index];
    final selected = index == _conflictIndex;
    final unresolved = _fileHasConflict(index);
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXXXS),
      child: Material(
        color: selected ? context.colours.secondaryInfo.withAlpha(60) : context.colours.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(cornerRadiusSM),
          side: selected ? BorderSide(color: context.colours.tertiaryInfo, width: 1.5) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _isMerging || _isAborting || _updating ? null : () => _selectFile(index),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXS),
              child: Row(
                children: [
                  Expanded(
                    child: ExtendedText(
                      file.$1,
                      maxLines: 1,
                      softWrap: false,
                      overflowWidget: TextOverflowWidget(
                        position: TextOverflowPosition.start,
                        child: Text('…', style: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD)),
                      ),
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
                    ),
                  ),
                  if (!unresolved) ...[
                    SizedBox(width: spaceXS),
                    FaIcon(FontAwesomeIcons.check, size: textSM, color: context.colours.tertiaryPositive),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileSidebar(BuildContext context) {
    final resolved = _conflictingPaths.isNotEmpty ? List.generate(_conflictingPaths.length, _fileHasConflict).where((value) => !value).length : 0;
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusSM), color: context.colours.secondaryDark),
      padding: EdgeInsets.only(left: spaceXXS, right: spaceXXS, bottom: spaceXXS, top: spaceXXXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(left: spaceXS, right: spaceXS, top: spaceXS, bottom: spaceSM),
            child: Row(
              children: [
                Text(
                  context.t.conflictingFiles.toUpperCase(),
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                Text(
                  '$resolved/${_conflictingPaths.length}',
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: _conflictingPaths.length,
              itemBuilder: (context, index) => _buildFileSidebarRow(context, index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final clientMode = widget.clientModeEnabled;
    final canAct = !_loadingSections && !_currentHasConflict && (_allFilesResolved || _hasOtherUnresolved);
    final showNext = !_loadingSections && !_currentHasConflict && !_allFilesResolved && _hasOtherUnresolved;
    final rightLabel = _isMerging
        ? (clientMode ? context.t.merging : context.t.resolving)
        : (showNext ? context.t.next : (clientMode ? context.t.merge : context.t.resolve));
    final leftLabel = clientMode ? context.t.abortMerge : context.t.resolveLater;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: TextButton.icon(
              onPressed: _isMerging || _isAborting || _isResolvingConflict ? null : _abort,
              style: ButtonStyle(
                alignment: Alignment.center,
                backgroundColor: WidgetStatePropertyAll(context.colours.secondaryNegative),
                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
              ),
              icon: _isAborting
                  ? Container(
                      height: textSM,
                      width: textSM,
                      margin: EdgeInsets.only(right: spaceXXXS),
                      child: CircularProgressIndicator(color: context.colours.primaryLight, strokeWidth: 2),
                    )
                  : null,
              label: Text(
                leftLabel.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        SizedBox(width: spaceXS),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: TextButton.icon(
              onPressed: canAct && !_isMerging && !_isAborting && !_isResolvingConflict ? _mergeOrNext : null,
              style: ButtonStyle(
                alignment: Alignment.center,
                backgroundColor: WidgetStatePropertyAll(canAct ? context.colours.primaryPositive : context.colours.tertiaryDark),
                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
              ),
              icon: _isMerging
                  ? Container(
                      height: textSM,
                      width: textSM,
                      margin: EdgeInsets.only(right: spaceXXXS),
                      child: CircularProgressIndicator(color: context.colours.primaryDark, strokeWidth: 2),
                    )
                  : null,
              label: Text(
                rightLabel.toUpperCase(),
                style: TextStyle(
                  color: canAct ? context.colours.primaryDark : context.colours.tertiaryLight,
                  fontSize: textSM,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPortrait(BuildContext context) => Column(
    children: [
      _buildHeader(context),
      Expanded(
        child: Padding(
          padding: EdgeInsets.only(left: spaceMD, right: spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.t.mergeDialogMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
              ),
              SizedBox(height: spaceMD),
              _buildCommitField(context),
              SizedBox(height: spaceMD),
              Expanded(child: _buildEditorPanel(context, showArrows: true)),
              SizedBox(height: spaceSM),
              _buildActions(context),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + spaceMD),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _buildLandscape(BuildContext context) => Column(
    children: [
      Padding(padding: EdgeInsets.symmetric(horizontal: spaceMD), child: _buildHeader(context)),
      SizedBox(height: spaceXS),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: spaceMD),
        child: Text(
          context.t.mergeDialogMessage,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
        ),
      ),
      SizedBox(height: spaceSM),
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final leftWidth = (constraints.maxWidth * 0.4).clamp(210.0, 300.0);
            return Padding(
              padding: EdgeInsets.only(left: spaceMD, right: spaceMD, bottom: MediaQuery.paddingOf(context).bottom + spaceMD),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: leftWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildCommitField(context),
                        SizedBox(height: spaceSM),
                        Expanded(child: _buildFileSidebar(context)),
                        SizedBox(height: spaceSM),
                        _buildActions(context),
                      ],
                    ),
                  ),
                  SizedBox(width: spaceSM),
                  Container(width: 1, color: context.colours.tertiaryDark),
                  SizedBox(width: spaceSM),
                  Expanded(child: _buildEditorPanel(context, showArrows: true)),
                ],
              ),
            );
          },
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final landscape = _isLandscape;
    return PopScope(
      canPop: !_isMerging && !_isAborting,
      child: Scaffold(
        backgroundColor: context.colours.primaryDark,
        body: SafeArea(
          bottom: false,
          right: !landscape,
          child: landscape ? _buildLandscape(context) : _buildPortrait(context),
        ),
      ),
    );
  }
}
