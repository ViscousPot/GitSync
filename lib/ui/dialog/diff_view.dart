import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/commit_actions.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/page/code_editor.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:sprintf/sprintf.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../constant/dimens.dart';
import '../../../global.dart';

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
  if (diffReferences.$2 == null) return;
  final dirPath = (await uiSettingsManager.getGitDirPath())?.$2;
  if (diffReferences.$1 == null) {
    final filePath = diffReferences.$2!;
    final relativePath = dirPath == null ? titleText : titleText.replaceAll("$dirPath/", "");
    await showUiSheet<void>(
      parentContext,
      builder: (_) => FileDiffSheet(
        recentCommits: recentCommits,
        filePath: filePath,
        titleText: relativePath,
        openedFromFile: openedFromFile,
        dirPath: dirPath,
        gitProvider: gitProvider,
        remoteWebUrl: remoteWebUrl,
        onRefresh: onRefresh,
      ),
    );
    return;
  }
  final signingExpected = data != null && (await uiSettingsManager.getGitCommitSigningCredentials()) != null;
  final signature = data == null ? null : await GitManager.getCommitSignature(data.$1.reference);
  await showUiSheet<void>(
    parentContext,
    builder: (_) => CommitDiffSheet(
      recentCommits: recentCommits,
      startRef: diffReferences.$1!,
      endRef: diffReferences.$2,
      titleText: titleText,
      data: data,
      tags: tags,
      openedFromFile: openedFromFile,
      dirPath: dirPath,
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      onRefresh: onRefresh,
      signature: signature,
      signingExpected: signingExpected,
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
    this.openedFromFile,
    this.dirPath,
    this.gitProvider,
    this.remoteWebUrl,
    this.onRefresh,
    this.signature,
    this.signingExpected = false,
  });

  final List<GitManagerRs.Commit> recentCommits;
  final String startRef;
  final String? endRef;
  final String titleText;
  final (GitManagerRs.Commit, GitManagerRs.Commit?)? data;
  final List<String> tags;
  final String? openedFromFile;
  final String? dirPath;
  final GitProvider? gitProvider;
  final String? remoteWebUrl;
  final Future<void> Function()? onRefresh;
  final GitManagerRs.CommitSignature? signature;
  final bool signingExpected;

  @override
  State<CommitDiffSheet> createState() => _CommitDiffSheetState();
}

class _CommitDiffSheetState extends State<CommitDiffSheet> {
  GitManagerRs.Diff? _diff;
  List<MapEntry<String, String>> _parts = const [];
  bool _loading = true;
  bool _copiedStart = false;
  bool _copiedEnd = false;
  bool _copiedKey = false;
  bool _messageExpanded = false;
  bool _signatureExpanded = false;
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
    if (widget.openedFromFile != null && widget.openedFromFile == path) {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      return;
    }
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

