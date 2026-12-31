import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/values.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/button_setting.dart';
import 'package:GitSync/ui/component/code_line_number_render_object.dart';
import 'package:GitSync/ui/dialog/info_dialog.dart' as InfoDialog;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mmap2/mmap2.dart';
import 'package:mmap2_flutter/mmap2_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../constant/strings.dart';
import 'package:path/path.dart' as p;
import 'package:GitSync/constant/langDiff.dart';
import 'package:re_editor/re_editor.dart' as ReEditor;

class LogsChunkAnalyzer implements ReEditor.CodeChunkAnalyzer {
  static const List<String> matchSubstrings = ["RecentCommits:", "GitStatus:", "Getting local directory", ".git folder found"];

  const LogsChunkAnalyzer();

  @override
  List<ReEditor.CodeChunk> run(ReEditor.CodeLines codeLines) {
    final List<ReEditor.CodeChunk> chunks = [];
    int? runStart;

    for (int i = 0; i < codeLines.length; i++) {
      final String line = codeLines[i].text;
      final bool matches = _lineMatches(line);

      if (matches) {
        runStart ??= i;
      } else {
        if (runStart != null) {
          chunks.add(ReEditor.CodeChunk(runStart, i - 1));
          runStart = null;
        }
      }
    }

    if (runStart != null) {
      chunks.add(ReEditor.CodeChunk(runStart, codeLines.length - 1));
    }

    return chunks;
  }

  bool _lineMatches(String line) {
    final String trimmed = line;
    if (RegExp(r'^.*\s\[E\]\s.*$').hasMatch(line)) return true;
    if (RegExp(r'^(?!.*\s\[(I|W|E|D|V|T)\]\s).*$').hasMatch(line)) return true;
    for (final String sub in matchSubstrings) {
      if (trimmed.contains(sub)) {
        return true;
      }
    }
    return false;
  }
}

class CodeLineNumber extends LeafRenderObjectWidget {
  final ReEditor.CodeLineEditingController controller;
  final ReEditor.CodeIndicatorValueNotifier notifier;
  final TextStyle focusedTextStyle;
  final int? minNumberCount;
  final String Function(int lineIndex)? customLineIndex2Text;
  final TextStyle Function(int lineIndex) customLineIndex2TextStyle;

  const CodeLineNumber({
    super.key,
    required this.notifier,
    required this.controller,
    required this.focusedTextStyle,
    this.minNumberCount,
    this.customLineIndex2Text,
    required this.customLineIndex2TextStyle,
  });

  @override
  RenderObject createRenderObject(BuildContext context) => CodeLineNumberRenderObject(
    controller: controller,
    notifier: notifier,
    focusedTextStyle: focusedTextStyle,
    minNumberCount: minNumberCount ?? 3,
    customLineIndex2Text: customLineIndex2Text,
    customLineIndex2TextStyle: customLineIndex2TextStyle,
  );

  @override
  void updateRenderObject(BuildContext context, covariant CodeLineNumberRenderObject renderObject) {
    renderObject
      ..controller = controller
      ..notifier = notifier
      ..focusedTextStyle = focusedTextStyle
      ..minNumberCount = minNumberCount ?? 3;
    super.updateRenderObject(context, renderObject);
  }
}

enum PopupMenuItemType { primary, danger }

class PopupMenuItemData {
  const PopupMenuItemData({this.icon, required this.label, required this.onPressed, this.danger = false});

  final String label;
  final VoidCallback? onPressed;
  final FaIconData? icon;
  final bool danger;
}

class ContextMenuControllerImpl implements ReEditor.SelectionToolbarController {
  OverlayEntry? _overlayEntry;
  bool _isFirstRender = true;
  bool readonly;

