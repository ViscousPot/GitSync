import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';

const double uiSheetMaxLandscapeWidth = 640;
const double uiSheetMaxPortraitWidth = 420;

double uiSheetMaxWidth(BuildContext context) =>
    MediaQuery.orientationOf(context) == Orientation.landscape ? uiSheetMaxLandscapeWidth : uiSheetMaxPortraitWidth;

Future<T?> showUiSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: context.colours.primaryDark,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: cornerRadiusLG)),
  constraints: BoxConstraints(maxWidth: uiSheetMaxWidth(context)),
  builder: builder,
);

class UiSheetFrame extends StatelessWidget {
  const UiSheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.titleLeading,
    this.titleHelp,
    this.titleTrailing,
    this.subtitle,
    this.subtitleStyle,
    this.footer,
    this.maxHeightFactor = 0.85,
  });

  final String title;
  final Widget child;
  final Widget? titleLeading;
  final Widget? titleHelp;
  final Widget? titleTrailing;
  final String? subtitle;
  final TextStyle? subtitleStyle;
  final Widget? footer;
  final double maxHeightFactor;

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
          constraints: BoxConstraints(maxHeight: availableHeight * maxHeightFactor),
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
                Row(
                  children: [
                    if (titleLeading != null) ...[titleLeading!, SizedBox(width: spaceSM)],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  title,
                                  style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                                ),
                              ),
                              if (titleHelp != null) ...[SizedBox(width: spaceXS), titleHelp!],
                            ],
                          ),
                          if (titleLeading != null && subtitle != null)
                            Text(
                              subtitle!,
                              style: subtitleStyle ?? TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                            ),
                        ],
                      ),
                    ),
                    if (titleTrailing != null) titleTrailing!,
                  ],
                ),
                if (titleLeading == null && subtitle != null) ...[
                  SizedBox(height: spaceXXXS),
                  Text(
                    subtitle!,
                    style: subtitleStyle ?? TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                  ),
                ],
                SizedBox(height: spaceSM),
                Flexible(child: SingleChildScrollView(child: child)),
                if (footer != null) ...[SizedBox(height: spaceXS), footer!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
