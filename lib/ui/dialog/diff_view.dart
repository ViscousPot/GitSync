import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/commit_actions.dart';
import 'package:GitSync/ui/component/diff_file.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/page/code_editor.dart';
import 'package:animated_reorderable_list/animated_reorderable_list.dart';
import 'package:collection/collection.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:sprintf/sprintf.dart';
import '../../../constant/dimens.dart';
import '../../../global.dart';
import '../../../ui/dialog/base_alert_dialog.dart';

final RegExp _insertionRegex = RegExp(r'\+{5}insertion\+{5}');
final RegExp _deletionRegex = RegExp(r'-{5}deletion-{5}');

String _shortSha(String reference) => reference.length >= 7 ? reference.substring(0, 7) : reference;

GitManagerRs.Diff? _diffFromEvent(Map<String, dynamic>? event) {
  final result = event?["result"];
  return result == null
      ? null
      : GitManagerRs.Diff(
          insertions: result["insertions"],
          deletions: result["deletions"],
          diffParts: result["diffParts"].map<String, Map<String, String>>(
            (key, value) => MapEntry<String, Map<String, String>>(
              "$key",
              value.map<String, String>((valueKey, valueValue) => MapEntry<String, String>("$valueKey", "$valueValue")),
            ),
          ),
        );
}

List<MapEntry<String, String>> _sortedDiffParts(GitManagerRs.Diff? diffSnapshotData) {
  final diffFiles =
      diffSnapshotData?.diffParts.map(
        (key, value) => MapEntry(
          key,
          value.entries
              .sortedBy((entry) => (int.tryParse(RegExp(r'\+([^,]+),').firstMatch(entry.key)?.group(1) ?? "") ?? 0))
              .map((entry) => "${entry.key}${entry.value}")
              .join("\n"),
        ),
      ) ??
      {};
  if (diffFiles.isEmpty) return [];
  var diffs = diffFiles.entries.sortedBy((entry) => entry.key.contains(conflictSeparator) ? entry.key.split(conflictSeparator).first : entry.key);
  if (diffFiles.keys.first.contains(conflictSeparator)) diffs = diffs.reversed.toList();
  return diffs;
}

int _editCount(RegExp regex, String text) => regex.allMatches(text).length;

Future<void> showDialog(
  BuildContext parentContext,
  List<GitManagerRs.Commit> recentCommits,
  (String?, String?) diffReferences,
  String titleText,
  (GitManagerRs.Commit, GitManagerRs.Commit?)? data, {
  String? openedFromFile,
  List<String> tags = const [],
  GitProvider? gitProvider,
  String? remoteWebUrl,
  Future<void> Function()? onRefresh,
}) async {
  if (diffReferences.$1 == null) {
    await _showLegacyFileDialog(parentContext, recentCommits, diffReferences, titleText, data, openedFromFile, tags);
    return;
  }
  final dirPath = (await uiSettingsManager.getGitDirPath())?.$2;
  await showUiSheet<void>(
    parentContext,
    builder: (_) => CommitDiffSheet(
      recentCommits: recentCommits,
      startRef: diffReferences.$1!,
      endRef: diffReferences.$2,
      titleText: titleText,
      data: data,
      tags: tags,
      dirPath: dirPath,
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      onRefresh: onRefresh,
    ),
  );
}

class CommitDiffSheet extends StatefulWidget {
  const CommitDiffSheet({
    super.key,
    required this.recentCommits,
    required this.startRef,
    required this.endRef,
    required this.titleText,
    required this.data,
    required this.tags,
    this.dirPath,
    this.gitProvider,
    this.remoteWebUrl,
    this.onRefresh,
  });

  final List<GitManagerRs.Commit> recentCommits;
  final String startRef;
  final String? endRef;
  final String titleText;
  final (GitManagerRs.Commit, GitManagerRs.Commit?)? data;
  final List<String> tags;
  final String? dirPath;
  final GitProvider? gitProvider;
  final String? remoteWebUrl;
  final Future<void> Function()? onRefresh;

  @override
  State<CommitDiffSheet> createState() => _CommitDiffSheetState();
}

