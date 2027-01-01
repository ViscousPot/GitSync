import 'dart:io';

import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/github_manager.dart';
import 'package:GitSync/api/manager/premium_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/button_setting.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/dialog/info_dialog.dart' as InfoDialog;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

const double _premiumFeatureCardHeight = 336;
const double _premiumCardMaxWidth = 336;

class UnlockPremium extends ConsumerStatefulWidget {
  const UnlockPremium({super.key, this.onboarding = false});
  final bool onboarding;
  @override
  ConsumerState<UnlockPremium> createState() => _UnlockPremiumState();
}

class _UnlockPremiumState extends ConsumerState<UnlockPremium> {
  PageController _pageController = PageController();
  bool _isLandscape = false;
  int _currentPage = 0;
  bool _restoringPurchase = false;
  static const _price = "\$20.00";

  @override
  void initState() {
    super.initState();
    if (mounted && ref.read(premiumStatusProvider) == true) {
      Navigator.pop(context, true);
    }
    initAsync(() async {
      await premiumManager.updateGitHubSponsorPremium();
      if (mounted && ref.read(premiumStatusProvider) == true) {
        Navigator.pop(context, true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    if (isLandscape != _isLandscape) {
      _isLandscape = isLandscape;
      _currentPage = 0;
      final previous = _pageController;
      _pageController = PageController();
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _featureRow(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spaceXXXS),
      child: Row(
        children: [
          FaIcon(FontAwesomeIcons.solidCircleCheck, color: context.colours.premiumAccent, size: textSM),
          SizedBox(width: spaceXS),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w600, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureCard(
    BuildContext context, {
    required FaIconData icon,
    required String badgeLabel,
    required String title,
    required String subtitle,
    required List<String> features,
    String? tag,
    bool storeOnly = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: context.colours.premiumSurface,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        border: Border.all(color: context.colours.premiumBorder, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.colours.premiumBg,
                    borderRadius: BorderRadius.all(cornerRadiusSM),
                    border: Border.all(color: context.colours.premiumBorder, width: 1),
                  ),
                  child: Center(
                    child: FaIcon(icon, size: textLG, color: context.colours.premiumAccent),
                  ),
                ),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Text(
                    badgeLabel.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.colours.premiumAccent, fontSize: textXS, fontWeight: FontWeight.w900),
                  ),
                ),
                if (storeOnly) UiPill(context.t.premiumStoreOnly, color: context.colours.premiumBorder, textColor: context.colours.premiumAccent),
                if (tag != null) ...[
                  SizedBox(width: spaceXXXS),
                  UiPill(tag, color: context.colours.premiumAccent, textColor: context.colours.premiumBg),
                ],
              ],
            ),
            SizedBox(height: spaceSM),
            Text(
              title,
              style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: spaceXXXS),
            Text(
              subtitle,
              style: TextStyle(color: context.colours.premiumTextSecondary, fontSize: textXS, height: 1.4),
            ),
            SizedBox(height: spaceSM),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
                decoration: BoxDecoration(color: context.colours.premiumBg, borderRadius: BorderRadius.all(cornerRadiusSM)),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final feature in features) _featureRow(feature)],
                  ),
                ),
              ),
            ),
            if (storeOnly) ...[
              SizedBox(height: spaceSM),
              TextButton(
                onPressed: () => launchUrl(Uri.parse("https://play.google.com/store/apps/details?id=com.viscouspot.gitsync")),
                style: ButtonStyle(
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  minimumSize: WidgetStatePropertyAll(Size.zero),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(FontAwesomeIcons.store, color: context.colours.premiumAccent, size: textSM),
                    SizedBox(width: spaceXS),
                    Flexible(
                      child: Text(
                        context.t.premiumAvailableOnPlayStore,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.premiumAccent, fontSize: textXS, fontWeight: FontWeight.w800),
                      ),
                    ),
                    SizedBox(width: spaceXXXS),
                    FaIcon(FontAwesomeIcons.chevronRight, color: context.colours.premiumAccent, size: textSM),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _outlinedPremiumButton(BuildContext context, {required String label, required VoidCallback? onPressed, double? height}) => SizedBox(
    height: height,
    width: double.infinity,
    child: TextButton(
      style: ButtonStyle(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS)),
        backgroundColor: WidgetStatePropertyAll(context.colours.premiumSurface),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(cornerRadiusMD),
            side: BorderSide(width: spaceXXXS, color: context.colours.premiumBorder, strokeAlign: BorderSide.strokeAlignCenter),
          ),
        ),
      ),
      onPressed: onPressed,
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: context.colours.premiumTextSecondary, fontWeight: FontWeight.bold, fontSize: textMD),
      ),
    ),
  );

  Future<void> _verifyGhSponsor() async {
    final t = context.t;
    final result = await GithubManager().launchOAuthFlow(["read:user", "user:email"]);
    if (result == null) return;

    await repoManager.setStringNullable(StorageKey.repoman_ghSponsorToken, result.$3);
    final check = await premiumManager.updateGitHubSponsorPremium();
    if (!mounted) return;

    if (ref.read(premiumStatusProvider) == true) {
      Navigator.pop(context, true);
      return;
    }

    switch (check) {
      case GhSponsorCheck.sponsor:
        return;
      case GhSponsorCheck.notSponsor:
        await InfoDialog.showDialog(
          context,
          t.sponsorNotFoundTitle,
          t.sponsorNotFoundMessage,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: spaceMD),
              ButtonSetting(
                text: t.becomeASponsor,
                icon: FontAwesomeIcons.solidHeart,
                onPressed: () async {
                  final uri = Uri.parse(contributeLink);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  }
                },
              ),
            ],
          ),
        );
      case GhSponsorCheck.tokenRejected:
        await InfoDialog.showDialog(context, t.sponsorCheckFailedTitle, t.sponsorCheckRejectedMessage);
      case GhSponsorCheck.notLinked:
      case GhSponsorCheck.unreachable:
        await InfoDialog.showDialog(context, t.sponsorCheckFailedTitle, t.sponsorCheckFailedMessage);
    }
  }

  Future<void> _restorePurchase() async {
    if (_restoringPurchase) return;
    setState(() => _restoringPurchase = true);
    try {
      await _verifyGhSponsor();
    } finally {
      if (mounted) setState(() => _restoringPurchase = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Platform.isIOS;
    final cards = <Widget>[
      _featureCard(
        context,
        icon: FontAwesomeIcons.wandMagicSparkles,
        badgeLabel: context.t.premiumAiBadge,
        storeOnly: true,
        tag: context.t.newLabel,
        title: context.t.premiumAiTitle,
        subtitle: context.t.premiumAiSubtitle,
        features: [
          context.t.premiumAiCreditsFeature,
          context.t.premiumAiPoweredFeature,
          context.t.premiumAiHostedFeature,
          context.t.premiumAiKeepFeature,
        ],
      ),
      _featureCard(
        context,
        icon: FontAwesomeIcons.layerGroup,
        badgeLabel: context.t.addMore,
        title: context.t.premiumMultiRepoTitle,
        subtitle: context.t.premiumMultiRepoSubtitle,
        features: [
          context.t.premiumUnlimitedContainers,
          context.t.premiumIndependentAuth,
          context.t.premiumAutoAddSubmodules,
        ],
      ),
      if (isIOS)
        _featureCard(
          context,
          icon: FontAwesomeIcons.arrowsRotate,
          badgeLabel: "ESS",
          storeOnly: true,
          tag: context.t.premiumIosOnlyTag,
          title: context.t.enhancedScheduledSync,
          subtitle: context.t.premiumEnhancedSyncSubtitle,
          features: [
            context.t.premiumSyncPerMinute,
            context.t.premiumServerTriggered,
            context.t.premiumWorksAppClosed,
            context.t.premiumReliableDelivery,
          ],
        ),
      _featureCard(
        context,
        icon: FontAwesomeIcons.fileArrowUp,
        badgeLabel: context.t.premiumLargeFilesBadge,
        storeOnly: true,
        title: context.t.premiumGitLfsTitle,
        subtitle: context.t.premiumGitLfsSubtitle,
        features: [
          context.t.premiumFullLfsSupport,
          context.t.premiumTrackLargeFiles,
          context.t.premiumAutoLfsPullPush,
        ],
      ),
      _featureCard(
        context,
        icon: FontAwesomeIcons.filter,
        badgeLabel: context.t.premiumFiltersBadge,
        storeOnly: true,
        title: context.t.premiumGitFiltersTitle,
        subtitle: context.t.premiumGitFiltersSubtitle,
        features: [
          context.t.premiumGitLfsFilter,
          context.t.premiumGitCryptFilter,
          context.t.premiumMoreFiltersSoon,
        ],
      ),
    ];

    final List<List<Widget>> pages;
    if (_isLandscape) {
      pages = [for (var index = 0; index < cards.length; index += 2) cards.sublist(index, index + 2 > cards.length ? cards.length : index + 2)];
    } else {
      pages = [
        for (final card in cards) [card],
      ];
    }
    final horizontalPadding = _isLandscape ? spaceMD : spaceLG;

    return Scaffold(
      backgroundColor: context.colours.premiumBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: _isLandscape ? spaceMD : spaceXL,
                top: _isLandscape ? spaceSM : spaceLG,
                right: _isLandscape ? spaceMD : spaceXL,
              ),
              child: widget.onboarding
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            FaIcon(FontAwesomeIcons.solidGem, color: context.colours.premiumAccent, size: textLG),
                            SizedBox(width: spaceSM),
                            Expanded(
                              child: Text(
                                context.t.premiumOnboardingTitle,
                                style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spaceXS),
                        Text(
                          context.t.premiumOnboardingSubtitle,
                          style: TextStyle(color: context.colours.premiumTextSecondary, fontSize: textSM, fontWeight: FontWeight.w600, height: 1.35),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        FaIcon(FontAwesomeIcons.solidGem, color: context.colours.premiumAccent, size: textLG),
                        SizedBox(width: spaceSM),
                        Expanded(
                          child: Text(
                            context.t.premiumTitle,
                            style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, scrollConstraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: scrollConstraints.maxHeight),
                      child: Column(
                        children: [
                          SizedBox(height: _isLandscape ? 0 : spaceXS),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: _isLandscape ? spaceSM : spaceMD),
                            child: SizedBox(
                              height: _premiumFeatureCardHeight,
                              child: PageView(
                                controller: _pageController,
                                onPageChanged: (index) {
                                  setState(() => _currentPage = index);
                                },
                                children: [
                                  for (final pageCards in pages)
                                    LayoutBuilder(
                                      builder: (context, pageConstraints) {
                                        if (pageCards.length == 1) {
                                          final width = pageConstraints.maxWidth.clamp(0.0, _premiumCardMaxWidth).toDouble();
                                          return Center(
                                            child: SizedBox(width: width, height: pageConstraints.maxHeight, child: pageCards.first),
                                          );
                                        }
                                        final gap = spaceMD;
                                        final width = ((pageConstraints.maxWidth - gap) / 2).clamp(0.0, _premiumCardMaxWidth).toDouble();
                                        return Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.stretch,
                                          children: [
                                            SizedBox(width: width, child: pageCards[0]),
                                            SizedBox(width: gap),
                                            SizedBox(width: width, child: pageCards[1]),
                                          ],
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: _isLandscape ? spaceMD : spaceLG),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(pages.length, (index) {
                                final isActive = _currentPage == index;
                                return AnimatedContainer(
                                  duration: animFast,
                                  margin: EdgeInsets.symmetric(horizontal: spaceXXXS),
                                  width: isActive ? spaceMD : spaceXS,
                                  height: spaceXS,
                                  decoration: BoxDecoration(
                                    color: isActive ? context.colours.premiumAccent : context.colours.premiumAccent.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.all(cornerRadiusMax),
                                  ),
                                );
                              }),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: spaceMD, left: spaceLG, right: spaceLG),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FaIcon(FontAwesomeIcons.solidHeart, color: context.colours.premiumAccent, size: textSM),
                                    SizedBox(width: spaceXS),
                                    Text(
                                      context.t.premiumIndieDevTitle.toUpperCase(),
                                      style: TextStyle(color: context.colours.premiumAccent, fontSize: textXS, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                                SizedBox(height: spaceXS),
                                Text(
                                  context.t.premiumIndieDevSubtitle,
                                  style: TextStyle(color: context.colours.premiumTextSecondary, fontSize: textXS, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: spaceSM, left: spaceMD, right: spaceMD),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextButton(
                                  style: ButtonStyle(
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS)),
                                    backgroundColor: WidgetStatePropertyAll(context.colours.premiumAccent),
                                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                                  ),
                                  child: Text(
                                    sprintf(context.t.premiumPurchaseNow, [_price]).toUpperCase(),
                                    style: TextStyle(color: context.colours.premiumBg, fontWeight: FontWeight.bold, fontSize: textMD),
                                  ),
                                  onPressed: () async {
                                    await launchUrl(Uri.parse(contributeLink));
                                    if (context.mounted) {
                                      await _verifyGhSponsor();
                                    }
                                  },
                                ),
                                SizedBox(height: spaceMD),
                                SizedBox(
                                  height: 44,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      TextButton(
                                        style: ButtonStyle(
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS)),
                                          backgroundColor: WidgetStatePropertyAll(context.colours.premiumSurface),
                                          shape: WidgetStatePropertyAll(
                                            RoundedRectangleBorder(
                                              borderRadius: BorderRadius.all(cornerRadiusMD),
                                              side: BorderSide(
                                                width: spaceXXXS,
                                                color: context.colours.premiumBorder,
                                                strokeAlign: BorderSide.strokeAlignCenter,
                                              ),
                                            ),
                                          ),
                                        ),
                                        child: _restoringPurchase
                                            ? SizedBox(
                                                height: textMD,
                                                width: textMD,
                                                child: CircularProgressIndicator(color: context.colours.premiumTextSecondary, strokeWidth: spaceXXXS),
                                              )
                                            : Text(
                                                context.t.restorePurchase.toUpperCase(),
                                                style: TextStyle(
                                                  color: context.colours.premiumTextSecondary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: textMD,
                                                ),
                                              ),
                                        onPressed: _restoringPurchase ? null : _restorePurchase,
                                      ),
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        bottom: 0,
                                        child: TextButton(
                                          style: ButtonStyle(
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM)),
                                            minimumSize: WidgetStatePropertyAll(Size.zero),
                                            backgroundColor: WidgetStatePropertyAll(context.colours.premiumAccent),
                                            shape: WidgetStatePropertyAll(
                                              RoundedRectangleBorder(
                                                borderRadius: BorderRadius.all(cornerRadiusMD),
                                                side: BorderSide(
                                                  width: spaceXXXS,
                                                  color: context.colours.premiumAccent,
                                                  strokeAlign: BorderSide.strokeAlignCenter,
                                                ),
                                              ),
                                            ),
                                          ),
                                          onPressed: _restoringPurchase ? null : _verifyGhSponsor,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    'GITHUB',
                                                    maxLines: 1,
                                                    style: TextStyle(
                                                      color: context.colours.premiumBg,
                                                      fontWeight: FontWeight.w900,
                                                      fontSize: textXS,
                                                      height: 1,
                                                    ),
                                                  ),
                                                  SizedBox(height: spaceXXXXS),
                                                  Text(
                                                    'SPONSORS',
                                                    maxLines: 1,
                                                    style: TextStyle(
                                                      color: context.colours.premiumBg,
                                                      fontWeight: FontWeight.w900,
                                                      fontSize: textXS,
                                                      height: 1,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(width: spaceXS),
                                              FaIcon(FontAwesomeIcons.github, color: context.colours.premiumBg),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: spaceSM),
                                _outlinedPremiumButton(
                                  context,
                                  label: context.t.premiumEnterprise,
                                  height: 44,
                                  onPressed: () => launchUrl(Uri.parse(premiumDocsLink)),
                                ),
                                if (widget.onboarding) ...[
                                  SizedBox(height: spaceSM),
                                  _outlinedPremiumButton(context, label: context.t.skip, height: 44, onPressed: () => Navigator.of(context).maybePop()),
                                ] else ...[
                                  SizedBox(height: spaceXS),
                                  TextButton(
                                    style: ButtonStyle(
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS)),
                                      backgroundColor: WidgetStatePropertyAll(Colors.transparent),
                                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                                    ),
                                    child: Text(
                                      context.t.premiumNotNow.toUpperCase(),
                                      style: TextStyle(color: context.colours.premiumTextSecondary, fontWeight: FontWeight.bold, fontSize: textMD),
                                    ),
                                    onPressed: () => Navigator.of(context).maybePop(),
                                  ),
                                ],
                                SizedBox(height: spaceSM),
                                Text(
                                  context.t.premiumFootnote,
                                  style: TextStyle(color: context.colours.premiumTextSecondary, fontSize: textXXS),
                                  textAlign: TextAlign.center,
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
          ],
        ),
      ),
    );
  }
}

@pragma('vm:entry-point')
Route<bool?> createUnlockPremiumRoute(BuildContext context, Object? args) {
  (args as Map<dynamic, dynamic>);
  return PageRouteBuilder(
    settings: const RouteSettings(name: unlock_premium),
    pageBuilder: (context, animation, secondaryAnimation) => UnlockPremium(onboarding: args["onboarding"] ?? false),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      final curve = Curves.ease;
      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
