import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:markdown/markdown.dart' as m;
import 'package:markdown_widget/markdown_widget.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'html_markdown.dart';

class _H1 extends H1Config {
  const _H1({required TextStyle style}) : super(style: style);
  @override
  HeadingDivider? get divider => null;
}

class _H2 extends H2Config {
  const _H2({required TextStyle style}) : super(style: style);
  @override
  HeadingDivider? get divider => null;
}

class _H3 extends H3Config {
  const _H3({required TextStyle style}) : super(style: style);
  @override
  HeadingDivider? get divider => null;
}

MarkdownConfig buildMarkdownConfig(BuildContext context) => MarkdownConfig(
  configs: [
    PConfig(
      textStyle: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
    ),
    _H1(
      style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
    ),
    _H2(
      style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold),
    ),
    _H3(
      style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
    ),
    H4Config(
      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
    ),
    H5Config(
      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
    ),
    H6Config(
      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
    ),
    CodeConfig(
      style: TextStyle(
        color: context.colours.tertiaryInfo,
        fontSize: textXS,
        fontFamily: 'RobotoMono',
        backgroundColor: context.colours.tertiaryDark,
      ),
    ),
    PreConfig(
      textStyle: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontFamily: 'RobotoMono'),
      styleNotMatched: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontFamily: 'RobotoMono'),
      decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusXS)),
      padding: EdgeInsets.all(spaceXS),
      theme: {},
    ),
    LinkConfig(
      style: TextStyle(color: context.colours.tertiaryInfo, decoration: TextDecoration.underline),
    ),
    BlockquoteConfig(sideColor: context.colours.tertiaryInfo, sideWith: spaceXXXXS, textColor: context.colours.primaryLight),
    TableConfig(
      border: TableBorder.all(color: context.colours.tertiaryDark),
      headerStyle: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
      bodyStyle: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
    ),
    HrConfig(color: context.colours.tertiaryDark),
    ListConfig(
      marker: (isOrdered, depth, index) {
        return Text(
          isOrdered ? '${index + 1}.' : '•',
          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
        );
      },
    ),
    CheckBoxConfig(builder: (checked) => _checkBoxBuilder(context, checked)),
  ],
);

Widget _checkBoxBuilder(BuildContext context, bool checked) => Padding(
  padding: EdgeInsets.only(top: spaceXXXXS, right: spaceXXXS),
  child: FaIcon(
    checked ? FontAwesomeIcons.solidSquareCheck : FontAwesomeIcons.squareCheck,
    color: checked ? context.colours.primaryPositive : context.colours.tertiaryLight,
    size: textSM,
  ),
);

MarkdownConfig buildFooterMarkdownConfig(BuildContext context) => MarkdownConfig(
  configs: [
    PConfig(
      textStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS),
    ),
    LinkConfig(
      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, decoration: TextDecoration.underline),
      onTap: (_) {},
    ),
    CheckBoxConfig(builder: (checked) => _checkBoxBuilder(context, checked)),
  ],
);

SpanNode? _htmlTextGenerator(m.Node node, MarkdownConfig config, WidgetVisitor visitor) {
  if (node is m.Text) {
    final text = node.textContent.replaceAll(visitor.splitRegExp ?? WidgetVisitor.defaultSplitRegExp, '');
    if (!text.contains(htmlRep)) return null;
    final nodes = parseHtml(node, visitor: visitor, parentStyle: config.p.textStyle);
    if (nodes.length == 1) return nodes.first;
    if (nodes.isNotEmpty) {
      final parent = ConcreteElementNode(style: config.p.textStyle);
      for (final n in nodes) {
        parent.accept(n);
      }
      return parent;
    }
  }
  return null;
}

class _ScaledListBlockNode extends UlOrOLNode {
  _ScaledListBlockNode(super.tag, super.attribute, super.config, super.visitor);

  @override
  InlineSpan build() {
    final span = super.build() as WidgetSpan;
    return WidgetSpan(
      alignment: span.alignment,
      baseline: span.baseline,
      style: TextStyle(fontSize: textSM),
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: span.child,
        ),
      ),
    );
  }
}

MarkdownGenerator buildMarkdownGenerator() => MarkdownGenerator(
  textGenerator: _htmlTextGenerator,
  blockSyntaxList: [DetailsBlockSyntax()],
  generators: [
    SpanNodeGeneratorWithTag(tag: 'details', generator: (e, config, visitor) => DetailsNode(e, config)),
    SpanNodeGeneratorWithTag(
      tag: 'ul',
      generator: (e, config, visitor) => _ScaledListBlockNode(e.tag, e.attributes, config.li, visitor),
    ),
    SpanNodeGeneratorWithTag(
      tag: 'ol',
      generator: (e, config, visitor) => _ScaledListBlockNode(e.tag, e.attributes, config.li, visitor),
    ),
  ],
);
