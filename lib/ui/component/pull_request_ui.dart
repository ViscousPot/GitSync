import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/constant/reactions.dart';
import 'package:GitSync/type/issue.dart';
import 'package:GitSync/type/issue_detail.dart';
import 'package:GitSync/type/pull_request.dart';
import 'package:GitSync/ui/component/ai_wand_field.dart';
import 'package:GitSync/ui/component/markdown_config.dart';
import 'package:GitSync/ui/component/post_footer_indicator.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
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

class OAuthStatusPill extends StatelessWidget {
  const OAuthStatusPill({super.key, required this.label, required this.icon, required this.colour});

  final String label;
  final FaIconData icon;
  final Color colour;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXXXS),
    decoration: BoxDecoration(color: colour.withAlpha(45), borderRadius: BorderRadius.all(cornerRadiusMax)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FaIcon(icon, size: textSM, color: colour),
        SizedBox(width: spaceXXS),
        Text(label.toUpperCase(), style: TextStyle(color: colour, fontSize: textXS, fontWeight: FontWeight.w900)),
      ],
    ),
  );
}

class OAuthAvatar extends StatelessWidget {
  const OAuthAvatar(this.name, {super.key, this.size = 24});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: context.colours.tertiaryDark, shape: BoxShape.circle),
    child: Text(
      name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
      style: TextStyle(color: context.colours.primaryLight, fontSize: size * 0.45, fontWeight: FontWeight.w900),
    ),
  );
}

class OAuthEventTile extends StatelessWidget {
  const OAuthEventTile({
    super.key,
    required this.icon,
    required this.colour,
    required this.actor,
    required this.text,
    this.sha,
    this.age,
    this.onTap,
  });

  final FaIconData icon;
  final Color colour;
  final String actor;
  final String text;
  final String? sha;
  final DateTime? age;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(top: 0, bottom: 0, child: Container(width: 2, color: context.colours.tertiaryDark)),
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: context.colours.primaryDark, shape: BoxShape.circle),
                  child: FaIcon(icon, size: textSM, color: colour),
                ),
              ],
            ),
          ),
          SizedBox(width: spaceXS),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: spaceXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '$actor ', style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold)),
                          TextSpan(text: text),
                        ],
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                    ),
                  ),
                  if (sha != null) ...[SizedBox(width: spaceXS), UiPill(sha!.toUpperCase())],
                  if (age != null) ...[
                    SizedBox(width: spaceXS),
                    Text(prRelativeTime(age!), style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: content);
  }
}

class OAuthCommentCard extends StatelessWidget {
  const OAuthCommentCard({
    super.key,
    required this.author,
    required this.age,
    required this.body,
    this.emptyText,
    this.reactions = const [],
    this.canReact = false,
    this.onToggleReaction,
    this.onAddReaction,
    this.isDescription = false,
  });

  final String author;
  final DateTime age;
  final String body;
  final String? emptyText;
  final List<IssueReaction> reactions;
  final bool canReact;
  final ValueChanged<IssueReaction>? onToggleReaction;
  final VoidCallback? onAddReaction;
  final bool isDescription;

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(bottom: spaceXS),
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            OAuthAvatar(author),
            SizedBox(width: spaceXS),
            Flexible(
              child: Text(
                author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(width: spaceXXS),
            Text(', ${prRelativeTime(age)}', style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS)),
          ],
        ),
        SizedBox(height: spaceXS),
        if (body.trim().isEmpty)
          Text(
            emptyText ?? '',
            style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontStyle: FontStyle.italic),
          )
        else
          prMarkdown(context, body),
        SizedBox(height: spaceXS),
        Wrap(
          spacing: spaceXXXS,
          runSpacing: spaceXXXS,
          children: [
            for (final reaction in reactions)
              GestureDetector(
                onTap: canReact && onToggleReaction != null ? () => onToggleReaction!(reaction) : null,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS),
                  decoration: BoxDecoration(
                    color: reaction.viewerHasReacted ? context.colours.secondaryInfo.withAlpha(60) : context.colours.tertiaryDark,
                    borderRadius: BorderRadius.all(cornerRadiusMax),
                    border: Border.all(color: reaction.viewerHasReacted ? context.colours.tertiaryInfo : Colors.transparent, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(standardReactions[reaction.content] ?? reaction.content, style: TextStyle(fontSize: textXS)),
                      SizedBox(width: spaceXXXS),
                      Text('${reaction.count}', style: TextStyle(color: context.colours.primaryLight, fontSize: textXXS, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
            if (canReact && onAddReaction != null)
              GestureDetector(
                onTap: onAddReaction,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS),
                  decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
                  child: FaIcon(FontAwesomeIcons.faceSmile, size: textSM, color: context.colours.secondaryLight),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class OAuthCommentComposerSheet extends StatefulWidget {
  const OAuthCommentComposerSheet({super.key, required this.onSubmit, this.onAiDraft, this.hint});

  final Future<bool> Function(String) onSubmit;
  final Future<String?> Function()? onAiDraft;
  final String? hint;

  @override
  State<OAuthCommentComposerSheet> createState() => _OAuthCommentComposerSheetState();
}

class _OAuthCommentComposerSheetState extends State<OAuthCommentComposerSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _controller.text.trim().isEmpty) return;
    setState(() => _submitting = true);
    final ok = await widget.onSubmit(_controller.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UiSheetFrame(
      title: context.t.comment,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostFooterIndicator(),
          SizedBox(height: spaceXS),
          TextButton(
            onPressed: _submitting || _controller.text.trim().isEmpty ? null : _submit,
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(_submitting || _controller.text.trim().isEmpty ? context.colours.tertiaryDark : context.colours.primaryPositive),
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
              shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
            ),
            child: _submitting
                ? Center(
                    child: SizedBox(
                      width: textMD,
                      height: textMD,
                      child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
                    ),
                  )
                : Text(
                    context.t.comment.toUpperCase(),
                    style: TextStyle(
                      color: _controller.text.trim().isEmpty ? context.colours.tertiaryLight : context.colours.tertiaryDark,
                      fontSize: textSM,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      child: PrMarkdownEditor(
        controller: _controller,
        hint: widget.hint ?? context.t.prCommentHint,
        minLines: 5,
        maxLines: 10,
        onAiDraft: widget.onAiDraft,
        onChanged: (_) {
          if (mounted) setState(() {});
        },
      ),
    );
  }
}