  Future<void> _copyKey(String fingerprint) async {
    if (fingerprint.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: fingerprint));
    if (!mounted) return;
    setState(() => _copiedKey = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _copiedKey = false);
  }

  ({FaIconData icon, Color colour, String title, String body, String? verifiedBy})? _signatureInfo(BuildContext context) {
    final signature = widget.signature;
    final t = context.t;
    if (signature == null) {
      if (!widget.signingExpected || widget.data == null) return null;
      return (
        icon: FontAwesomeIcons.triangleExclamation,
        colour: context.colours.tertiaryWarning,
        title: t.diffSignatureNotSignedTitle,
        body: t.diffSignatureNotSignedBody,
        verifiedBy: null,
      );
    }
    switch (signature.status) {
      case 'verified':
        final type = signature.signatureType;
        final article = type == 'SSH' ? 'an' : 'a';
        final signer = signature.signer ?? widget.data?.$1.authorUsername ?? '';
        return (
          icon: FontAwesomeIcons.shield,
          colour: context.colours.tertiaryPositive,
          title: t.diffSignatureVerifiedTitle,
          body: sprintf(t.diffSignatureVerifiedBody, [article, type, signer]),
          verifiedBy: t.diffSignatureVerifiedByGithub,
        );
      case 'verifiedLocal':
        final unpushed = widget.data?.$1.unpushed ?? true;
        return (
          icon: FontAwesomeIcons.shield,
          colour: context.colours.tertiaryPositive,
          title: t.diffSignatureLocalTitle,
          body: unpushed ? t.diffSignatureLocalBody : t.diffSignatureLocalPushedBody,
          verifiedBy: t.diffSignatureVerifiedByLocal,
        );
      default:
        final reason = signature.reason == 'invalid' ? t.diffSignatureInvalidReason : signature.reason;
        return (
          icon: FontAwesomeIcons.shieldHalved,
          colour: context.colours.secondaryLight,
          title: t.diffSignatureUnverifiedTitle,
          body: reason ?? t.diffSignatureUnverifiedBody,
          verifiedBy: null,
        );
    }
  }

  Widget _signatureRow(BuildContext context, String label, Widget value) => Padding(
    padding: EdgeInsets.only(top: spaceXS),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(width: 88, child: Text(label.toUpperCase(), style: uiTinyLabelStyle(context))),
        Expanded(child: value),
      ],
    ),
  );

  Widget _signatureValue(BuildContext context, String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
  );

  Widget _signatureDetails(BuildContext context, ({FaIconData icon, Color colour, String title, String body, String? verifiedBy}) info) {
    final signature = widget.signature;
    final fingerprint = signature?.fingerprint;
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _signatureExpanded = !_signatureExpanded),
            child: Padding(
              padding: EdgeInsets.all(spaceSM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      FaIcon(info.icon, size: textSM, color: info.colour),
                      SizedBox(width: spaceXS),
                      Expanded(
                        child: Text(
                          info.title,
                          style: TextStyle(color: info.colour, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(width: spaceXS),
                      FaIcon(
                        _signatureExpanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown,
                        size: textSM,
                        color: context.colours.secondaryLight,
                      ),
                    ],
                  ),
                  SizedBox(height: spaceXXXS),
                  Text(
                    info.body,
                    maxLines: _signatureExpanded ? null : 1,
                    overflow: _signatureExpanded ? null : TextOverflow.ellipsis,
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          if (signature != null && _signatureExpanded)
            Padding(
              padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
              child: Column(
                children: [
                  _signatureRow(context, context.t.diffSignatureTypeLabel, _signatureValue(context, signature.signatureType)),
                  if (fingerprint != null && fingerprint.isNotEmpty)
                    _signatureRow(
                      context,
                      context.t.diffSignatureKeyLabel,
                      InkWell(
                        borderRadius: BorderRadius.all(cornerRadiusSM),
                        onTap: () => _copyKey(fingerprint),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                fingerprint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.colours.primaryLight,
                                  fontSize: textXS,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'RobotoMono',
                                ),
                              ),
                            ),
                            SizedBox(width: spaceXS),
                            FaIcon(
                              _copiedKey ? FontAwesomeIcons.check : FontAwesomeIcons.copy,
                              size: textSM,
                              color: _copiedKey ? context.colours.tertiaryPositive : context.colours.secondaryLight,
                            ),
                          ],
                        ),
                      ),
                    ),
                  _signatureRow(
                    context,
                    context.t.diffSignatureSignerLabel,
                    _signatureValue(context, signature.signer ?? widget.data?.$1.authorUsername ?? ''),
                  ),
                  _signatureRow(
                    context,
                    context.t.diffSignatureVerifiedByLabel,
                    _signatureValue(context, info.verifiedBy ?? context.t.diffSignatureNotVerified),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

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
        if (_signatureInfo(context) != null) ...[SizedBox(height: spaceSM), _signatureDetails(context, _signatureInfo(context)!)],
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
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXS),
      child: Material(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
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
      ),
    );
  }
}

