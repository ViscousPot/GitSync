import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

double oauthFeaturesSidebarWidth(BuildContext context) => (MediaQuery.sizeOf(context).width * 0.30).clamp(220.0, 300.0);

double oauthFeatureListSidebarWidth(BuildContext context) => (MediaQuery.sizeOf(context).width * 0.32).clamp(260.0, 360.0);

Widget oauthBackButton(BuildContext context, {VoidCallback? onPressed}) => IconButton(
  onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
  icon: FaIcon(FontAwesomeIcons.arrowLeft, color: context.colours.primaryLight, size: textLG),
);

Route<T> oauthFeaturePageRoute<T>({required RouteSettings settings, required WidgetBuilder pageBuilder, bool instant = false}) => PageRouteBuilder<T>(
  settings: settings,
  pageBuilder: (context, animation, secondaryAnimation) => pageBuilder(context),
  transitionDuration: instant ? Duration.zero : const Duration(milliseconds: 300),
  reverseTransitionDuration: instant ? Duration.zero : const Duration(milliseconds: 300),
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      instant ? child : FadeTransition(opacity: animation, child: child),
);

Widget oauthFeatureSplitBody({required BuildContext context, required Widget sidebar, required Widget body}) => Row(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    SizedBox(
      width: oauthFeatureListSidebarWidth(context),
      child: SafeArea(top: false, right: false, child: sidebar),
    ),
    Expanded(child: body),
  ],
);

class OAuthFeaturesSidebar extends ConsumerWidget {
  const OAuthFeaturesSidebar({super.key, required this.gitProvider, required this.selected, required this.onSelected});

  final GitProvider gitProvider;
  final ShowcaseFeature selected;
  final ValueChanged<ShowcaseFeature> onSelected;

  Widget _item(BuildContext context, ShowcaseFeature item, int? count) {
    final isSelected = item == selected;
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXS),
      child: Material(
        color: isSelected ? context.colours.secondaryInfo.withAlpha(60) : context.colours.secondaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(cornerRadiusMD),
          side: BorderSide(color: isSelected ? context.colours.tertiaryInfo : Colors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(item),
          child: Padding(
            padding: EdgeInsets.all(spaceSM),
            child: Row(
              children: [
                FaIcon(item.icon, size: textLG, color: isSelected ? context.colours.tertiaryInfo : context.colours.secondaryLight),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Text(
                    item.labelForProvider(context, gitProvider).toUpperCase(),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                ),
                if (count != null) UiPill('$count'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(featureCountsProvider).valueOrNull ?? const <ShowcaseFeature, int?>{};
    return ListView(
      padding: EdgeInsets.only(left: spaceMD, right: spaceXS, top: spaceSM, bottom: spaceMD),
      children: [for (final item in ShowcaseFeature.uiAvailable) _item(context, item, item.hasCount ? counts[item] : null)],
    );
  }
}

class OAuthFeaturePageScaffold extends StatelessWidget {
  const OAuthFeaturePageScaffold({super.key, required this.gitProvider, required this.feature, required this.title, required this.body});

  final GitProvider gitProvider;
  final ShowcaseFeature feature;
  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: context.colours.primaryDark,
        surfaceTintColor: Colors.transparent,
        leading: oauthBackButton(context),
        title: Text(
          title,
          style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
        ),
      ),
      body: MediaQuery.orientationOf(context) != Orientation.landscape
          ? body
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: oauthFeaturesSidebarWidth(context),
                  child: SafeArea(
                    top: false,
                    right: false,
                    child: OAuthFeaturesSidebar(
                      gitProvider: gitProvider,
                      selected: feature,
                      onSelected: (selected) {
                        if (selected == feature) return;
                        Navigator.of(context).pop(selected);
                      },
                    ),
                  ),
                ),
                Expanded(child: body),
              ],
            ),
    );
  }
}
