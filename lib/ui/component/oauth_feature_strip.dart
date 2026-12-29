import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class OAuthFeatureChip extends StatelessWidget {
  const OAuthFeatureChip({super.key, required this.feature, this.count, this.selected = false, this.onTap});

  final ShowcaseFeature feature;
  final int? count;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? context.colours.primaryDark : context.colours.primaryLight;
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(selected ? context.colours.primaryLight : context.colours.secondaryDark),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
        minimumSize: WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMax))),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(feature.icon, size: textSM, color: fg),
          SizedBox(width: spaceXS),
          Text(
            feature.chipLabel(context, null).toUpperCase(),
            style: TextStyle(color: fg, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
          if (count != null) ...[
            SizedBox(width: spaceXS),
            Container(
              padding: EdgeInsets.symmetric(horizontal: spaceXXS, vertical: spaceXXXXS),
              decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
              child: Text(
                '$count',
                style: TextStyle(color: context.colours.primaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class OAuthFeatureStrip extends ConsumerWidget {
  const OAuthFeatureStrip({super.key, this.padding, this.selected, this.onSelected, this.features});

  final EdgeInsets? padding;
  final ShowcaseFeature? selected;
  final ValueChanged<ShowcaseFeature>? onSelected;
  final List<ShowcaseFeature>? features;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = features ?? ShowcaseFeature.uiAvailable;
    final counts = ref.watch(featureCountsProvider).valueOrNull ?? const <ShowcaseFeature, int?>{};
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(width: spaceXS),
        itemBuilder: (context, index) {
          final feature = items[index];
          return OAuthFeatureChip(
            feature: feature,
            count: feature.hasCount ? counts[feature] : null,
            selected: feature == selected,
            onTap: onSelected == null ? null : () => onSelected!(feature),
          );
        },
      ),
    );
  }
}