class _FileDiffEntry {
  const _FileDiffEntry({
    required this.reference,
    required this.timestampMs,
    required this.commitMessage,
    required this.diffText,
    required this.additions,
    required this.deletions,
  });

  final String reference;
  final int timestampMs;
  final String commitMessage;
  final String diffText;
  final int additions;
  final int deletions;
}

List<_FileDiffEntry> _parseFileDiffEntries(List<MapEntry<String, String>> parts) {
  return parts.map((entry) {
    final keyParts = entry.key.split(conflictSeparator);
    final timestampMs = int.tryParse(keyParts.first) ?? 0;
    final reference = keyParts.length > 1 ? keyParts[1] : entry.key;
    final message = keyParts.length > 2 ? keyParts.sublist(2).join(conflictSeparator) : '';
    return _FileDiffEntry(
      reference: reference,
      timestampMs: timestampMs,
      commitMessage: message,
      diffText: entry.value,
      additions: _editCount(_insertionRegex, entry.value),
      deletions: _editCount(_deletionRegex, entry.value),
    );
  }).toList();
}

class FileDiffSheet extends StatefulWidget {
  const FileDiffSheet({
    super.key,
    required this.recentCommits,
    required this.filePath,
    required this.titleText,
    this.openedFromFile,
    this.dirPath,
    this.gitProvider,
    this.remoteWebUrl,
    this.onRefresh,
  });

  final List<GitManagerRs.Commit> recentCommits;
  final String filePath;
  final String titleText;
  final String? openedFromFile;
  final String? dirPath;
  final GitProvider? gitProvider;
  final String? remoteWebUrl;
  final Future<void> Function()? onRefresh;

  @override
  State<FileDiffSheet> createState() => _FileDiffSheetState();
}

