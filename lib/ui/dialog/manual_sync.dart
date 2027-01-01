import 'package:GitSync/api/ai_completion_service.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:GitSync/ui/dialog/confirm_discard_changes.dart' as ConfirmDiscardChangesDialog;
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../constant/dimens.dart';

Widget outlineCircleMinus({required double size, required Color color}) => Stack(
  alignment: Alignment.center,
  children: [
    FaIcon(FontAwesomeIcons.circle, size: size, color: color),
    FaIcon(FontAwesomeIcons.minus, size: size * 0.5, color: color),
  ],
);

const double diffLineGutterWidth = spaceXXS * 3 + textMD + spaceXXXS * 3 + spaceLG * 2 + textSM;
const TextStyle diffLineTextStyle = TextStyle(fontFamily: "monospace", fontSize: textSM);

Widget diffLineHorizontalScroll({required bool enabled, required Iterable<String> contents, required Widget child}) {
  if (!enabled) return child;

  var longest = "";
  for (final content in contents) {
    if (content.length > longest.length) longest = content;
  }

  return LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: longest, style: DefaultTextStyle.of(context).style.merge(diffLineTextStyle)),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final contentWidth = diffLineGutterWidth + painter.width + spaceXS;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: contentWidth > constraints.maxWidth ? contentWidth : constraints.maxWidth, child: child),
      );
    },
  );
}

Future<bool> showDialog(BuildContext context, {bool? hasRemotes, Future<bool?> Function(Route<bool> route)? pushRoute}) async {
  final clientModeEnabled = await uiSettingsManager.getClientModeEnabled();
  final syncMessage = await uiSettingsManager.getSyncMessage();
  final editorLineWrap = await repoManager.getBool(StorageKey.repoman_editorLineWrap);
  final bool resolvedHasRemotes =
      hasRemotes ??
      (await runGitOperation<List<String>>(LogType.ListRemotes, (event) => (event?["result"] as List?)?.map<String>((r) => "$r").toList() ?? <String>[])).isNotEmpty == true;
  if (!context.mounted) return false;
  final route = PageRouteBuilder<bool>(
    settings: const RouteSettings(name: "manual_sync"),
    transitionDuration: animMedium,
    reverseTransitionDuration: animMedium,
    pageBuilder: (_, _, _) => ManualSyncPage(
      clientModeEnabled: clientModeEnabled,
      syncMessage: syncMessage,
      editorLineWrap: editorLineWrap,
      hasRemotes: resolvedHasRemotes,
    ),
    transitionsBuilder: (_, animation, _, child) => SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.ease)),
      child: child,
    ),
  );
  final Future<bool?> result = pushRoute != null
      ? pushRoute(route)
      : Navigator.of(context, rootNavigator: true).push<bool>(route);
  return (await result) ?? false;
}

class ManualSyncPage extends ConsumerStatefulWidget {
  const ManualSyncPage({
    super.key,
    required this.clientModeEnabled,
    required this.syncMessage,
    required this.editorLineWrap,
    required this.hasRemotes,
  });

  final bool clientModeEnabled;
  final String syncMessage;
  final bool editorLineWrap;
  final bool hasRemotes;

  @override
  ConsumerState<ManualSyncPage> createState() => _ManualSyncPageState();
}

class _ManualSyncPageState extends ConsumerState<ManualSyncPage> with WidgetsBindingObserver {
  final _syncMessageController = TextEditingController();
  final _pageController = PageController();
  final _selectedFiles = <String>{};
  final _lineSelections = <String, Set<int>>{};
  final _diffCache = <String, Future<Map<String, dynamic>?>>{};

