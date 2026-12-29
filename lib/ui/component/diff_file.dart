import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/src/rust/api/git_manager.dart' as GitManagerRs;
import 'package:GitSync/ui/page/code_editor.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../dialog/diff_view.dart' as DiffViewDialog;

final insertionRegex = RegExp(r'\+{5}insertion\+{5}');
final deletionRegex = RegExp(r'-{5}deletion-{5}');

class DiffFile extends ConsumerStatefulWidget {
  DiffFile(this.recentCommits, this.entry, this.filePath, this.expandedDefault, {required this.orientation, required this.openedFromFile, super.key});

  final List<GitManagerRs.Commit> recentCommits;
  final MapEntry<String, String> entry;
  final String filePath;
  final bool expandedDefault;
  final Orientation orientation;
  final String? openedFromFile;

  @override
  ConsumerState<DiffFile> createState() => _DiffFileState();
}

class _DiffFileState extends ConsumerState<DiffFile> with AutomaticKeepAliveClientMixin {
  bool expanded = false;
  int insertions = 0;
  int deletions = 0;
  double _maxContentHeight = spaceXXL;
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    expanded = widget.expandedDefault;
    insertions = insertionRegex.allMatches(widget.entry.value).length;
    deletions = deletionRegex.allMatches(widget.entry.value).length;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateMaxScrollExtent();
    });

    scrollController.addListener(_calculateMaxScrollExtent);
  }

  void _calculateMaxScrollExtent() async {
    final result = await waitFor(() async => !scrollController.hasClients, maxWaitSeconds: 1);
    if (result == true) {
      return;
    }

    if (!mounted) return;

    setState(() {
      _maxContentHeight = scrollController.position.maxScrollExtent + scrollController.position.viewportDimension + spaceSM;
    });
  }

  List<(String, int)> splitTextWithMarkers(String text) {
    if (!text.contains(insertionRegex) && !text.contains(deletionRegex)) {
      return [(text, 0)];
    }

    List<(String, int)> segments = [];

    for (var match in deletionRegex.allMatches(text)) {
      int nextMarkerIndex = text.indexOf(insertionRegex, match.end);
      if (nextMarkerIndex == -1) {
        nextMarkerIndex = text.length;
      }

      segments.add((text.substring(match.end, nextMarkerIndex), -1));
      break;
    }

    for (var match in insertionRegex.allMatches(text)) {
      int nextMarkerIndex = text.indexOf(deletionRegex, match.end);
      if (nextMarkerIndex == -1) {
        nextMarkerIndex = text.length;
      }

      segments.add((text.substring(match.end, nextMarkerIndex), 1));
      break;
    }

    if (segments.isEmpty) {
      return [(text, 0)];
    }

    setState(() {});
    return segments;
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
      margin: EdgeInsets.only(left: spaceSM * 2, right: spaceSM * 2, bottom: spaceSM),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: expanded ? context.colours.tertiaryDark : Colors.transparent)),
            ),
            child: TextButton.icon(
              onPressed: () async {
                expanded = !expanded;
                setState(() {});
                _calculateMaxScrollExtent();
              },
              style: ButtonStyle(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: WidgetStatePropertyAll(EdgeInsets.zero),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: cornerRadiusSM,
                      topRight: cornerRadiusSM,
                      bottomLeft: expanded ? Radius.zero : cornerRadiusSM,
                      bottomRight: expanded ? Radius.zero : cornerRadiusSM,
                    ),
                    side: BorderSide.none,
                  ),
                ),
              ),
              iconAlignment: IconAlignment.start,
              icon: Padding(
                padding: EdgeInsets.only(left: spaceSM),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    FaIcon(FontAwesomeIcons.chevronRight, color: expanded ? Colors.transparent : context.colours.primaryLight, size: textSM),
                    FaIcon(FontAwesomeIcons.chevronDown, color: expanded ? context.colours.secondaryLight : Colors.transparent, size: textSM),
                  ],
                ),
              ),
              label: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: spaceXXS),
                      child: Flex(
                        direction: widget.orientation == Orientation.portrait ? Axis.vertical : Axis.horizontal,
                        crossAxisAlignment: widget.orientation == Orientation.portrait ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
                        mainAxisAlignment: widget.orientation == Orientation.portrait ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            flex: widget.orientation == Orientation.portrait ? 0 : 1,
                            child: Row(
                              children: [
                                if (widget.orientation == Orientation.portrait && widget.entry.key.contains(conflictSeparator) && !expanded) ...[
                                  Container(
                                    decoration: BoxDecoration(color: context.colours.secondaryLight, borderRadius: BorderRadius.all(cornerRadiusXS)),
                                    padding: EdgeInsets.symmetric(horizontal: spaceXXXS, vertical: spaceXXXXS),
                                    child: Text(
                                      widget.entry.key.split(conflictSeparator)[1].substring(0, 7).toUpperCase(),
                                      style: TextStyle(color: context.colours.tertiaryDark, fontSize: textXXS, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(width: spaceXS),
                                ],
                                Flexible(
                                  child: ExtendedText(
                                    widget.entry.key.contains(conflictSeparator)
                                        ? widget.entry.key.split(conflictSeparator).last.split("\n").first
                                        : widget.entry.key,
                                    maxLines: 1,
                                    textAlign: TextAlign.start,
                                    overflowWidget: TextOverflowWidget(
                                      position: TextOverflowPosition.middle,
                                      child: Text(
                                        "…",
                                        style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
                                      ),
                                    ),
                                    style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: spaceXXXXS),
                          if (widget.entry.key.contains(conflictSeparator) && (widget.orientation == Orientation.landscape || expanded)) ...[
                            SizedBox(height: spaceXXXXS),
                            Flexible(
                              flex: widget.orientation == Orientation.portrait ? 0 : 1,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: widget.orientation == Orientation.portrait
                                          ? MainAxisAlignment.spaceBetween
                                          : MainAxisAlignment.end,
                                      children:
                                          (widget.orientation == Orientation.portrait
                                          ? (List<Widget> i) => i
                                          : (List<Widget> i) => i.reversed.toList())([
                                            Container(
                                              decoration: BoxDecoration(
                                                color: context.colours.secondaryLight,
                                                borderRadius: BorderRadius.all(cornerRadiusXS),
                                              ),
                                              padding: EdgeInsets.symmetric(horizontal: spaceXXXS, vertical: spaceXXXXS),
                                              child: Text(
                                                widget.entry.key.split(conflictSeparator)[1].substring(0, 7).toUpperCase(),
                                                style: TextStyle(color: context.colours.tertiaryDark, fontSize: textXS, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                            SizedBox(width: spaceMD),
                                            Flexible(
                                              child: ExtendedText(
                                                timeago
                                                    .format(
                                                      DateTime.fromMillisecondsSinceEpoch(
                                                        int.tryParse(widget.entry.key.split(conflictSeparator).first) ?? 0 * 1000,
                                                      ),
                                                      locale: 'en',
                                                    )
                                                    .replaceFirstMapped(RegExp(r'^[A-Z]'), (match) => match.group(0)!.toLowerCase()),
                                                maxLines: 1,
                                                textAlign: TextAlign.end,
                                                overflowWidget: TextOverflowWidget(
                                                  position: TextOverflowPosition.start,
                                                  child: Text(
                                                    "…",
                                                    style: TextStyle(
                                                      color: context.colours.secondaryLight,
                                                      fontSize: textSM,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                style: TextStyle(
                                                  color: context.colours.secondaryLight,
                                                  fontSize: textSM,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ]),
                                    ),
                                  ),
                                  if (widget.entry.key.contains(conflictSeparator) && expanded)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        SizedBox(width: spaceMD),
                                        Text(
                                          sprintf(context.t.additions, [insertions]),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textSM, fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(width: spaceMD, height: spaceXXS),
                                        Text(
                                          sprintf(context.t.deletions, [deletions]),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textSM, fontWeight: FontWeight.bold),
                                        ),
                                        // SizedBox(width: spaceSM),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (widget.entry.key.contains(conflictSeparator) && expanded) SizedBox(width: spaceSM),
                  if (!(widget.entry.key.contains(conflictSeparator) && expanded))
                    Row(
                      children: [
                        SizedBox(width: spaceMD),
                        Text(
                          sprintf(context.t.additions, [insertions]),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.colours.tertiaryPositive, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: spaceMD, height: spaceXXS),
                        Text(
                          sprintf(context.t.deletions, [deletions]),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.colours.tertiaryNegative, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: spaceSM),
                      ],
                    ),
                ],
              ),
            ),
          ),
          SizedBox(width: MediaQuery.sizeOf(context).width, height: expanded ? spaceXXS : 0),
          if (expanded) ...[
            SizedBox(height: spaceXXXS),
            Row(
              children: [
                SizedBox(width: spaceSM),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () async {
                      print(widget.entry.key);
                      print(widget.openedFromFile);
                      if (widget.entry.key.contains(conflictSeparator)) {
                        if (widget.openedFromFile != null && widget.entry.key.split(conflictSeparator)[1].substring(0, 7) == widget.openedFromFile) {
                          await Navigator.of(context).canPop() ? Navigator.pop(context) : null;
                        } else {
                          final reference = widget.entry.key.split(conflictSeparator)[1];
                          print(reference);
                          final commitIndex = widget.recentCommits.indexWhere((commit) => commit.reference == reference);
                          final commit = widget.recentCommits[commitIndex];
                          final prevCommit = commitIndex + 1 >= widget.recentCommits.length ? null : widget.recentCommits[commitIndex + 1];
                          print(widget.recentCommits);
                          print(commitIndex);

                          await DiffViewDialog.showDialog(
                            context,
                            widget.recentCommits,
                            (commit.reference, prevCommit?.reference),
                            commit.reference.substring(0, 7),
                            (commit, prevCommit),
                            openedFromFile: widget.filePath,
                          );
                        }
                      } else {
                        if (widget.openedFromFile != null && widget.entry.key == widget.openedFromFile) {
                          await Navigator.of(context).canPop() ? Navigator.pop(context) : null;
                        } else {
                          await DiffViewDialog.showDialog(
                            context,
                            widget.recentCommits,
                            (null, widget.entry.key),
                            widget.entry.key,
                            null,
                            openedFromFile: widget.filePath,
                          );
                        }
                      }
                    },

                    style: ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                      backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                      visualDensity: VisualDensity.compact,
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                    ),
                    icon: FaIcon(
                      widget.entry.key.contains(conflictSeparator) ? FontAwesomeIcons.codeCommit : FontAwesomeIcons.scroll,
                      color: context.colours.tertiaryInfo,
                      size: textXS,
                    ),
                    label: Text(
                      "${context.t.open} ${widget.entry.key.contains(conflictSeparator) ? context.t.commit : context.t.fileDiff}".toUpperCase(),
                      style: TextStyle(
                        color: context.colours.tertiaryInfo,
                        fontSize: textXS,
                        overflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: spaceSM),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () async {
                      await viewOrEditFile(
                        context,
                        "${ref.read(gitDirPathProvider).valueOrNull?.$2}/${widget.entry.key.contains(conflictSeparator) ? widget.filePath : widget.entry.key}",
                      );
                    },
                    style: ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                      backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                      visualDensity: VisualDensity.compact,
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                    ),
                    icon: FaIcon(FontAwesomeIcons.filePen, color: context.colours.tertiaryInfo, size: textXS),
                    label: Text(
                      context.t.openEditFile.toUpperCase(),
                      style: TextStyle(
                        color: context.colours.tertiaryInfo,
                        fontSize: textXS,
                        overflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: spaceSM),
              ],
            ),
            SizedBox(height: spaceXS),
          ],
          expanded && widget.entry.value.isNotEmpty
              ? AnimatedSize(
                  duration: animFast,
                  child: SizedBox(
                    height: _maxContentHeight,
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.only(left: spaceSM, bottom: spaceSM),
                      child: Editor(type: EditorType.DIFF, text: widget.entry.value, verticalScrollController: scrollController),
                    ),
                  ),
                )
              : SizedBox.shrink(),
        ],
      ),
    );
  }
}