class _FileDiffSheetState extends State<FileDiffSheet> {
  GitManagerRs.Diff? _diff;
  List<_FileDiffEntry> _commits = const [];
  bool _loading = true;
  final Set<int> _expandedCommits = {0};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final diff = await runGitOperation<GitManagerRs.Diff?>(LogType.FileDiff, _diffFromEvent, {"filePath": widget.filePath});
      if (!mounted) return;
      setState(() {
        _diff = diff;
        _commits = _parseFileDiffEntries(_sortedDiffParts(diff));
        _loading = false;
      });
    } catch (e, stackTrace) {
      Logger.logError(LogType.FileDiff, e, stackTrace);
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

  String _ageLabel(int timestampMs) {
    if (timestampMs <= 0) return '';
    return timeago
        .format(DateTime.fromMillisecondsSinceEpoch(timestampMs), locale: 'en')
        .replaceFirstMapped(RegExp(r'^[A-Z]'), (match) => match.group(0)!.toLowerCase());
  }

  Future<void> _openCommit(_FileDiffEntry entry) async {
    if (widget.openedFromFile != null && _shortSha(entry.reference) == widget.openedFromFile) {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      return;
    }
    final commitIndex = widget.recentCommits.indexWhere((commit) => commit.reference == entry.reference);
    final commit = commitIndex >= 0 ? widget.recentCommits[commitIndex] : null;
    final prevCommit = commitIndex >= 0 && commitIndex + 1 < widget.recentCommits.length ? widget.recentCommits[commitIndex + 1] : null;
    if (commit != null) {
      await showDialog(
        context,
        widget.recentCommits,
        (commit.reference, prevCommit?.reference),
        _shortSha(commit.reference),
        (commit, prevCommit),
        openedFromFile: widget.filePath,
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        onRefresh: _refreshAfterAction,
      );
    } else {
      await showDialog(
        context,
        widget.recentCommits,
        (entry.reference, '${entry.reference}^'),
        _shortSha(entry.reference),
        null,
        openedFromFile: widget.filePath,
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        onRefresh: _refreshAfterAction,
      );
    }
  }

  void _openEditFile() {
    final fullPath = widget.dirPath == null ? widget.filePath : "${widget.dirPath}/${widget.filePath}";
    viewOrEditFile(context, fullPath);
  }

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
                Text(
                  widget.titleText,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: spaceSM),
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
                      Text('${_commits.length} ${context.t.commits}'.toUpperCase(), style: uiTinyLabelStyle(context)),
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
                          for (var i = 0; i < _commits.length; i++)
                            _DiffCommitCard(
                              entry: _commits[i],
                              ageLabel: _ageLabel(_commits[i].timestampMs),
                              expanded: _expandedCommits.contains(i),
                              onToggle: () => setState(() {
                                if (_expandedCommits.contains(i)) {
                                  _expandedCommits.remove(i);
                                } else {
                                  _expandedCommits.add(i);
                                }
                              }),
                              onOpenCommit: () => _openCommit(_commits[i]),
                              onOpenEditFile: _openEditFile,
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

class _DiffCommitCard extends StatelessWidget {
  const _DiffCommitCard({
    required this.entry,
    required this.ageLabel,
    required this.expanded,
    required this.onToggle,
    required this.onOpenCommit,
    required this.onOpenEditFile,
    required this.fileButtonBuilder,
  });

  final _FileDiffEntry entry;
  final String ageLabel;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onOpenCommit;
  final VoidCallback onOpenEditFile;
  final FileActionButtonBuilder fileButtonBuilder;

  @override
  Widget build(BuildContext context) {
    final lineCount = entry.diffText.isEmpty ? 1 : entry.diffText.split('\n').length;
    final editorHeight = (lineCount * (textMD * 1.55) + spaceSM).clamp(spaceXXL, 280.0).toDouble();
    final message = entry.commitMessage.split('\n').first;
    final shortSha = _shortSha(entry.reference).toUpperCase();
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXS),
      child: Material(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onToggle,
              child: Padding(
                padding: EdgeInsets.only(left: spaceSM, right: spaceSM, top: spaceXS, bottom: spaceXS),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: spaceXXXS),
                      child: FaIcon(
                        expanded ? FontAwesomeIcons.chevronDown : FontAwesomeIcons.chevronRight,
                        size: textSM,
                        color: expanded ? context.colours.secondaryLight : context.colours.primaryLight,
                      ),
                    ),
                    SizedBox(width: spaceXS),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: spaceXXXS),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: spaceXXXS, vertical: spaceXXXXS),
                                decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                                child: Text(
                                  shortSha,
                                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
                                ),
                              ),
                              SizedBox(width: spaceXS),
                              Expanded(
                                child: Text(
                                  ageLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                                ),
                              ),
                              SizedBox(width: spaceXS),
                              Text(
                                '+${entry.additions}',
                                style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textXS, fontWeight: FontWeight.w900),
                              ),
                              SizedBox(width: spaceSM),
                              Text(
                                '-${entry.deletions}',
                                style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textXS, fontWeight: FontWeight.w900),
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
            if (expanded) ...[
              Divider(height: 1, color: context.colours.tertiaryDark),
              SizedBox(height: spaceXS),
              Row(
                children: [
                  SizedBox(width: spaceSM),
                  Expanded(child: fileButtonBuilder(context, FontAwesomeIcons.codeCommit, '${context.t.open} ${context.t.commit}', onOpenCommit)),
                  SizedBox(width: spaceSM),
                  Expanded(child: fileButtonBuilder(context, FontAwesomeIcons.filePen, context.t.openEditFile, onOpenEditFile)),
                  SizedBox(width: spaceSM),
                ],
              ),
              SizedBox(height: spaceXS),
              if (entry.diffText.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
                  child: SizedBox(
                    height: editorHeight,
                    width: double.infinity,
                    child: Editor(type: EditorType.DIFF, text: entry.diffText),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
