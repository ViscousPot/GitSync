import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';

class OAuthSearchQualifier {
  const OAuthSearchQualifier({required this.key, required this.description, this.values});

  final String key;
  final String description;
  final List<String> Function()? values;
}

bool oauthSearchIncomplete(String text) {
  final tokens = text.trim().split(RegExp(r'\s+'));
  return tokens.isNotEmpty && tokens.last.endsWith(':');
}

List<OAuthSearchQualifier> oauthPullRequestSearchQualifiers(
  BuildContext context, {
  required List<String> Function() authors,
  required List<String> Function() labels,
}) => [
  OAuthSearchQualifier(key: 'author', description: context.t.searchFilterAuthor, values: authors),
  OAuthSearchQualifier(key: 'assignee', description: context.t.searchFilterAssignee, values: authors),
  OAuthSearchQualifier(key: 'label', description: context.t.searchFilterLabel, values: labels),
  OAuthSearchQualifier(key: 'is', description: context.t.searchFilterState, values: () => const ['open', 'closed', 'merged', 'draft']),
  OAuthSearchQualifier(key: 'review', description: context.t.searchFilterReview, values: () => const ['approved', 'changes_requested', 'required', 'none']),
  OAuthSearchQualifier(key: 'review-requested', description: context.t.searchFilterReviewRequested, values: authors),
  OAuthSearchQualifier(key: 'milestone', description: context.t.searchFilterMilestone),
];

List<OAuthSearchQualifier> oauthIssueSearchQualifiers(
  BuildContext context, {
  required List<String> Function() authors,
  required List<String> Function() labels,
}) => [
  OAuthSearchQualifier(key: 'author', description: context.t.searchFilterAuthor, values: authors),
  OAuthSearchQualifier(key: 'assignee', description: context.t.searchFilterAssignee, values: authors),
  OAuthSearchQualifier(key: 'label', description: context.t.searchFilterLabel, values: labels),
  OAuthSearchQualifier(key: 'is', description: context.t.searchFilterState, values: () => const ['open', 'closed']),
  OAuthSearchQualifier(key: 'no', description: context.t.searchFilterWithout, values: () => const ['assignee', 'label', 'milestone']),
  OAuthSearchQualifier(key: 'milestone', description: context.t.searchFilterMilestone),
];

class _OAuthSearchSuggestion {
  const _OAuthSearchSuggestion({required this.label, required this.resultText, required this.isQualifier, this.description});

  final String label;
  final String resultText;
  final String? description;
  final bool isQualifier;
}

class OAuthSearchBar extends StatefulWidget {
  const OAuthSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.qualifiers = const [],
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final List<OAuthSearchQualifier> qualifiers;

  @override
  State<OAuthSearchBar> createState() => _OAuthSearchBarState();
}

class _OAuthSearchBarState extends State<OAuthSearchBar> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Iterable<_OAuthSearchSuggestion> _options(TextEditingValue value) {
    if (widget.qualifiers.isEmpty) return const [];
    final text = value.text;
    final cursor = value.selection.isValid ? value.selection.extentOffset.clamp(0, text.length) : text.length;
    final before = text.substring(0, cursor);
    final start = before.lastIndexOf(RegExp(r'\s')) + 1;
    final token = before.substring(start);
    final suffix = text.substring(cursor);
    if (token.isEmpty) return const [];
    final prefix = text.substring(0, start);
    final colon = token.indexOf(':');
    if (colon < 0) {
      final query = token.toLowerCase();
      final matches = widget.qualifiers
          .where((q) => q.key.startsWith(query) || q.description.toLowerCase().contains(query))
          .take(8)
          .map(
            (q) => _OAuthSearchSuggestion(
              label: '${q.key}:',
              resultText: '$prefix${q.key}:$suffix',
              description: q.description,
              isQualifier: true,
            ),
          );
      return matches;
    }
    final key = token.substring(0, colon);
    final valueQuery = token.substring(colon + 1).toLowerCase();
    final qualifier = widget.qualifiers.where((q) => q.key.toLowerCase() == key.toLowerCase()).firstOrNull;
    if (qualifier == null) return const [];
    final allValues = <String>{...?qualifier.values?.call()};
    final values = allValues.where((value) => value.isNotEmpty).toList();
    final starts = values.where((value) => value.toLowerCase().startsWith(valueQuery)).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final contains = values
        .where((value) => !value.toLowerCase().startsWith(valueQuery) && value.toLowerCase().contains(valueQuery))
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [...starts, ...contains].take(8).map((value) {
      final formatted = RegExp(r'\s').hasMatch(value) ? '"$value"' : value;
      return _OAuthSearchSuggestion(
        label: '${qualifier.key}:$formatted',
        resultText: '$prefix${qualifier.key}:$formatted $suffix',
        description: qualifier.description,
        isQualifier: false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<_OAuthSearchSuggestion>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (option) => option.resultText,
      optionsBuilder: _options,
      onSelected: (option) {
        widget.onChanged(widget.controller.text);
        _focusNode.unfocus();
      },
      fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
        return Container(
          height: 44,
          padding: EdgeInsets.symmetric(horizontal: spaceSM),
          decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
          child: Row(
            children: [
              FaIcon(FontAwesomeIcons.magnifyingGlass, size: textSM, color: context.colours.tertiaryLight),
              SizedBox(width: spaceXS),
              Expanded(
                child: TextField(
                  contextMenuBuilder: globalContextMenuBuilder,
                  controller: textEditingController,
                  focusNode: focusNode,
                  maxLines: 1,
                  textAlignVertical: TextAlignVertical.center,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: widget.hintText,
                    hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: widget.onChanged,
                  onSubmitted: (_) => onFieldSubmitted(),
                  onTapOutside: (_) => focusNode.unfocus(),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: textEditingController,
                builder: (context, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: EdgeInsets.only(left: spaceXXXS),
                        child: InkWell(
                          onTap: () {
                            textEditingController.clear();
                            widget.onChanged('');
                            focusNode.requestFocus();
                          },
                          child: Padding(
                            padding: EdgeInsets.all(spaceXXXS),
                            child: FaIcon(FontAwesomeIcons.xmark, size: textSM, color: context.colours.tertiaryLight),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final list = options.toList();
        final highlighted = AutocompleteHighlightedOption.of(context);
        return Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: EdgeInsets.only(top: spaceXXS),
            child: Material(
              color: context.colours.secondaryDark,
              elevation: 8,
              borderRadius: BorderRadius.all(cornerRadiusMD),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.symmetric(vertical: spaceXXS),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: context.colours.tertiaryDark),
                  itemBuilder: (context, index) {
                    final option = list[index];
                    final selected = highlighted == index;
                    return InkWell(
                      onTap: () {
                        if (option.isQualifier) {
                          widget.controller.value = TextEditingValue(
                            text: option.resultText,
                            selection: TextSelection.collapsed(offset: option.resultText.length),
                          );
                          widget.onChanged(widget.controller.text);
                          return;
                        }
                        onSelected(option);
                      },
                      child: Container(
                        color: selected ? context.colours.tertiaryDark : Colors.transparent,
                        padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
                        child: Row(
                          children: [
                            FaIcon(
                              option.isQualifier ? FontAwesomeIcons.filter : FontAwesomeIcons.magnifyingGlass,
                              size: textSM,
                              color: selected ? context.colours.tertiaryInfo : context.colours.secondaryLight,
                            ),
                            SizedBox(width: spaceXS),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                  ),
                                  if (option.description != null)
                                    Text(
                                      option.description!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS),
                                    ),
                                ],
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
          ),
        );
      },
    );
  }
}