  ContextMenuControllerImpl(this.readonly);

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
            List<PopupMenuItemData> menus = [
              if (isNotEmpty) PopupMenuItemData(label: context.t.copy, onPressed: controller.copy),
              if (!readonly) PopupMenuItemData(label: context.t.paste, onPressed: controller.paste),
              if (isNotEmpty && !readonly) PopupMenuItemData(label: context.t.cut, onPressed: controller.cut),
              if (hasSelected && !isAllSelected) PopupMenuItemData(label: context.t.selectAll, onPressed: controller.selectAll),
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
              children: menus.asMap().entries.map((MapEntry<int, PopupMenuItemData> entry) {
                return TextSelectionToolbarTextButton(
                  padding: TextSelectionToolbarTextButton.getPadding(entry.key, menus.length),
                  alignment: AlignmentDirectional.centerStart,
                  onPressed: () {
                    if (entry.value.onPressed == null) {
                      return;
                    }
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

enum EditorType { DEFAULT, LOGS, DIFF }

class CodeEditor extends StatefulWidget {
  const CodeEditor({super.key, required this.paths, this.type = EditorType.DEFAULT, this.deviceInfoEntries});

  final List<String> paths;
  final EditorType type;
  final List<(String, String)>? deviceInfoEntries;

  @override
  State<CodeEditor> createState() => _CodeEditor();
}

class _CodeEditor extends State<CodeEditor> {
  int index = 0;
  bool prevEnabled = false;
  bool nextEnabled = true;
  late GlobalKey key = GlobalKey();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
        leading: getBackButton(context, () => (Navigator.of(context).canPop() ? Navigator.pop(context) : null)),
        title: SizedBox(
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  p.basename(widget.paths[index]),
                  style: TextStyle(fontSize: textLG, color: context.colours.primaryLight, fontWeight: FontWeight.bold),
                ),
              ),
              if (widget.paths.length > 1)
                Row(
                  children: [
                    SizedBox(width: spaceXS),
                    IconButton(
                      onPressed: prevEnabled
                          ? () async {
                              if (widget.paths.isEmpty) return;

                              index = (index - 1).clamp(0, widget.paths.length - 1);
                              prevEnabled = index > 0;
                              nextEnabled = index < widget.paths.length - 1;
                              key = GlobalKey();
                              if (mounted) setState(() {});
                            }
                          : null,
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
                      onPressed: nextEnabled
                          ? () async {
                              if (widget.paths.isEmpty) return;

                              index = (index + 1).clamp(0, widget.paths.length - 1);
                              prevEnabled = index > 0;
                              nextEnabled = index < widget.paths.length - 1;
                              key = GlobalKey();
                              if (mounted) setState(() {});
                            }
                          : null,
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
          ),
        ),
      ),
      body: Column(
        children: [
          if (widget.deviceInfoEntries != null)
            Container(
              margin: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
              padding: EdgeInsets.all(spaceSM),
              decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...widget.deviceInfoEntries!
                      .map(
                        (entry) => Padding(
                          padding: EdgeInsets.symmetric(vertical: spaceXXXXS),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${entry.$1}: ',
                                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                ),
                                TextSpan(
                                  text: entry.$2,
                                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  SizedBox(width: double.infinity),
                ],
              ),
            ),
          Expanded(
            child: Editor(key: key, path: widget.paths[index], type: widget.type),
          ),
        ],
      ),
    );
  }
}

class Editor extends ConsumerStatefulWidget {
  const Editor({
    super.key,
    this.verticalScrollController,
    this.text,
    this.path,
    this.type = EditorType.DEFAULT,
    this.readOnly = false,
    this.margin,
  });

  final String? text;
  final String? path;
  final EditorType type;
  final bool readOnly;
  final EdgeInsets? margin;
  final ScrollController? verticalScrollController;

  @override
  ConsumerState<Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<Editor> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final fileSaving = ValueNotifier(false);
  late final AnimationController thumbAnimationController;
  final ReEditor.CodeLineEditingController controller = ReEditor.CodeLineEditingController();
  final ScrollController horizontalController = ScrollController();
  ScrollController verticalController = ScrollController();
  Mmap? writeMmap;
  Map<String, ReEditor.CodeHighlightThemeMode> languages = {};
  bool logsCollapsed = false;
  List<String> deletionDiffLineNumbers = [];
  List<String> insertionDiffLineNumbers = [];
  bool editorLineWrap = false;

  @override
  void initState() {
    super.initState();
    thumbAnimationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    MmapFlutter.initialize();

    initAsync(() async {
      editorLineWrap = await repoManager.getBool(StorageKey.repoman_editorLineWrap);
      if (mounted) setState(() {});
    });

    if (widget.type == EditorType.DIFF) {
      initAsync(() async {
        deletionDiffLineNumbers.clear();
        insertionDiffLineNumbers.clear();
        int deletionStartLineNumber = 0;
        int insertionStartLineNumber = 0;
        int hunkStartIndex = 0;
        final indexedLines = (widget.text ?? "").split("\n").indexed;
        final diffLineNumbers = indexedLines.map((indexedLine) {
          final hunkHeader = RegExp(
            "(?:^@@ +-(\\d+),(\\d+) +\\+(\\d+),(\\d+) +@@|^\\*\\*\\* +\\d+,\\d+ +\\*\\*\\*\\*\$|^--- +\\d+,\\d+ +----\$).*\$",
          ).firstMatch(indexedLine.$2);
          if (hunkHeader != null) {
            deletionStartLineNumber = int.tryParse(hunkHeader.group(1) ?? "") ?? 0;
            insertionStartLineNumber = int.tryParse(hunkHeader.group(3) ?? "") ?? 0;
            hunkStartIndex = indexedLine.$1;
            return ("", "");
          }

          if (RegExp(r"(?<=-{5}deletion-{5}).*$").firstMatch(indexedLine.$2) != null &&
              RegExp(r"(?<=\+{5}insertion\+{5}).*$").firstMatch(indexedLine.$2) != null) {
            return (
              "-$conflictSeparator${deletionStartLineNumber - 1 + (indexedLine.$1 - hunkStartIndex)}",
              "+$conflictSeparator${insertionStartLineNumber - 1 + (indexedLine.$1 - hunkStartIndex)}",
            );
          }
          if (RegExp(r"(?<=-{5}deletion-{5}).*$").firstMatch(indexedLine.$2) != null) {
            return ("-$conflictSeparator${deletionStartLineNumber - 1 + (indexedLine.$1 - hunkStartIndex)}", "");
          }
          if (RegExp(r"(?<=\+{5}insertion\+{5}).*$").firstMatch(indexedLine.$2) != null) {
            return ("", "+$conflictSeparator${insertionStartLineNumber - 1 + (indexedLine.$1 - hunkStartIndex)}");
          }
          if (indexedLine.$1 == indexedLines.length - 1 && indexedLine.$2.isEmpty) {
            return ("", "");
          }
          return (
            "${deletionStartLineNumber - 1 + (indexedLine.$1 - hunkStartIndex)}",
            "${insertionStartLineNumber - 1 + (indexedLine.$1 - hunkStartIndex)}",
          );
        });
        deletionDiffLineNumbers.addAll(diffLineNumbers.map((item) => item.$1));
        insertionDiffLineNumbers.addAll(diffLineNumbers.map((item) => item.$2));
        if (mounted) setState(() {});
      });
    }

    if (widget.verticalScrollController != null) verticalController = widget.verticalScrollController!;

    try {
      _mapFile();
      controller.text = writeMmap == null ? widget.text ?? "" : utf8.decode(writeMmap!.writableData, allowMalformed: true);
      if (widget.type == EditorType.LOGS) controller.text = controller.text.split("\n").reversed.join("\n");

      controller.addListener(_onTextChanged);
    } catch (e) {
      print(e);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      initAsync(() async {
        if (widget.type != EditorType.LOGS || controller.text.isEmpty) return;

        final chunkController = ReEditor.CodeChunkController(controller, LogsChunkAnalyzer());
        try {
          while (chunkController.value.isEmpty) {
            await Future.delayed(Duration(milliseconds: 100));
          }
          int offset = 0;

          for (final chunk in chunkController.value) {
            chunkController.collapse(chunk.index - offset);
            offset += max(0, chunk.end - chunk.index - 1);
          }
          logsCollapsed = true;
          if (mounted) setState(() {});
        } catch (e) {
          if (e.toString().contains("A _CodeLineEditingControllerImpl was used after being disposed.")) {
            return;
          }
          throw e;
        }
      });
    });

    languages = {
      ...(widget.path != null && (extensionToLanguageMap.keys.contains(p.extension(widget.path!).replaceFirst('.', '')))
          ? extensionToLanguageMap[p.extension(widget.path!).replaceFirst('.', '')]!
          : extensionToLanguageMap["txt"]!),
      if (widget.type == EditorType.DIFF) "diff": langDiff,
    }.map((key, value) => MapEntry(key, ReEditor.CodeHighlightThemeMode(mode: value)));
  }

  void _mapFile() {
    writeMmap?.close();
    writeMmap = null;
    if (widget.path == null) return;
    try {
      writeMmap = Mmap.fromFile(widget.path!, mode: AccessMode.write);
    } catch (_) {}
  }

  void _onTextChanged() async {
    if (widget.path != null) {
      fileSaving.value = true;

      await Future.delayed(Duration(seconds: 1));

      final newBytes = Uint8List.fromList(controller.text.codeUnits);

      if (writeMmap == null || !writeMmap!.isOpen) {
        File(widget.path!).writeAsStringSync(controller.text);
        _mapFile();
      } else if (newBytes.length != writeMmap!.writableData.length) {
        File(widget.path!).writeAsStringSync(controller.text);
        _mapFile();
      } else {
        writeMmap!.writableData.setAll(0, newBytes);
        writeMmap!.sync();
      }

      fileSaving.value = false;
    }
  }

  @override
  void dispose() {
    thumbAnimationController.dispose();
    controller.removeListener(_onTextChanged);
    writeMmap?.sync();
    writeMmap?.close();
    writeMmap = null;
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      if (mounted) setState(() {});
    }
  }

  Future<void> _showExperimentalInfoDialog() async {
    await InfoDialog.showDialog(
      context,
      context.t.codeEditorLimits,
      context.t.codeEditorLimitsDescription,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: spaceMD),
          ButtonSetting(
            text: context.t.requestAFeature,
            icon: FontAwesomeIcons.solidHandPointUp,
            onPressed: () async {
              if (await canLaunchUrl(Uri.parse(githubFeatureTemplate))) {
                await launchUrl(Uri.parse(githubFeatureTemplate));
              }
            },
          ),
          SizedBox(height: spaceSM),
          ButtonSetting(
            text: context.t.reportABug,
            icon: FontAwesomeIcons.bug,
            textColor: context.colours.primaryDark,
            iconColor: context.colours.primaryDark,
            buttonColor: context.colours.tertiaryNegative,
            onPressed: () async {
              await Logger.reportIssue(context, From.CODE_EDITOR);
            },
          ),
          SizedBox(height: spaceSM),
          Builder(
            builder: (dialogContext) => ButtonSetting(
              text: context.t.dontShowAgain,
              icon: FontAwesomeIcons.eyeSlash,
              textColor: context.colours.secondaryLight,
              iconColor: context.colours.secondaryLight,
              onPressed: () async {
                ref.read(showEditorExperimentalNoticeProvider.notifier).set(false);
                Navigator.of(dialogContext).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showExperimentalNotice = ref.watch(showEditorExperimentalNoticeProvider).valueOrNull ?? true;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(cornerRadiusMD),
            color: widget.type == EditorType.DIFF ? Colors.transparent : context.colours.tertiaryDark,
          ),
          margin: widget.margin ?? (widget.type == EditorType.DIFF ? EdgeInsets.zero : EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceLG)),
          padding: widget.type == EditorType.DIFF ? EdgeInsets.zero : EdgeInsets.only(right: spaceXS, top: spaceXXXXS),
          clipBehavior: Clip.hardEdge,
          child: widget.type == EditorType.LOGS && !logsCollapsed
              ? Center(child: CircularProgressIndicator(color: context.colours.primaryLight))
              : ReEditor.CodeEditor(
                  controller: controller,
                  scrollController: ReEditor.CodeScrollController(verticalScroller: verticalController, horizontalScroller: horizontalController),
                  wordWrap: editorLineWrap,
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
                          radius: cornerRadiusXS,
                          minThumbLength: spaceLG,
                          thumbColor: Color.lerp(context.colours.secondaryLight, context.colours.primaryInfo, t),
                          child: child,
                        );
                      },
                      child: child,
                    );
                  },
                  chunkAnalyzer: widget.type == EditorType.LOGS ? LogsChunkAnalyzer() : ReEditor.DefaultCodeChunkAnalyzer(),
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
                  readOnly: widget.readOnly || widget.type == EditorType.LOGS || widget.type == EditorType.DIFF,
                  showCursorWhenReadOnly: true,
                  toolbarController: ContextMenuControllerImpl(widget.readOnly || widget.type == EditorType.LOGS || widget.type == EditorType.DIFF),
                  indicatorBuilder: (context, editingController, chunkController, notifier) {
                    return Row(
                      children: [
                        if (widget.type == EditorType.DEFAULT) ReEditor.DefaultCodeLineNumber(controller: editingController, notifier: notifier),
                        if (widget.type == EditorType.DIFF && deletionDiffLineNumbers.any((item) => item.isNotEmpty))
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: spaceXXXXS / 2),
                            child: CodeLineNumber(
                              controller: editingController,
                              notifier: notifier,
                              focusedTextStyle: TextStyle(color: context.colours.secondaryLight, fontSize: textMD),
                              customLineIndex2TextStyle: (lineIndex) {
                                return TextStyle(
                                  fontFamily: "RobotoMono",
                                  color: deletionDiffLineNumbers[lineIndex].split(conflictSeparator).first == "-"
                                      ? context.colours.tertiaryNegative
                                      : context.colours.tertiaryLight,
                                  fontSize: textMD,
                                );
                              },
                              customLineIndex2Text: (lineIndex) {
                                return "${deletionDiffLineNumbers.length > lineIndex ? deletionDiffLineNumbers[lineIndex].split(conflictSeparator).last : ""}";
                              },
                            ),
                          ),
                        if (widget.type == EditorType.DIFF &&
                            insertionDiffLineNumbers.any((item) => item.isNotEmpty) &&
                            deletionDiffLineNumbers.any((item) => item.isNotEmpty))
                          Container(width: spaceXXXS),
                        if (widget.type == EditorType.DIFF && insertionDiffLineNumbers.any((item) => item.isNotEmpty))
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: spaceXXXXS / 2),
                            child: CodeLineNumber(
                              controller: editingController,
                              notifier: notifier,
                              focusedTextStyle: TextStyle(color: context.colours.secondaryLight, fontSize: textMD),
                              customLineIndex2TextStyle: (lineIndex) {
                                return TextStyle(
                                  fontFamily: "RobotoMono",
                                  color: insertionDiffLineNumbers[lineIndex].split(conflictSeparator).first == "+"
                                      ? context.colours.tertiaryPositive
                                      : context.colours.tertiaryLight,
                                  fontSize: textMD,
                                );
                              },
                              customLineIndex2Text: (lineIndex) {
                                return "${insertionDiffLineNumbers.length > lineIndex ? insertionDiffLineNumbers[lineIndex].split(conflictSeparator).last : ""}";
                              },
                            ),
                          ),
                        if (widget.type == EditorType.DEFAULT || widget.type == EditorType.LOGS)
                          ReEditor.DefaultCodeChunkIndicator(width: 20, controller: chunkController, notifier: notifier),
                      ],
                    );
                  },
                ),
        ),
        if (widget.type == EditorType.DEFAULT && showExperimentalNotice)
          Positioned(
            bottom: spaceXXL,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showExperimentalInfoDialog,
              child: Container(
                decoration: BoxDecoration(color: context.colours.primaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                          constraints: BoxConstraints(),
                          onPressed: _showExperimentalInfoDialog,
                          visualDensity: VisualDensity.compact,
                          icon: FaIcon(FontAwesomeIcons.circleInfo, color: context.colours.secondaryLight, size: textMD),
                        ),
                        Text(
                          context.t.experimental.toUpperCase(),
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: spaceXS),
                      ],
                    ),
                    SizedBox(height: spaceXXXS),
                    Text(
                      context.t.experimentalMsg,
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                    ),
                  ],
                ),
              ),
            ),
          ),
        widget.type == EditorType.DEFAULT
            ? Positioned(
                top: spaceMD,
                right: spaceMD + spaceSM,
                child: ValueListenableBuilder(
                  valueListenable: fileSaving,
                  builder: (context, saving, _) => saving
                      ? Container(
                          height: spaceMD + spaceXXS,
                          width: spaceMD + spaceXXS,
                          child: CircularProgressIndicator(color: context.colours.primaryLight),
                        )
                      : SizedBox.shrink(),
                ),
              )
            : SizedBox.shrink(),
      ],
    );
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

Route createCodeEditorRoute(List<String> paths, {EditorType type = EditorType.DEFAULT, List<(String, String)>? deviceInfoEntries}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: code_editor),
    pageBuilder: (context, animation, secondaryAnimation) => CodeEditor(paths: paths, type: type, deviceInfoEntries: deviceInfoEntries),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