class _CommitDiffSheetState extends State<CommitDiffSheet> {
  GitManagerRs.Diff? _diff;
  List<MapEntry<String, String>> _parts = const [];
  bool _loading = true;
  bool _copiedStart = false;
  bool _copiedEnd = false;
  bool _messageExpanded = false;
  final Set<int> _expandedFiles = {0};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final diff = await runGitOperation<GitManagerRs.Diff?>(LogType.CommitDiff, _diffFromEvent, {
        "startRef": widget.startRef,
        "endRef": widget.endRef,
      });
      if (!mounted) return;
      setState(() {
        _diff = diff;
        _parts = _sortedDiffParts(diff);
        _loading = false;
      });
    } catch (e, stackTrace) {
      Logger.logError(LogType.CommitDiff, e, stackTrace);
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refreshAfterAction() async {
    if (widget.onRefresh != null) {
      await widget.onRefresh!();
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(recentCommitsProvider.notifier).refresh();
    await container.read(recentCommitsProvider.notifier).loadDiffStats();
  }

  Future<void> _copyText(String text, {required bool start}) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() {
      if (start) {
        _copiedStart = true;
      } else {
        _copiedEnd = true;
      }
    });
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      if (start) {
        _copiedStart = false;
      } else {
        _copiedEnd = false;
      }
    });
  }

  Future<void> _openFileDiff(String path) async {
    final commitSha = widget.data?.$1.reference ?? widget.startRef;
    await showDialog(
      context,
      widget.recentCommits,
      (null, path),
      path,
      null,
      openedFromFile: _shortSha(commitSha),
      gitProvider: widget.gitProvider,
      remoteWebUrl: widget.remoteWebUrl,
      onRefresh: widget.onRefresh,
    );
  }

  void _openEditFile(String path) {
    final fullPath = widget.dirPath == null ? path : "${widget.dirPath}/$path";
    viewOrEditFile(context, fullPath);
  }

  Widget _shaChip(BuildContext context, {required String label, required bool copied, required bool primary, required VoidCallback? onTap}) =>
      InkWell(
        borderRadius: BorderRadius.all(cornerRadiusSM),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
          decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: copied
                      ? context.colours.tertiaryPositive
                      : onTap == null
                      ? context.colours.tertiaryLight
                      : primary
                      ? context.colours.primaryLight
                      : context.colours.secondaryLight,
                  fontSize: textLG,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(width: spaceXXXS),
              FaIcon(
                copied ? FontAwesomeIcons.clipboardCheck : FontAwesomeIcons.solidCopy,
                size: textSM,
                color: copied ? context.colours.primaryPositive : context.colours.tertiaryLight,
              ),
            ],
          ),
        ),
      );

  Widget _fileActionButton(BuildContext context, FaIconData icon, String label, VoidCallback onPressed) => TextButton.icon(
    onPressed: onPressed,
    style: ButtonStyle(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: WidgetStatePropertyAll(EdgeInsets.zero),
      backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
      visualDensity: VisualDensity.compact,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
    ),
    icon: FaIcon(icon, color: context.colours.tertiaryInfo, size: textSM),
    label: Text(
      label.toUpperCase(),
      style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, overflow: TextOverflow.ellipsis, fontWeight: FontWeight.w900),
    ),
  );

  Widget _tagRow(BuildContext context, List<String> tags) => Align(
    alignment: Alignment.centerRight,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        children: [
          for (final tag in tags)
            Padding(
              padding: EdgeInsets.only(left: spaceXS),
              child: Container(
                decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(FontAwesomeIcons.tag, size: textSM, color: context.colours.secondaryLight),
                    SizedBox(width: spaceXXXS),
                    Text(
                      tag.toUpperCase(),
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _buildHeader(BuildContext context) {
    final data = widget.data;
    final tags = data != null && data.$1.tags.isNotEmpty ? data.$1.tags : widget.tags;
    if (data == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: _shaChip(
              context,
              label: widget.titleText,
              copied: _copiedStart,
              primary: true,
              onTap: () => _copyText(widget.startRef, start: true),
            ),
          ),
          if (tags.isNotEmpty) ...[SizedBox(height: spaceSM), _tagRow(context, tags)],
        ],
      );
    }

    final commit = data.$1;
    final prevCommit = data.$2;
    final tagsForCommit = commit.tags.isNotEmpty ? commit.tags : widget.tags;
    final dateLabel = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(commit.timestamp * 1000));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spaceXL),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _shaChip(
                            context,
                            label: _shortSha(commit.reference),
                            copied: _copiedStart,
                            primary: true,
                            onTap: () => _copyText(commit.reference, start: true),
                          ),
                          SizedBox(height: spaceXXXXS),
                          Text(context.t.diffThis.toUpperCase(), style: uiTinyLabelStyle(context)),
                        ],
                      ),
                      SizedBox(width: spaceXS),
                      Padding(
                        padding: EdgeInsets.only(top: spaceXS),
                        child: FaIcon(FontAwesomeIcons.rightLeft, color: context.colours.tertiaryLight, size: textMD),
                      ),
                      SizedBox(width: spaceXS),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _shaChip(
                            context,
                            label: prevCommit == null ? 'EMPTY' : _shortSha(prevCommit.reference),
                            copied: _copiedEnd,
                            primary: false,
                            onTap: prevCommit == null ? null : () => _copyText(prevCommit.reference, start: false),
                          ),
                          SizedBox(height: spaceXXXXS),
                          Text(context.t.diffPrev.toUpperCase(), style: uiTinyLabelStyle(context)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: PopupMenuButton<String>(
                    color: context.colours.secondaryDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
                    position: PopupMenuPosition.under,
                    tooltip: context.t.actions,
                    onSelected: (action) async {
                      await handleCommitAction(
                        context,
                        action,
                        commit: commit,
                        recentCommits: widget.recentCommits,
                        gitProvider: widget.gitProvider,
                        remoteWebUrl: widget.remoteWebUrl,
                        onRefresh: _refreshAfterAction,
                      );
                    },
                    itemBuilder: (context) => buildCommitMenuItems(
                      context,
                      commit: commit,
                      recentCommits: widget.recentCommits,
                      gitProvider: widget.gitProvider,
                      remoteWebUrl: widget.remoteWebUrl,
                    ),
                    child: Container(
                      decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                      child: Center(
                        child: FaIcon(FontAwesomeIcons.ellipsisVertical, size: textMD, color: context.colours.primaryLight),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: spaceSM),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                commit.commitMessage,
                maxLines: _messageExpanded ? null : 1,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
              ),
            ),
            if (commit.commitMessage.contains('\n')) ...[
              SizedBox(width: spaceXXXXS),
              InkWell(
                onTap: () => setState(() => _messageExpanded = !_messageExpanded),
                child: Padding(
                  padding: EdgeInsets.all(spaceXXXS),
                  child: FaIcon(
                    _messageExpanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown,
                    size: textSM,
                    color: context.colours.secondaryLight,
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: spaceXXS),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Text(
                    commit.authorUsername,
                    maxLines: 1,
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: spaceSM),
                  Text(
                    '<',
                    style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                  Flexible(
                    child: Text(
                      commit.authorEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    '>',
                    style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            SizedBox(width: spaceXS),
            Container(
              padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
              decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusSM), color: context.colours.secondaryDark),
              child: Text(
                dateLabel,
                maxLines: 1,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        if (tagsForCommit.isNotEmpty) ...[SizedBox(height: spaceSM), _tagRow(context, tagsForCommit)],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight = MediaQuery.sizeOf(context).height - insets;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SafeArea(
        top: false,
        bottom: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: availableHeight * 0.85),
          child: Padding(
            padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceMD),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
                  ),
                ),
                SizedBox(height: spaceMD),
                _buildHeader(context),
                SizedBox(height: spaceXS),
                if (_loading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: spaceXS),
                    child: LinearProgressIndicator(
                      value: null,
                      backgroundColor: context.colours.secondaryDark,
                      color: context.colours.tertiaryDark,
                      borderRadius: BorderRadius.all(cornerRadiusMD),
                    ),
                  )
                else
                  Row(
                    children: [
                      Text('${_parts.length} ${context.t.filesChanged}'.toUpperCase(), style: uiTinyLabelStyle(context)),
                      Spacer(),
                      Text(
                        '+${_diff?.insertions ?? 0}',
                        style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textSM, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(width: spaceSM),
                      Text(
                        '-${_diff?.deletions ?? 0}',
                        style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textSM, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                SizedBox(height: spaceSM),
                if (_loading)
                  SizedBox(
                    height: spaceXXL,
                    child: Center(
                      child: SizedBox.square(
                        dimension: spaceXL,
                        child: CircularProgressIndicator(color: context.colours.primaryLight),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < _parts.length; i++)
                            _DiffFileCard(
                              path: _parts[i].key,
                              diffText: _parts[i].value,
                              additions: _editCount(_insertionRegex, _parts[i].value),
                              deletions: _editCount(_deletionRegex, _parts[i].value),
                              expanded: _expandedFiles.contains(i),
                              onToggle: () => setState(() {
                                if (_expandedFiles.contains(i)) {
                                  _expandedFiles.remove(i);
                                } else {
                                  _expandedFiles.add(i);
                                }
                              }),
                              onOpenFileDiff: () => _openFileDiff(_parts[i].key),
                              onOpenEditFile: () => _openEditFile(_parts[i].key),
                              fileButtonBuilder: _fileActionButton,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

typedef FileActionButtonBuilder = Widget Function(BuildContext context, FaIconData icon, String label, VoidCallback onPressed);

class _DiffFileCard extends StatelessWidget {
  const _DiffFileCard({
    required this.path,
    required this.diffText,
    required this.additions,
    required this.deletions,
    required this.expanded,
    required this.onToggle,
    required this.onOpenFileDiff,
    required this.onOpenEditFile,
    required this.fileButtonBuilder,
  });

  final String path;
  final String diffText;
  final int additions;
  final int deletions;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onOpenFileDiff;
  final VoidCallback onOpenEditFile;
  final FileActionButtonBuilder fileButtonBuilder;

  @override
  Widget build(BuildContext context) {
    final lineCount = diffText.isEmpty ? 1 : diffText.split('\n').length;
    final editorHeight = (lineCount * (textMD * 1.55) + spaceSM).clamp(spaceXXL, 280.0).toDouble();
    return Container(
      margin: EdgeInsets.only(bottom: spaceXS),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: SizedBox(
              height: 44,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: spaceSM),
                child: Row(
                  children: [
                    FaIcon(
                      expanded ? FontAwesomeIcons.chevronDown : FontAwesomeIcons.chevronRight,
                      size: textSM,
                      color: expanded ? context.colours.secondaryLight : context.colours.primaryLight,
                    ),
                    SizedBox(width: spaceXS),
                    Expanded(
                      child: Text(
                        path,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(width: spaceXS),
                    Text(
                      '+$additions',
                      style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textXS, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(width: spaceSM),
                    Text(
                      '-$deletions',
                      style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textXS, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded) ...[
            Divider(height: 1, color: context.colours.tertiaryDark),
            SizedBox(height: spaceXS),
            Row(
              children: [
                SizedBox(width: spaceSM),
                Expanded(child: fileButtonBuilder(context, FontAwesomeIcons.scroll, '${context.t.open} ${context.t.fileDiff}', onOpenFileDiff)),
                SizedBox(width: spaceSM),
                Expanded(child: fileButtonBuilder(context, FontAwesomeIcons.filePen, context.t.openEditFile, onOpenEditFile)),
                SizedBox(width: spaceSM),
              ],
            ),
            SizedBox(height: spaceXS),
            if (diffText.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
                child: SizedBox(
                  height: editorHeight,
                  width: double.infinity,
                  child: Editor(type: EditorType.DIFF, text: diffText),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

Future<void> _showLegacyFileDialog(
  BuildContext parentContext,
  List<GitManagerRs.Commit> recentCommits,
  (String?, String?) diffReferences,
  String titleText,
  (GitManagerRs.Commit, GitManagerRs.Commit?)? data, [
  String? openedFromFile,
  List<String> tags = const [],
]) async {
  bool copiedStartCommitReference = false;
  bool copiedEndCommitReference = false;
  bool commitMessageExpanded = false;

  if (diffReferences.$2 == null) return;

  final dirPath = (await uiSettingsManager.getGitDirPath())?.$2;

  Future<List<MapEntry<String, String>>> getDiffParts(GitManagerRs.Diff? diffSnapshotData) async {
    final diffFiles =
        diffSnapshotData?.diffParts.map(
          (key, value) => MapEntry(
            key,
            value.entries
                .sortedBy((entry) => (int.tryParse(RegExp(r'\+([^,]+),').firstMatch(entry.key)?.group(1) ?? "") ?? 0))
                .map((entry) => "${entry.key}${entry.value}")
                .join("\n"),
          ),
        ) ??
        {};
    List<MapEntry<String, String>> diffs = diffFiles.entries.sortedBy(
      (entry) => entry.key.contains(conflictSeparator) ? entry.key.split(conflictSeparator).first : entry.key,
    );
    if (diffFiles.entries.isEmpty) return [];

    if (diffFiles.keys.first.contains(conflictSeparator)) diffs = diffs.reversed.toList();

    return diffs;
  }

  ValueNotifier<GitManagerRs.Diff?> diffNotifier = ValueNotifier(null);
  ValueNotifier<List<MapEntry<String, String>>> diffPartsNotifier = ValueNotifier([]);
  ValueNotifier<bool> loading = ValueNotifier(false);

  initAsync(() async {
    loading.value = true;
    diffNotifier.value = await (diffReferences.$1 == null
        ? runGitOperation(LogType.FileDiff, (event) {
            final result = event?["result"];
            return result == null
                ? null
                : GitManagerRs.Diff(
                    insertions: result["insertions"],
                    deletions: result["deletions"],
                    diffParts: result["diffParts"].map<String, Map<String, String>>(
                      (key, value) => MapEntry<String, Map<String, String>>(
                        "$key",
                        value.map<String, String>((valueKey, valueValue) => MapEntry<String, String>("$valueKey", "$valueValue")),
                      ),
                    ),
                  );
          }, {"filePath": diffReferences.$2!})
        : runGitOperation(LogType.CommitDiff, (event) {
            final result = event?["result"];
            return result == null
                ? null
                : GitManagerRs.Diff(
                    insertions: result["insertions"],
                    deletions: result["deletions"],
                    diffParts: result["diffParts"].map<String, Map<String, String>>(
                      (key, value) => MapEntry<String, Map<String, String>>(
                        "$key",
                        value.map<String, String>((valueKey, valueValue) => MapEntry<String, String>("$valueKey", "$valueValue")),
                      ),
                    ),
                  );
          }, {"startRef": diffReferences.$1!, "endRef": diffReferences.$2!}));

    print(diffNotifier.value);
    diffPartsNotifier.value = await getDiffParts(diffNotifier.value);
    loading.value = false;
  });

  return await mat.showDialog(
    context: parentContext,
    barrierColor: Colors.transparent,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (context, setState) {
        void copyStartCommitReference() async {
          copiedStartCommitReference = true;
          setState(() {});

          await Clipboard.setData(ClipboardData(text: data?.$1.reference ?? ""));

          await Future.delayed(Duration(seconds: 2), () {
            copiedStartCommitReference = false;
            setState(() {});
          });
        }

        void copyEndCommitReference() async {
          copiedEndCommitReference = true;
          setState(() {});

          await Clipboard.setData(ClipboardData(text: data?.$1.reference ?? ""));

          await Future.delayed(Duration(seconds: 2), () {
            copiedEndCommitReference = false;
            setState(() {});
          });
        }

        return BetterOrientationBuilder(
          builder: (context, orientation) => ValueListenableBuilder(
            valueListenable: diffNotifier,
            builder: (context, diffSnapshot, child) => BaseAlertDialog(
              expandable: true,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: data == null
                            ? null
                            : () {
                                copyStartCommitReference();
                              },
                        child: Row(
                          children: [
                            if (data != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: spaceXS),
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                  constraints: BoxConstraints(),
                                  onPressed: () async => copyStartCommitReference(),
                                  icon: FaIcon(
                                    copiedStartCommitReference ? FontAwesomeIcons.clipboardCheck : FontAwesomeIcons.solidCopy,
                                    size: copiedStartCommitReference ? textMD : textSM,
                                    color: copiedStartCommitReference ? context.colours.primaryPositive : context.colours.tertiaryLight,
                                  ),
                                ),
                              ),
                            if (data != null) SizedBox(width: spaceXXXXS),
                            SizedBox(
                              width: data != null ? null : MediaQuery.of(context).size.width - (spaceXXL * 2),
                              child: ExtendedText(
                                "${(data != null ? titleText : titleText.replaceAll("$dirPath/", "")).toUpperCase()}",
                                maxLines: data != null ? null : 1,
                                textAlign: TextAlign.center,
                                overflowWidget: TextOverflowWidget(
                                  position: TextOverflowPosition.start,
                                  child: Text(
                                    "…",
                                    style: TextStyle(color: context.colours.primaryLight, fontSize: textXL),
                                  ),
                                ),
                                style: TextStyle(
                                  color: copiedStartCommitReference ? context.colours.tertiaryPositive : context.colours.primaryLight,
                                  fontSize: textXL,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (data != null) ...[
                        SizedBox(width: spaceXS),
                        FaIcon(FontAwesomeIcons.rightLeft, color: context.colours.tertiaryLight, size: textMD),
                        SizedBox(width: spaceXS),
                        GestureDetector(
                          onTap: data.$2 == null
                              ? null
                              : () {
                                  copyEndCommitReference();
                                },
                          child: Row(
                            children: [
                              Text(
                                (data.$2?.reference.substring(0, 7) ?? "EMPTY").toUpperCase(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: copiedEndCommitReference ? context.colours.tertiaryPositive : context.colours.secondaryLight,
                                  fontSize: textXL,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: spaceXXXXS),
                              Padding(
                                padding: EdgeInsets.only(bottom: spaceXS),
                                child: data.$2 == null
                                    ? null
                                    : IconButton(
                                        padding: EdgeInsets.zero,
                                        style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                        constraints: BoxConstraints(),
                                        onPressed: () async => copyEndCommitReference(),
                                        icon: FaIcon(
                                          copiedEndCommitReference ? FontAwesomeIcons.clipboardCheck : FontAwesomeIcons.solidCopy,
                                          size: copiedEndCommitReference ? textMD : textSM,
                                          color: copiedEndCommitReference ? context.colours.primaryPositive : context.colours.tertiaryLight,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (data != null) ...[
                    SizedBox(height: spaceXS),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Container(
                                  constraints: BoxConstraints(maxHeight: textSM * 5),
                                  child: ShaderMask(
                                    shaderCallback: (Rect rect) {
                                      return LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [Colors.transparent, Colors.transparent, Colors.transparent, Colors.black],
                                        stops: [0, 0.05, 0.95, 1.0],
                                      ).createShader(rect);
                                    },
                                    blendMode: BlendMode.dstOut,
                                    child: SingleChildScrollView(
                                      child: Text(
                                        data.$1.commitMessage.contains("\n") && !commitMessageExpanded
                                            ? data.$1.commitMessage.split("\n").first
                                            : data.$1.commitMessage,
                                        maxLines: commitMessageExpanded ? null : 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.left,
                                        softWrap: true,
                                        style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (data.$1.commitMessage.contains("\n")) ...[
                                SizedBox(width: spaceXXXXS),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: spaceXXXXS),
                                  child: IconButton(
                                    padding: EdgeInsets.all(spaceXXXS),
                                    style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                    visualDensity: VisualDensity.compact,
                                    constraints: BoxConstraints(),
                                    onPressed: () async {
                                      commitMessageExpanded = !commitMessageExpanded;
                                      setState(() {});
                                    },
                                    icon: FaIcon(commitMessageExpanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown, size: textSM),
                                  ),
                                ),
                                SizedBox(width: spaceXXXXS),
                              ],
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: spaceXXXS, vertical: spaceXXXXS),
                          decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusXS), color: context.colours.secondaryDark),
                          child: Text(
                            "${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(data.$1.timestamp * 1000))}",
                            maxLines: 1,
                            style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (data != null) ...[
                    SizedBox(height: spaceXXS),
                    SizedBox(
                      width: double.infinity,
                      child: Row(
                        children: [
                          Text(
                            "${data.$1.authorUsername}",
                            textAlign: TextAlign.left,
                            maxLines: 1,
                            style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: spaceSM),
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  "\<",
                                  textAlign: TextAlign.left,
                                  maxLines: 1,
                                  style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                ),
                                Flexible(
                                  child: Text(
                                    "${data.$1.authorEmail}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Text(
                                  "\>",
                                  textAlign: TextAlign.left,
                                  maxLines: 1,
                                  style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (tags.isNotEmpty && data != null) ...[
                    SizedBox(height: spaceXXS),
                    SizedBox(
                      width: double.infinity,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Row(
                          children: tags
                              .map(
                                (tag) => Padding(
                                  padding: EdgeInsets.only(left: spaceXXS),
                                  child: Container(
                                    decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusXS)),
                                    padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        FaIcon(FontAwesomeIcons.tag, size: textXXS, color: context.colours.tertiaryLight),
                                        SizedBox(width: spaceXXXXS),
                                        Text(
                                          tag.toUpperCase(),
                                          style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: spaceXS),
                  ValueListenableBuilder(
                    valueListenable: loading,
                    builder: (context, snapshot, child) => Center(
                      child: LinearProgressIndicator(
                        value: null,
                        backgroundColor: snapshot ? context.colours.secondaryDark : Colors.transparent,
                        color: snapshot ? context.colours.tertiaryDark : Colors.transparent,
                        borderRadius: BorderRadius.all(cornerRadiusMD),
                      ),
                    ),
                  ),
                  diffSnapshot == null
                      ? Center(
                          child: LinearProgressIndicator(
                            value: null,
                            backgroundColor: context.colours.secondaryDark,
                            color: context.colours.tertiaryDark,
                            borderRadius: BorderRadius.all(cornerRadiusMD),
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.symmetric(horizontal: spaceXS),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${diffSnapshot.diffParts.keys.length} ${diffReferences.$1 == null ? context.t.commits : context.t.filesChanged}",
                                textAlign: TextAlign.center,
                                // style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textMD, fontWeight: FontWeight.bold),
                                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                              ),
                              Row(
                                children: [
                                  Text(
                                    sprintf(context.t.additions, [diffSnapshot.insertions]),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textMD, fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(width: spaceMD),
                                  Text(
                                    sprintf(context.t.deletions, [diffSnapshot.deletions]),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textMD, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                ],
              ),
              contentPadding: EdgeInsets.only(top: spaceXS),
              content: ValueListenableBuilder(
                valueListenable: diffPartsNotifier,
                builder: (context, diffPartsSnapshot, child) => diffSnapshot == null
                    ? Center(
                        child: SizedBox.square(
                          dimension: spaceXL,
                          child: CircularProgressIndicator(color: context.colours.primaryLight),
                        ),
                      )
                    : SizedBox(
                        width: double.maxFinite,
                        child: AnimatedListView(
                          items: diffPartsSnapshot,
                          shrinkWrap: true,
                          scrollDirection: Axis.vertical,
                          isSameItem: (a, b) => a == b,
                          itemBuilder: (context, index) => DiffFile(
                            key: Key(diffPartsSnapshot[index].key),
                            orientation: orientation,
                            openedFromFile: openedFromFile,
                            recentCommits,
                            diffPartsSnapshot[index],
                            titleText,
                            index == 0,
                          ),
                        ),
                      ),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: <Widget>[],
            ),
          ),
        );
      },
    ),
  );
}