  late Future<List<(String, int)>> _uncommittedFiles;
  late Future<List<(String, int)>> _stagedFiles;
  bool _uploading = false;
  bool _staging = false;
  bool _unstaging = false;
  bool _onLinesPage = false;
  bool _committed = false;
  String? _currentDiffFile;
  Orientation? _lastOrientation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _uncommittedFiles = _fetchUncommitted();
    _stagedFiles = _fetchStaged();
    if (demo) _selectedFiles.add("storage/external/example/file_changed.md");
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final orientation = MediaQuery.orientationOf(context);
    if (orientation == _lastOrientation) return;
    _lastOrientation = orientation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _onLinesPage = false);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _syncMessageController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<List<(String, int)>> _fetchUncommitted() => runGitOperation<List<(String, int)>>(
    LogType.UncommittedFiles,
    (event) => (event?["result"] as List?)?.map<(String, int)>((item) => ("${item[0]}", int.parse("${item[1]}"))).toList() ?? <(String, int)>[],
  );

  Future<List<(String, int)>> _fetchStaged() => runGitOperation<List<(String, int)>>(
    LogType.StagedFiles,
    (event) => (event?["result"] as List?)?.map<(String, int)>((item) => ("${item[0]}", int.parse("${item[1]}"))).toList() ?? <(String, int)>[],
  );

  Future<Map<String, dynamic>?> _fetchDiff(String filePath) =>
      runGitOperation(LogType.WorkdirFileDiff, (event) => event?["result"] as Map<String, dynamic>?, {"filePath": filePath});

  Future<void> _reload() async {
    if (!mounted) return;
    setState(() {
      _uncommittedFiles = _fetchUncommitted();
      _stagedFiles = _fetchStaged();
      _diffCache.clear();
      if (_currentDiffFile != null) _diffCache[_currentDiffFile!] = _fetchDiff(_currentDiffFile!);
    });
  }

  List<(String, int)> _mergeFiles(List<(String, int)> uncommitted, List<(String, int)> staged) {
    if (!widget.clientModeEnabled) return uncommitted;
    final merged = <(String, int)>[];
    for (final item in [...uncommitted, ...staged]) {
      if (!merged.any((existing) => existing.$1 == item.$1)) merged.add(item);
    }
    merged.sort((a, b) => a.$1.toLowerCase().compareTo(b.$1.toLowerCase()));
    return merged;
  }

  bool get _isLandscape => MediaQuery.orientationOf(context) == Orientation.landscape;
  bool get _linesPageBlocksActions => !_isLandscape && _onLinesPage;
  bool get _hasExplicitLineSelection => _lineSelections.values.any((selection) => selection.isNotEmpty);

  void _handleBack() {
    if (_uploading) return;
    if (Navigator.of(context).canPop()) Navigator.of(context).pop(_committed);
  }

  void _backFromDiff() {
    final current = _currentDiffFile;
    if (current != null) {
      final selections = _lineSelections[current];
      if (selections == null || selections.isEmpty) _lineSelections.remove(current);
    }
    setState(() => _onLinesPage = false);
    if (_pageController.hasClients) _pageController.animateToPage(0, duration: animMedium, curve: Curves.easeInOut);
  }

  void _toggleFileSelection(String fileName) {
    setState(() {
      if (_selectedFiles.contains(fileName)) {
        _selectedFiles.remove(fileName);
      } else {
        _selectedFiles.add(fileName);
        _lineSelections.remove(fileName);
      }
    });
  }

  void _toggleSelectAll(List<(String, int)> files) {
    final hasExplicitSelection = _selectedFiles.isNotEmpty || _lineSelections.isNotEmpty;
    setState(() {
      _selectedFiles.clear();
      _lineSelections.clear();
      if (!hasExplicitSelection) _selectedFiles.addAll(files.map((file) => file.$1));
    });
  }

  void _openFileDiff(String fileName, {required bool showLinesPage, required Set<String> stagedPaths, required Set<String> uncommittedPaths}) {
    setState(() {
      _currentDiffFile = fileName;
      if (showLinesPage) _onLinesPage = true;
    });
    final future = _diffCache.putIfAbsent(fileName, () => _fetchDiff(fileName));
    future.then((data) {
      if (!mounted || data == null || (_lineSelections[fileName]?.isNotEmpty ?? false)) return;
      final lines = data["lines"] as List? ?? [];
      final isFullyStaged = widget.clientModeEnabled && stagedPaths.contains(fileName) && !uncommittedPaths.contains(fileName);
      final Set<int> preSelected;
      if (isFullyStaged) {
        preSelected = lines.where((line) => line["origin"] != " ").map<int>((line) => line["lineIndex"] as int).toSet();
      } else {
        preSelected = lines.where((line) => line["isStaged"] == true).map<int>((line) => line["lineIndex"] as int).toSet();
      }
      if (!mounted || preSelected.isEmpty) return;
      setState(() {
        _lineSelections[fileName] = preSelected;
        _selectedFiles.remove(fileName);
      });
    });
    if (showLinesPage && _pageController.hasClients) {
      _pageController.animateToPage(1, duration: animMedium, curve: Curves.easeInOut);
    }
  }

  void _scheduleLandscapePreview(List<(String, int)> files, Set<String> stagedPaths, Set<String> uncommittedPaths) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isLandscape) return;
      if (files.isEmpty) {
        if (_currentDiffFile != null) setState(() => _currentDiffFile = null);
        return;
      }
      final current = _currentDiffFile;
      if (current == null || !files.any((file) => file.$1 == current)) {
        _openFileDiff(files.first.$1, showLinesPage: false, stagedPaths: stagedPaths, uncommittedPaths: uncommittedPaths);
      }
    });
  }

  void _flushLineStage(String filePath, Set<int> selections, {bool isUnstaging = false}) {
    setState(() {
      if (isUnstaging) {
        _unstaging = true;
      } else {
        _staging = true;
      }
    });
    final Future<void> op;
    if (selections.isEmpty) {
      _lineSelections.remove(filePath);
      op = runGitOperation(LogType.Unstage, (event) => event, {
        "paths": [filePath],
      });
    } else {
      op = runGitOperation(LogType.StageFileLines, (event) => event, {"filePath": filePath, "selectedLineIndices": selections.toList()});
    }
    op.then((_) async {
      if (!mounted) return;
      setState(() {
        _staging = false;
        _unstaging = false;
      });
      await _reload();
    });
  }

  Future<void> _stageSelected(Set<String> stagedPaths) async {
    final selectedUnstaged = _selectedFiles
        .where((path) => !stagedPaths.contains(path))
        .where((path) => !_lineSelections.containsKey(path))
        .toList();
    final hasLines = _hasExplicitLineSelection;
    if (!widget.clientModeEnabled || _linesPageBlocksActions || _staging || (selectedUnstaged.isEmpty && !hasLines)) return;
    setState(() => _staging = true);
    if (selectedUnstaged.isNotEmpty) {
      await runGitOperation<Map<String, dynamic>?>(LogType.Stage, (event) => event, {"paths": selectedUnstaged});
    }
    for (final entry in _lineSelections.entries) {
      if (entry.value.isEmpty) continue;
      await runGitOperation(LogType.StageFileLines, (event) => event, {
        "filePath": entry.key,
        "selectedLineIndices": entry.value.toList(),
      });
    }
    _selectedFiles.removeWhere(selectedUnstaged.contains);
    _lineSelections.clear();
    _staging = false;
    await _reload();
    if (mounted) setState(() {});
  }

  Future<void> _unstageSelected(Set<String> stagedPaths) async {
    final selectedStaged = _selectedFiles.where(stagedPaths.contains).toList();
    if (!widget.clientModeEnabled || _linesPageBlocksActions || _unstaging || selectedStaged.isEmpty) return;
    setState(() => _unstaging = true);
    await runGitOperation<Map<String, dynamic>?>(LogType.Unstage, (event) => event, {"paths": selectedStaged});
    _selectedFiles.removeWhere(selectedStaged.contains);
    for (final path in selectedStaged) {
      _lineSelections.remove(path);
    }
    _unstaging = false;
    await _reload();
    if (mounted) setState(() {});
  }

  Future<void> _commitStaged(List<(String, int)> stagedFiles) async {
    if (!widget.clientModeEnabled || _uploading || stagedFiles.isEmpty || _linesPageBlocksActions) return;
    setState(() => _uploading = true);
    await runGitOperation(LogType.Commit, (event) => event, {
      "syncMessage": _syncMessageController.text.isEmpty ? null : _syncMessageController.text,
    });
    _committed = true;
    _uploading = false;
    await _reload();
    if (mounted) setState(() {});
  }

  Future<void> _syncChanges() async {
    if (_uploading || _linesPageBlocksActions || (_selectedFiles.isEmpty && !_hasExplicitLineSelection)) return;
    setState(() => _uploading = true);
    for (final entry in _lineSelections.entries) {
      await runGitOperation(LogType.StageFileLines, (event) => event, {
        "filePath": entry.key,
        "selectedLineIndices": entry.value.toList(),
      });
    }
    final wholeFiles = _selectedFiles.where((file) => !_lineSelections.containsKey(file)).toList();
    if (widget.hasRemotes) {
      await runGitOperation(LogType.UploadChanges, (event) => event, {
        "repomanRepoindex": await repoManager.getInt(StorageKey.repoman_repoIndex),
        "filePaths": wholeFiles,
        "syncMessage": _syncMessageController.text.isEmpty ? null : _syncMessageController.text,
      });
      FlutterBackgroundService().on("uploadChanges-syncCallback").first.then((_) async {});
    } else {
      if (wholeFiles.isNotEmpty) {
        await runGitOperation(LogType.Stage, (event) => event, {"paths": wholeFiles});
      }
      await runGitOperation(LogType.Commit, (event) => event, {
        "syncMessage": _syncMessageController.text.isEmpty ? null : _syncMessageController.text,
      });
    }
    _selectedFiles.clear();
    _lineSelections.clear();
    _uploading = false;
    await _reload();
    if (mounted) setState(() {});
  }

  Future<void> _confirmDiscard(Set<String> stagedPaths) async {
    final files = _selectedFiles.toList();
    if (files.isEmpty) return;
    final stagedSelected = files.where(stagedPaths.contains).toList();
    ConfirmDiscardChangesDialog.showDialog(context, files, () async {
      await runGitOperation(LogType.Unstage, (event) => event, {"paths": stagedSelected});
      await runGitOperation(LogType.DiscardChanges, (event) => event, {"paths": files});
      _selectedFiles.clear();
      _lineSelections.clear();
      await _reload();
      if (mounted) setState(() {});
    });
  }

  Future<void> _generateCommitMessage() async {
    final staged = await _stagedFiles;
    final files = staged.isNotEmpty ? staged : await _uncommittedFiles;
    const statusLabels = {0: 'added', 1: 'modified', 2: 'deleted', 3: 'added'};
    final buffer = StringBuffer();
    for (final (filePath, fileType) in files) {
      final status = statusLabels[fileType] ?? 'changed';
      buffer.writeln('File ($status): $filePath');
      final diff = await GitManager.getWorkdirFileDiff(filePath);
      if (diff != null) {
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
      systemPrompt: "Generate a concise git commit message for these changes. Use conventional commit format (type: description). Output only the commit message, nothing else.",
      userPrompt: buffer.toString(),
    );
    if (result != null && mounted) {
      setState(() => _syncMessageController.text = result.trim());
    }
  }

  Widget _buildHeader(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: spaceXXXS, right: spaceXS),
    child: SizedBox(
      height: 44,
      child: Row(
        children: [
          IconButton(
            onPressed: _handleBack,
            style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap, padding: WidgetStatePropertyAll(EdgeInsets.all(spaceXS))),
            constraints: BoxConstraints(),
            icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXS),
              child: Text(
                (widget.clientModeEnabled ? context.t.stageAndCommit : context.t.manualSync).toUpperCase(),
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

  Widget _buildCommitField(BuildContext context, {Color? fillColor, required bool enabled}) {
    final aiEnabled = ref.watch(aiFeaturesEnabledProvider).valueOrNull ?? true;
    return AiWandField(
      multiline: true,
      enabled: enabled,
      onPressed: _generateCommitMessage,
      child: TextField(
        contextMenuBuilder: globalContextMenuBuilder,
        controller: _syncMessageController,
        maxLines: null,
        style: TextStyle(
          color: context.colours.primaryLight,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.none,
          decorationThickness: 0,
          fontSize: textMD,
        ),
        decoration: InputDecoration(
          fillColor: fillColor ?? context.colours.secondaryDark,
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

  Widget _buildCommitButton(BuildContext context, {required bool enabled, required List<(String, int)> stagedFiles}) => TextButton.icon(
    onPressed: (!_uploading && enabled) ? () => _commitStaged(stagedFiles) : null,
    style: ButtonStyle(
      alignment: Alignment.center,
      backgroundColor: WidgetStatePropertyAll(enabled ? context.colours.primaryPositive : context.colours.tertiaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
    ),
    icon: _uploading
        ? Container(
            height: textSM,
            width: textSM,
            margin: EdgeInsets.only(right: spaceXXXS),
            child: CircularProgressIndicator(color: context.colours.primaryDark),
          )
        : null,
    label: Text(
      context.t.commit.toUpperCase(),
      style: TextStyle(
        color: enabled ? context.colours.primaryDark : context.colours.tertiaryLight,
        fontSize: textSM,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _buildCommitRow(
    BuildContext context, {
    required List<(String, int)> stagedFiles,
    required bool filesAvailable,
    Color? fieldFillColor,
  }) => IntrinsicHeight(
    child: Row(
      children: [
        Expanded(child: _buildCommitField(context, fillColor: fieldFillColor, enabled: filesAvailable)),
        if (widget.clientModeEnabled) SizedBox(width: spaceSM),
        if (widget.clientModeEnabled)
          _buildCommitButton(context, enabled: stagedFiles.isNotEmpty, stagedFiles: stagedFiles),
      ],
    ),
  );

  Widget _buildEmptyState(BuildContext context, String label) => Center(
    child: Text(
      label,
      style: TextStyle(fontWeight: FontWeight.bold, color: context.colours.primaryLight, fontSize: textMD),
    ),
  );

  Widget _buildFileListHeader(BuildContext context, List<(String, int)> files) {
    final hasExplicitSelection = _selectedFiles.isNotEmpty || _lineSelections.isNotEmpty;
    final allSelected = files.isNotEmpty && _selectedFiles.length == files.length && _lineSelections.isEmpty;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: () => _toggleSelectAll(files),
          style: ButtonStyle(
            alignment: Alignment.center,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceXS, horizontal: spaceXS + spaceXXXS)),
            minimumSize: WidgetStatePropertyAll(Size.zero),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
          ),
          icon: allSelected
              ? FaIcon(
                  FontAwesomeIcons.solidCircleCheck,
                  color: hasExplicitSelection ? context.colours.secondaryInfo : context.colours.tertiaryInfo,
                  size: textMD,
                )
              : FaIcon(
                  hasExplicitSelection ? FontAwesomeIcons.solidCircleCheck : FontAwesomeIcons.circleCheck,
                  color: hasExplicitSelection ? context.colours.secondaryInfo : context.colours.tertiaryInfo,
                  size: textMD,
                ),
          label: Text(
            (hasExplicitSelection ? context.t.deselectAll : context.t.selectAll).toUpperCase(),
            style: TextStyle(fontWeight: FontWeight.bold, color: context.colours.primaryLight, fontSize: textSM),
          ),
        ),
        if (_staging || _unstaging)
          Padding(
            padding: EdgeInsets.only(right: spaceSM),
            child: SizedBox.square(
              dimension: spaceMD,
              child: CircularProgressIndicator(color: context.colours.primaryLight, strokeWidth: 2),
            ),
          ),
      ],
    );
  }

  Widget _selectionIcon(BuildContext context, {required String fileName, required bool isStagedFile, required bool isPartiallyStagedFile}) {
    final isWholeFileSelected = _selectedFiles.contains(fileName);
    final hasLineSelections = !isWholeFileSelected && (_lineSelections.containsKey(fileName) || isPartiallyStagedFile);
    if (hasLineSelections) return outlineCircleMinus(size: textMD, color: context.colours.tertiaryInfo);
    return Stack(
      children: [
        Positioned.fill(
          child: FaIcon(
            FontAwesomeIcons.circleCheck,
            color: isWholeFileSelected && !isPartiallyStagedFile ? context.colours.tertiaryInfo : Colors.transparent,
            size: textMD,
          ),
        ),
        FaIcon(
          isWholeFileSelected ? (isPartiallyStagedFile ? FontAwesomeIcons.circleMinus : FontAwesomeIcons.solidCircleCheck) : FontAwesomeIcons.circleCheck,
          color: isWholeFileSelected
              ? (isStagedFile ? context.colours.primaryInfo : context.colours.secondaryInfo)
              : context.colours.tertiaryInfo,
          size: textMD,
        ),
      ],
    );
  }

  Widget _buildFileListPage(BuildContext context, List<(String, int)> files, Set<String> stagedPaths, Set<String> uncommittedPaths) => Column(
    children: [
      _buildFileListHeader(context, files),
      Expanded(
        child: ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: files.length,
          itemBuilder: (context, index) => _buildFileRow(
            context,
            files[index].$1,
            files[index].$2,
            stagedPaths: stagedPaths,
            uncommittedPaths: uncommittedPaths,
          ),
        ),
      ),
    ],
  );

  Widget _buildFileRow(
    BuildContext context,
    String fileName,
    int fileType, {
    required Set<String> stagedPaths,
    required Set<String> uncommittedPaths,
  }) {
    final landscape = _isLandscape;
    final isStagedFile = widget.clientModeEnabled && stagedPaths.contains(fileName);
    final isPartiallyStagedFile = widget.clientModeEnabled && isStagedFile && uncommittedPaths.contains(fileName);
    final isPreviewed = landscape && _currentDiffFile == fileName;
    final background = isStagedFile
        ? context.colours.secondaryPositive
        : (isPreviewed ? context.colours.secondaryInfo.withAlpha(40) : context.colours.primaryDark);

    final (FaIconData, (Color, Color)) infoIcon;
    switch (fileType) {
      case 1:
        infoIcon = (FontAwesomeIcons.squarePen, (context.colours.tertiaryWarning, context.colours.primaryWarning));
      case 2:
        infoIcon = (FontAwesomeIcons.solidSquareMinus, (context.colours.tertiaryNegative, context.colours.tertiaryNegative));
      default:
        infoIcon = (FontAwesomeIcons.solidSquarePlus, (context.colours.tertiaryPositive, context.colours.primaryPositive));
    }

    final selectionIcon = _selectionIcon(
      context,
      fileName: fileName,
      isStagedFile: isStagedFile,
      isPartiallyStagedFile: isPartiallyStagedFile,
    );

    final nameAndStatus = <Widget>[
      Expanded(
        child: ExtendedText(
          fileName,
          maxLines: 1,
          softWrap: false,
          textAlign: isStagedFile ? TextAlign.right : TextAlign.left,
          overflowWidget: TextOverflowWidget(
            position: TextOverflowPosition.start,
            child: Text("…", style: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD)),
          ),
          style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
        ),
      ),
      SizedBox(width: spaceLG),
      FaIcon(infoIcon.$1, color: isStagedFile ? infoIcon.$2.$2 : infoIcon.$2.$1, size: textMD),
    ];

    if (landscape) {
      return Material(
        key: Key(fileName),
        color: background,
        borderRadius: BorderRadius.all(cornerRadiusSM),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openFileDiff(fileName, showLinesPage: false, stagedPaths: stagedPaths, uncommittedPaths: uncommittedPaths),
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                InkWell(
                  onTap: () => _toggleFileSelection(fileName),
                  child: SizedBox(width: 44, height: 48, child: Center(child: selectionIcon)),
                ),
                SizedBox(width: spaceXXXS),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: spaceXS, top: spaceXS, bottom: spaceXS),
                    child: Row(children: nameAndStatus),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return TextButton(
      key: Key(fileName),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(background),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
      ),
      onPressed: () => _toggleFileSelection(fileName),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: spaceXS, horizontal: spaceXS + spaceXXXS),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  selectionIcon,
                  SizedBox(width: spaceXS),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: isStagedFile ? nameAndStatus.reversed.toList() : nameAndStatus,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: FaIcon(FontAwesomeIcons.listCheck, color: context.colours.secondaryLight, size: textMD),
            style: ButtonStyle(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark.withAlpha(128)),
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS)),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(left: cornerRadiusSM, right: cornerRadiusSM)),
              ),
            ),
            onPressed: () => _openFileDiff(fileName, showLinesPage: true, stagedPaths: stagedPaths, uncommittedPaths: uncommittedPaths),
          ),
        ],
      ),
    );
  }

  Widget _buildDiffPage(BuildContext context, {bool showBack = true}) {
    final currentFilePath = _currentDiffFile;
    if (currentFilePath == null) return SizedBox.shrink();
    final selections = _lineSelections.putIfAbsent(currentFilePath, () => <int>{});
    final diffFuture = _diffCache.putIfAbsent(currentFilePath, () => _fetchDiff(currentFilePath));

    return FutureBuilder<Map<String, dynamic>?>(
      future: diffFuture,
      builder: (context, diffSnapshot) {
        final diffLines =
            (diffSnapshot.data?["lines"] as List?)
                ?.map(
                  (line) => (
                    lineIndex: line["lineIndex"] as int,
                    origin: "${line["origin"]}",
                    content: "${line["content"]}",
                    oldLineno: line["oldLineno"] as int,
                    newLineno: line["newLineno"] as int,
                  ),
                )
                .toList() ??
            [];
        final insertions = diffLines.where((line) => line.origin == "+").length;
        final deletions = diffLines.where((line) => line.origin == "-").length;
        final isBinary = diffSnapshot.data?["isBinary"] == true;
        final changedIndices = diffLines
            .where((line) => line.origin == "+" || line.origin == "-")
            .map((line) => line.lineIndex)
            .toSet();
        final allSelected = changedIndices.isNotEmpty && selections.containsAll(changedIndices);

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXXXS, vertical: spaceXXXS),
              child: Row(
                children: [
                  if (showBack) ...[
                    IconButton(
                      icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textMD),
                      style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap, padding: WidgetStatePropertyAll(EdgeInsets.all(spaceXS))),
                      constraints: BoxConstraints(),
                      onPressed: _backFromDiff,
                    ),
                    SizedBox(width: spaceXS),
                  ] else
                    SizedBox(width: spaceXS),
                  Expanded(
                    child: Text(
                      currentFilePath.split('/').last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(width: spaceXS),
                  Text(
                    "+$insertions",
                    style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: spaceXS),
                  Text(
                    "-$deletions",
                    style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXXXS),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: spaceXS,
                  runSpacing: spaceXXXS,
                  children: [
                    TextButton.icon(
                      onPressed: isBinary || changedIndices.isEmpty
                          ? null
                          : () {
                              if (allSelected) {
                                selections.clear();
                              } else {
                                selections.addAll(changedIndices);
                              }
                              _selectedFiles.remove(currentFilePath);
                              if (mounted) setState(() {});
                              cancelDebounce("lineStage_$currentFilePath");
                              _flushLineStage(currentFilePath, Set<int>.from(selections), isUnstaging: selections.isEmpty);
                            },
                      style: ButtonStyle(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceXXXS, horizontal: spaceXS)),
                        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                      ),
                      icon: allSelected
                          ? FaIcon(FontAwesomeIcons.solidCircleCheck, color: context.colours.secondaryInfo, size: textSM)
                          : selections.isEmpty
                          ? FaIcon(FontAwesomeIcons.circleCheck, color: context.colours.tertiaryInfo, size: textSM)
                          : outlineCircleMinus(size: textSM, color: context.colours.secondaryInfo),
                      label: Text(
                        (selections.isNotEmpty ? context.t.deselectAll : context.t.selectAll).toUpperCase(),
                        style: TextStyle(fontWeight: FontWeight.bold, color: context.colours.primaryLight, fontSize: textSM),
                      ),
                    ),
                    if (selections.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(right: spaceXS),
                        child: Text(
                          "${selections.length} LINES",
                          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: spaceXXXS),
            Expanded(
              child: diffSnapshot.connectionState == ConnectionState.waiting
                  ? Center(child: CircularProgressIndicator(color: context.colours.tertiaryLight))
                  : isBinary
                  ? Center(
                      child: Text(
                        "BINARY FILE",
                        style: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                      ),
                    )
                  : diffLines.isEmpty
                  ? Center(
                      child: Text(
                        context.t.noUncommittedChanges.toUpperCase(),
                        style: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                      ),
                    )
                  : diffLineHorizontalScroll(
                      enabled: !widget.editorLineWrap,
                      contents: diffLines.map((line) => line.content),
                      child: ListView.builder(
                        itemCount: diffLines.length,
                        itemBuilder: (context, index) {
                          final line = diffLines[index];
                          if (line.origin == "H") {
                            return Container(
                              color: context.colours.tertiaryDark,
                              padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
                              child: Text(
                                line.content,
                                style: TextStyle(
                                  color: context.colours.tertiaryLight,
                                  fontSize: textSM,
                                  fontFamily: "monospace",
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }
                          final isChangedLine = line.origin == "+" || line.origin == "-";
                          final isSelected = selections.contains(line.lineIndex);
                          Color lineBackground() {
                            if (line.origin == "+") {
                              return isSelected
                                  ? context.colours.tertiaryPositive.withAlpha(60)
                                  : context.colours.tertiaryPositive.withAlpha(20);
                            }
                            if (line.origin == "-") {
                              return isSelected
                                  ? context.colours.tertiaryNegative.withAlpha(60)
                                  : context.colours.tertiaryNegative.withAlpha(20);
                            }
                            return Colors.transparent;
                          }

                          return GestureDetector(
                            onTap: isChangedLine
                                ? () {
                                    if (isSelected) {
                                      selections.remove(line.lineIndex);
                                    } else {
                                      selections.add(line.lineIndex);
                                    }
                                    _selectedFiles.remove(currentFilePath);
                                    if (mounted) setState(() {});
                                    debounce("lineStage_$currentFilePath", 1000, () {
                                      _flushLineStage(currentFilePath, Set<int>.from(selections), isUnstaging: isSelected);
                                    });
                                  }
                                : null,
                            child: Container(
                              color: lineBackground(),
                              padding: EdgeInsets.symmetric(horizontal: spaceXXS, vertical: spaceXXXXS),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  SizedBox(
                                    width: textMD + spaceXXXS,
                                    child: isChangedLine && isSelected
                                        ? FaIcon(FontAwesomeIcons.check, size: textSM, color: context.colours.primaryInfo)
                                        : SizedBox.shrink(),
                                  ),
                                  SizedBox(
                                    width: spaceLG,
                                    child: Text(
                                      line.oldLineno > 0 ? "${line.oldLineno}" : "",
                                      textAlign: TextAlign.right,
                                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontFamily: "monospace"),
                                    ),
                                  ),
                                  SizedBox(width: spaceXXXS),
                                  SizedBox(
                                    width: spaceLG,
                                    child: Text(
                                      line.newLineno > 0 ? "${line.newLineno}" : "",
                                      textAlign: TextAlign.right,
                                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontFamily: "monospace"),
                                    ),
                                  ),
                                  SizedBox(width: spaceXXS),
                                  SizedBox(
                                    width: textSM,
                                    child: Text(
                                      line.origin,
                                      style: TextStyle(
                                        color: line.origin == "+"
                                            ? context.colours.tertiaryPositive
                                            : line.origin == "-"
                                            ? context.colours.tertiaryNegative
                                            : context.colours.tertiaryLight,
                                        fontFamily: "monospace",
                                        fontSize: textSM,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: spaceXXXS),
                                  Expanded(
                                    child: Text(
                                      line.content,
                                      style: diffLineTextStyle.copyWith(color: context.colours.primaryLight),
                                      maxLines: widget.editorLineWrap ? null : 1,
                                      overflow: widget.editorLineWrap ? null : TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _clientModeActionButton(
    BuildContext context, {
    required String label,
    required bool enabled,
    required bool loading,
    required VoidCallback onPressed,
  }) => TextButton.icon(
    onPressed: enabled && !loading ? onPressed : null,
    style: ButtonStyle(
      alignment: Alignment.center,
      backgroundColor: WidgetStatePropertyAll(enabled ? context.colours.tertiaryInfo : context.colours.tertiaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
    ),
    icon: loading
        ? Container(
            height: textSM,
            width: textSM,
            margin: EdgeInsets.only(right: spaceXXXS),
            child: CircularProgressIndicator(color: context.colours.primaryDark),
          )
        : null,
    label: Text(
      label.toUpperCase(),
      style: TextStyle(
        color: enabled ? context.colours.tertiaryDark : context.colours.tertiaryLight,
        fontSize: textSM,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _buildActions(BuildContext context, {required Set<String> stagedPaths}) {
    final canDiscard = _selectedFiles.isNotEmpty;
    final leftActions = !_uploading
        ? Tooltip(
            message: context.t.discardChanges,
            child: IconButton(
              onPressed: canDiscard ? () => _confirmDiscard(stagedPaths) : null,
              style: ButtonStyle(
                alignment: Alignment.center,
                backgroundColor: WidgetStatePropertyAll(canDiscard ? context.colours.secondaryNegative : context.colours.tertiaryDark),
                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
              ),
              constraints: BoxConstraints(),
              icon: FaIcon(
                FontAwesomeIcons.eraser,
                color: canDiscard ? context.colours.primaryLight : context.colours.tertiaryLight,
                size: textMD,
              ),
            ),
          )
        : SizedBox.shrink();

    final Widget rightActions;
    if (widget.clientModeEnabled) {
      final hasSelectedStaged = !_linesPageBlocksActions && _selectedFiles.any(stagedPaths.contains);
      final hasSelectedUnstaged =
          !_linesPageBlocksActions &&
          _selectedFiles.any((path) => !stagedPaths.contains(path) && !_lineSelections.containsKey(path));
      final canStage = !_linesPageBlocksActions && (hasSelectedUnstaged || _hasExplicitLineSelection);
      rightActions = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _clientModeActionButton(
            context,
            label: context.t.unstage,
            enabled: hasSelectedStaged,
            loading: _unstaging,
            onPressed: () => _unstageSelected(stagedPaths),
          ),
          SizedBox(width: spaceSM),
          _clientModeActionButton(
            context,
            label: context.t.stage,
            enabled: canStage,
            loading: _staging,
            onPressed: () => _stageSelected(stagedPaths),
          ),
        ],
      );
    } else {
      final eligible = !_linesPageBlocksActions && (_selectedFiles.isNotEmpty || _hasExplicitLineSelection);
      rightActions = TextButton.icon(
        onPressed: (!_uploading && eligible) ? _syncChanges : null,
        style: ButtonStyle(
          alignment: Alignment.center,
          backgroundColor: WidgetStatePropertyAll(eligible ? context.colours.primaryPositive : context.colours.tertiaryDark),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM), side: BorderSide.none)),
        ),
        icon: _uploading
            ? Container(
                height: textSM,
                width: textSM,
                margin: EdgeInsets.only(right: spaceXXXS),
                child: CircularProgressIndicator(color: context.colours.primaryDark),
              )
            : null,
        label: Text(
          (_uploading ? context.t.syncStartPull : context.t.syncNow).toUpperCase(),
          style: TextStyle(
            color: eligible ? context.colours.primaryDark : context.colours.tertiaryLight,
            fontSize: textSM,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Row(
      children: [
        leftActions,
        SizedBox(width: spaceXS),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(fit: BoxFit.scaleDown, child: rightActions),
          ),
        ),
      ],
    );
  }

  Widget _buildFilePanel(
    BuildContext context, {
    required bool loading,
    required List<(String, int)> files,
    required Set<String> stagedPaths,
    required Set<String> uncommittedPaths,
  }) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusSM), color: context.colours.secondaryDark),
    padding: EdgeInsets.only(left: spaceXXS, right: spaceXXS, bottom: spaceXXS, top: spaceXXXS),
    child: SizedBox(
      width: double.maxFinite,
      child: loading
          ? Center(child: CircularProgressIndicator(color: context.colours.tertiaryLight))
          : files.isEmpty
          ? _buildEmptyState(context, context.t.noUncommittedChanges.toUpperCase())
          : PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildFileListPage(context, files, stagedPaths, uncommittedPaths),
                _buildDiffPage(context),
              ],
            ),
    ),
  );

  Widget _buildLandscapePreview(
    BuildContext context, {
    required bool loading,
    required List<(String, int)> files,
  }) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusSM), color: context.colours.secondaryDark),
    padding: EdgeInsets.only(left: spaceXXS, right: spaceXXS, bottom: spaceXXS, top: spaceXXXS),
    child: loading
        ? Center(child: CircularProgressIndicator(color: context.colours.tertiaryLight))
        : files.isEmpty
        ? _buildEmptyState(context, context.t.noUncommittedChanges.toUpperCase())
        : (_currentDiffFile == null || !files.any((file) => file.$1 == _currentDiffFile))
        ? _buildEmptyState(context, 'SELECT A FILE TO PREVIEW')
        : _buildDiffPage(context, showBack: false),
  );

  Widget _buildLandscapeSidebar(
    BuildContext context, {
    required bool loading,
    required List<(String, int)> files,
    required List<(String, int)> stagedFiles,
    required Set<String> stagedPaths,
    required Set<String> uncommittedPaths,
  }) => Container(
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    padding: EdgeInsets.only(left: spaceSM, right: spaceSM, top: spaceXS, bottom: spaceXS),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCommitRow(
          context,
          stagedFiles: stagedFiles,
          filesAvailable: files.isNotEmpty,
          fieldFillColor: context.colours.primaryDark,
        ),
        SizedBox(height: spaceSM),
        Expanded(
          child: loading
              ? Center(child: CircularProgressIndicator(color: context.colours.tertiaryLight))
              : files.isEmpty
              ? _buildEmptyState(context, context.t.noUncommittedChanges.toUpperCase())
              : Column(
                  children: [
                    _buildFileListHeader(context, files),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: files.length,
                        itemBuilder: (context, index) => _buildFileRow(
                          context,
                          files[index].$1,
                          files[index].$2,
                          stagedPaths: stagedPaths,
                          uncommittedPaths: uncommittedPaths,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        SizedBox(height: spaceSM),
        _buildActions(context, stagedPaths: stagedPaths),
      ],
    ),
  );

  Widget _buildPortrait(
    BuildContext context, {
    required bool loading,
    required List<(String, int)> files,
    required List<(String, int)> stagedFiles,
    required Set<String> stagedPaths,
    required Set<String> uncommittedPaths,
  }) => Column(
    children: [
      _buildHeader(context),
      Expanded(
        child: Padding(
          padding: EdgeInsets.only(left: spaceMD, right: spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.t.manualSyncMsg,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
              ),
              SizedBox(height: spaceMD),
              _buildCommitRow(context, stagedFiles: stagedFiles, filesAvailable: files.isNotEmpty),
              SizedBox(height: spaceMD),
              Expanded(
                child: _buildFilePanel(
                  context,
                  loading: loading,
                  files: files,
                  stagedPaths: stagedPaths,
                  uncommittedPaths: uncommittedPaths,
                ),
              ),
              SizedBox(height: spaceSM),
              _buildActions(context, stagedPaths: stagedPaths),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + spaceMD),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _buildLandscape(
    BuildContext context, {
    required bool loading,
    required List<(String, int)> files,
    required List<(String, int)> stagedFiles,
    required Set<String> stagedPaths,
    required Set<String> uncommittedPaths,
  }) {
    _scheduleLandscapePreview(files, stagedPaths, uncommittedPaths);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spaceMD),
          child: _buildHeader(context),
        ),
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
                      child: _buildLandscapeSidebar(
                        context,
                        loading: loading,
                        files: files,
                        stagedFiles: stagedFiles,
                        stagedPaths: stagedPaths,
                        uncommittedPaths: uncommittedPaths,
                      ),
                    ),
                    SizedBox(width: spaceSM),
                    Container(width: 1, color: context.colours.tertiaryDark),
                    SizedBox(width: spaceSM),
                    Expanded(
                      child: _buildLandscapePreview(
                        context,
                        loading: loading,
                        files: files,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: FutureBuilder(
        future: _uncommittedFiles,
        builder: (context, uncommittedSnapshot) => FutureBuilder(
          future: _stagedFiles,
          builder: (context, stagedSnapshot) {
            final uncommitted = uncommittedSnapshot.data ?? <(String, int)>[];
            final staged = stagedSnapshot.data ?? <(String, int)>[];
            final files = _mergeFiles(uncommitted, staged);
            final stagedPaths = staged.map((file) => file.$1).toSet();
            final uncommittedPaths = uncommitted.map((file) => file.$1).toSet();
            final loading =
                uncommittedSnapshot.data == null &&
                (widget.clientModeEnabled ? (stagedSnapshot.data == null || stagedSnapshot.data!.isEmpty) : true);
            final landscape = _isLandscape;
            return Scaffold(
              backgroundColor: context.colours.primaryDark,
              body: SafeArea(
                bottom: false,
                right: !landscape,
                child: landscape
                    ? _buildLandscape(
                        context,
                        loading: loading,
                        files: files,
                        stagedFiles: staged,
                        stagedPaths: stagedPaths,
                        uncommittedPaths: uncommittedPaths,
                      )
                    : _buildPortrait(
                        context,
                        loading: loading,
                        files: files,
                        stagedFiles: staged,
                        stagedPaths: stagedPaths,
                        uncommittedPaths: uncommittedPaths,
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
