import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/issue.dart';
import 'package:GitSync/type/pull_request.dart';
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:GitSync/ui/component/markdown_config.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:timeago/timeago.dart' as timeago;

String prRelativeTime(DateTime dateTime) =>
    timeago.format(dateTime, locale: 'en').replaceFirstMapped(RegExp(r'^[A-Z]'), (match) => match.group(0)!.toLowerCase());

Color prStateColour(BuildContext context, PrState state, {bool draft = false}) => draft
    ? context.colours.secondaryLight
    : switch (state) {
        PrState.open => context.colours.tertiaryPositive,
        PrState.merged => context.colours.tertiaryInfo,
        PrState.closed => context.colours.tertiaryNegative,
      };

FaIconData prStateIcon(PrState state, {bool draft = false}) =>
    !draft && state == PrState.merged ? FontAwesomeIcons.codeMerge : FontAwesomeIcons.codePullRequest;

String prStateLabel(BuildContext context, PrState state, {bool draft = false}) => draft
    ? context.t.draft
    : switch (state) {
        PrState.open => context.t.issueFilterOpen,
        PrState.merged => context.t.prMerged,
        PrState.closed => context.t.issueFilterClosed,
      };

Widget prMarkdown(BuildContext context, String data) =>
    MarkdownBlock(data: data, config: buildMarkdownConfig(context), generator: buildMarkdownGenerator());

Color prLabelColour(BuildContext context, IssueLabel label) {
  final cleaned = label.color?.replaceAll('#', '');
  if (cleaned != null && cleaned.length == 6) {
    return Color(int.parse('FF$cleaned', radix: 16));
  }
  return context.colours.tertiaryDark;
}

class PrStatePill extends StatelessWidget {
  const PrStatePill({super.key, required this.state, this.draft = false});

  final PrState state;
  final bool draft;

  @override
  Widget build(BuildContext context) {
    final colour = prStateColour(context, state, draft: draft);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXXXS),
      decoration: BoxDecoration(color: colour.withAlpha(45), borderRadius: BorderRadius.all(cornerRadiusMax)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(prStateIcon(state, draft: draft), size: textSM, color: colour),
          SizedBox(width: spaceXXS),
          Text(
            prStateLabel(context, state, draft: draft).toUpperCase(),
            style: TextStyle(color: colour, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class IssueLabelPill extends StatelessWidget {
  const IssueLabelPill({super.key, required this.label});

  final IssueLabel label;

  @override
  Widget build(BuildContext context) {
    final bg = prLabelColour(context, label);
    final fg = bg.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.all(cornerRadiusMax)),
      child: Text(
        label.name,
        style: TextStyle(color: fg, fontSize: textXXS, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class PrMarkdownEditor extends StatefulWidget {
  const PrMarkdownEditor({
    super.key,
    required this.controller,
    required this.hint,
    this.minLines = 5,
    this.maxLines = 10,
    this.onAiDraft,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final int minLines;
  final int maxLines;
  final Future<String?> Function()? onAiDraft;
  final ValueChanged<String>? onChanged;

  @override
  State<PrMarkdownEditor> createState() => _PrMarkdownEditorState();
}

class _PrMarkdownEditorState extends State<PrMarkdownEditor> {
  bool _preview = false;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      contextMenuBuilder: globalContextMenuBuilder,
      controller: widget.controller,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, decoration: TextDecoration.none, decorationThickness: 0),
      decoration: InputDecoration(
        fillColor: context.colours.tertiaryDark,
        filled: true,
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
        isCollapsed: true,
        hintText: widget.hint,
        hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
        contentPadding: EdgeInsets.all(spaceSM),
      ),
      onChanged: widget.onChanged,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _ModeTab(label: context.t.issueWrite, selected: !_preview, onTap: () => setState(() => _preview = false)),
            SizedBox(width: spaceXXS),
            _ModeTab(label: context.t.issuePreview, selected: _preview, onTap: () => setState(() => _preview = true)),
          ],
        ),
        SizedBox(height: spaceXXS),
        if (!_preview)
          widget.onAiDraft == null
              ? field
              : AiWandField(
                  multiline: true,
                  onPressed: () async {
                    final result = await widget.onAiDraft!();
                    if (result == null) return;
                    widget.controller.text = result;
                    widget.onChanged?.call(result);
                    if (mounted) setState(() {});
                  },
                  child: field,
                )
        else
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, _) => Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: spaceLG * 2),
              padding: EdgeInsets.all(spaceSM),
              decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
              child: value.text.trim().isEmpty
                  ? Text(
                      widget.hint,
                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontStyle: FontStyle.italic),
                    )
                  : prMarkdown(context, value.text),
            ),
          ),
      ],
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXXS),
      decoration: BoxDecoration(
        color: selected ? context.colours.tertiaryDark : Colors.transparent,
        borderRadius: BorderRadius.all(cornerRadiusXS),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: selected ? context.colours.primaryLight : context.colours.tertiaryLight,
          fontSize: textXS,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}
