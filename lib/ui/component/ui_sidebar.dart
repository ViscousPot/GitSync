import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/custom_showcase.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

enum UiSidebarSyncState { synced, ahead, behind, syncing, conflict }

class UiSidebarRepo {
  const UiSidebarRepo({required this.name, required this.branch, required this.lastSync, required this.state, this.detail = ''});

  final String name;
  final String branch;
  final String lastSync;
  final UiSidebarSyncState state;
  final String detail;
}

class UiSidebar extends StatefulWidget {
  const UiSidebar({
    super.key,
    required this.premium,
    required this.docked,
    required this.repos,
    this.repoCount,
    required this.activeRepo,
    this.onRepoChanged,
    this.onRepoSettings,
    this.onAppSettings,
    this.onHelp,
    this.onUnlock,
    this.onAddRepo,
    this.onBack,
    this.appSettingsIsBack = false,
    this.repoSettingsIsBack = false,
    this.addingRepo = false,
    this.addRepoGuideKey,
    this.appSettingsGuideKey,
  });

  final bool premium;
  final bool docked;
  final List<UiSidebarRepo?> repos;
  final int? repoCount;
  final int activeRepo;
  final ValueChanged<int>? onRepoChanged;
  final VoidCallback? onRepoSettings;
  final VoidCallback? onAppSettings;
  final VoidCallback? onHelp;
  final VoidCallback? onUnlock;
  final VoidCallback? onAddRepo;
  final VoidCallback? onBack;
  final bool appSettingsIsBack;
  final bool repoSettingsIsBack;
  final bool addingRepo;
  final GlobalKey? addRepoGuideKey;
  final GlobalKey? appSettingsGuideKey;

  @override
  State<UiSidebar> createState() => _UiSidebarState();
}

class _UiSidebarSkeletonCard extends StatefulWidget {
  const _UiSidebarSkeletonCard({required this.selected});

  final bool selected;

  @override
  State<_UiSidebarSkeletonCard> createState() => _UiSidebarSkeletonCardState();
}

class _UiSidebarSkeletonCardState extends State<_UiSidebarSkeletonCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: animSlow)..repeat(reverse: true);
  late final Animation<double> _opacity = Tween(begin: 0.45, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bone = context.colours.tertiaryDark;
    Widget box({required double width, required double height, BorderRadius? radius}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: bone, borderRadius: radius ?? BorderRadius.all(cornerRadiusSM)),
    );
    return FadeTransition(
      opacity: _opacity,
      child: Material(
        color: widget.selected ? context.colours.tertiaryDark : context.colours.primaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.all(spaceSM),
          child: Row(
            children: [
              box(width: 36, height: 36),
              SizedBox(width: spaceSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(width: 96, height: textMD),
                    SizedBox(height: spaceXXS),
                    box(width: 132, height: textXS),
                  ],
                ),
              ),
              SizedBox(width: spaceXS),
              box(width: 8, height: 8, radius: BorderRadius.all(cornerRadiusMax)),
            ],
          ),
        ),
      ),
    );
  }
}

class _UiSidebarState extends State<UiSidebar> {
  late int active = widget.activeRepo;

  @override
  void didUpdateWidget(covariant UiSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeRepo != widget.activeRepo) active = widget.activeRepo;
  }

  void _setRepo(int index) {
    if (active != index) setState(() => active = index);
    widget.onRepoChanged?.call(index);
  }

  List<UiSidebarRepo?> get repos => widget.premium ? widget.repos : (widget.repos.isEmpty ? const [] : [widget.repos.first]);

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(left: spaceMD + spaceXS, right: spaceMD, top: widget.docked ? spaceXS : spaceXXXS, bottom: spaceXS),
          child: SizedBox(
            height: 40,
            child: Row(
              children: [
                Text(
                  context.t.sidebarRepositoriesTitle,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: spaceMD, right: spaceMD, bottom: spaceSM),
          child: Row(
            children: [
              if (widget.premium && widget.repoCount == null)
                Container(
                  width: 84,
                  height: textXS,
                  decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
                )
              else
                Text(
                  widget.premium ? sprintf(context.t.sidebarRepositoryCount, [widget.repoCount ?? repos.length]) : context.t.sidebarSingleRepositoryCount,
                  style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                ),
              Spacer(),
              widget.premium
                  ? _pill(
                      context,
                      context.t.sidebarPremium,
                      icon: FontAwesomeIcons.solidGem,
                      color: context.colours.premiumSurface,
                      textColor: context.colours.premiumAccent,
                    )
                  : _pill(context, context.t.sidebarFree, color: context.colours.tertiaryDark, textColor: context.colours.secondaryLight),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: spaceSM),
            children: [
              for (var i = 0; i < repos.length; i++) ...[
                repos[i] == null ? _repoCardSkeleton(selected: i == active) : _repoCard(context, i, repos[i]!),
                SizedBox(height: spaceXS),
              ],
              if (repos.isEmpty && widget.repoCount == null) ...[_repoCardSkeleton(selected: true), SizedBox(height: spaceXS)],
              if (widget.addingRepo) _placeholder(context) else _addRepo(context),
            ],
          ),
        ),
        if (!widget.premium) _upsell(context),
        Divider(color: context.colours.tertiaryDark, height: 1),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
          child: Row(
            children: [
              Expanded(
                child: _footerButton(
                  context,
                  widget.appSettingsIsBack ? FontAwesomeIcons.arrowLeft : FontAwesomeIcons.gear,
                  widget.appSettingsIsBack ? context.t.backLabel : context.t.sidebarAppSettings,
                  onPressed: widget.appSettingsIsBack ? widget.onBack : widget.onAppSettings,
                  guideKey: widget.appSettingsIsBack ? null : widget.appSettingsGuideKey,
                ),
              ),
              Expanded(
                child: _footerButton(
                  context,
                  FontAwesomeIcons.solidCircleQuestion,
                  context.t.sidebarHelpDocs,
                  onPressed: widget.onHelp ?? () => launchUrl(Uri.parse(documentationLink)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    if (widget.docked) {
      return Material(
        color: context.colours.secondaryDark,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: context.colours.tertiaryDark)),
          ),
          child: SafeArea(left: false, right: false, bottom: false, child: content),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(topLeft: cornerRadiusLG),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 32, offset: Offset(0, 8))],
      ),
      child: Material(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.only(topLeft: cornerRadiusLG),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(topLeft: cornerRadiusLG),
            border: Border(
              left: BorderSide(color: context.colours.tertiaryDark),
              top: BorderSide(color: context.colours.tertiaryDark),
            ),
          ),
          child: content,
        ),
      ),
    );
  }

  Widget _pill(BuildContext context, String text, {FaIconData? icon, Color? color, Color? textColor}) => Container(
    padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS),
    decoration: BoxDecoration(color: color ?? context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[FaIcon(icon, size: textSM, color: textColor ?? context.colours.secondaryLight), SizedBox(width: spaceXXXS)],
        Text(
          text.toUpperCase(),
          style: TextStyle(color: textColor ?? context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );

  Color _stateColour(BuildContext context, UiSidebarSyncState state) => switch (state) {
    UiSidebarSyncState.synced => context.colours.tertiaryPositive,
    UiSidebarSyncState.ahead => context.colours.tertiaryInfo,
    UiSidebarSyncState.behind => context.colours.tertiaryWarning,
    UiSidebarSyncState.syncing => context.colours.secondaryLight,
    UiSidebarSyncState.conflict => context.colours.tertiaryNegative,
  };

  Widget _repoCardSkeleton({required bool selected}) => _UiSidebarSkeletonCard(selected: selected);

  Widget _repoCard(BuildContext context, int index, UiSidebarRepo repo) {
    final selected = index == active;
    final stateColour = _stateColour(context, repo.state);
    return AnimatedContainer(
      duration: animFast,
      decoration: BoxDecoration(
        color: selected ? context.colours.tertiaryDark : context.colours.primaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            onPressed: () => _setRepo(index),
            style: ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
              shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                  child: Text(
                    repo.name.isEmpty ? '?' : repo.name.substring(0, 1).toUpperCase(),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.w900),
                  ),
                ),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        repo.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceXXXXS),
                      Row(
                        children: [
                          FaIcon(FontAwesomeIcons.codeBranch, size: textSM, color: context.colours.secondaryLight),
                          SizedBox(width: spaceXXXS),
                          Flexible(
                            child: Text(
                              '${repo.branch}, ${repo.lastSync}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: stateColour, shape: BoxShape.circle),
                    ),
                    if (repo.detail.isNotEmpty) ...[
                      SizedBox(height: spaceXXXS),
                      Text(
                        repo.detail.toUpperCase(),
                        style: TextStyle(color: stateColour, fontSize: textXXS, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: animFast,
            alignment: Alignment.topCenter,
            child: selected ? _activeDetails(context) : SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _activeDetails(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          onPressed: widget.repoSettingsIsBack ? widget.onBack : widget.onRepoSettings ?? () {},
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
            alignment: Alignment.centerLeft,
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
          ),
          icon: FaIcon(
            widget.repoSettingsIsBack ? FontAwesomeIcons.arrowLeft : FontAwesomeIcons.sliders,
            size: textSM,
            color: context.colours.primaryLight,
          ),
          label: Row(
            children: [
              Expanded(
                child: Text(
                  (widget.repoSettingsIsBack ? context.t.backLabel : context.t.repositorySettings).toUpperCase(),
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
                ),
              ),
              if (!widget.repoSettingsIsBack) FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: context.colours.tertiaryLight),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _placeholder(BuildContext context) => UiDashedBorder(
    color: context.colours.tertiaryInfo,
    radius: cornerRadiusMD.x,
    child: Container(
      padding: EdgeInsets.all(spaceSM),
      decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
            child: FaIcon(FontAwesomeIcons.plus, size: textMD, color: context.colours.tertiaryInfo),
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t.newRepository,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                ),
                Text(
                  context.t.choosingWhatToAdd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _addRepo(BuildContext context) {
    final locked = !widget.premium;
    Widget child = UiDashedBorder(
      color: locked ? context.colours.premiumBorder : context.colours.tertiaryLight.withValues(alpha: 0.6),
      radius: cornerRadiusMD.x,
      child: TextButton(
        onPressed: (locked ? widget.onUnlock : widget.onAddRepo) ?? () {},
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: locked ? context.colours.premiumSurface : context.colours.tertiaryDark,
                borderRadius: BorderRadius.all(cornerRadiusSM),
              ),
              child: FaIcon(
                locked ? FontAwesomeIcons.solidGem : FontAwesomeIcons.plus,
                size: textMD,
                color: locked ? context.colours.premiumAccent : context.colours.primaryLight,
              ),
            ),
            SizedBox(width: spaceSM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t.addRepositorySheetTitle.toUpperCase(),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    locked ? context.t.sidebarUnlockMultipleRepos : context.t.sidebarCloneOrOpenFolder,
                    style: TextStyle(color: locked ? context.colours.premiumTextSecondary : context.colours.secondaryLight, fontSize: textXS),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (widget.addRepoGuideKey != null) {
      child = CustomShowcase(
        globalKey: widget.addRepoGuideKey!,
        cornerRadius: cornerRadiusMax,
        richContent: ShowcaseTooltipContent(
          title: context.t.showcaseAddMoreTitle,
          subtitle: context.t.showcaseAddMoreSubtitle,
          featureRows: [
            ShowcaseFeatureRow(icon: FontAwesomeIcons.solidFolderOpen, text: context.t.showcaseAddMoreFeatureSwitch),
            ShowcaseFeatureRow(icon: FontAwesomeIcons.squarePen, text: context.t.showcaseAddMoreFeatureManage),
            ShowcaseFeatureRow(icon: FontAwesomeIcons.solidGem, text: context.t.showcaseAddMoreFeaturePremium),
          ],
        ),
        customTooltipActions: [
          TooltipActionButton(
            backgroundColor: context.colours.secondaryInfo,
            textStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: textSM, color: context.colours.primaryLight),
            leadIcon: ActionButtonIcon(
              icon: FaIcon(FontAwesomeIcons.solidFileLines, color: context.colours.primaryLight, size: textSM),
            ),
            name: context.t.learnMore.toUpperCase(),
            onTap: () => launchUrl(Uri.parse(premiumDocsLink)),
            type: null,
            borderRadius: BorderRadius.all(cornerRadiusMD),
            padding: EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceXS),
          ),
        ],
        child: child,
      );
    }
    return child;
  }

  Widget _upsell(BuildContext context) => Padding(
    padding: EdgeInsets.all(spaceSM),
    child: TextButton(
      onPressed: widget.onUnlock ?? () {},
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(context.colours.premiumSurface),
        padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      child: Row(
        children: [
          FaIcon(FontAwesomeIcons.solidGem, size: textLG, color: context.colours.premiumAccent),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t.sidebarGetPremium.toUpperCase(),
                  style: TextStyle(color: context.colours.premiumAccent, fontSize: textSM, fontWeight: FontWeight.w900),
                ),
                Text(
                  context.t.sidebarPremiumFeatures,
                  style: TextStyle(color: context.colours.premiumTextSecondary, fontSize: textXS),
                ),
              ],
            ),
          ),
          FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: context.colours.premiumAccent),
        ],
      ),
    ),
  );

  Widget _footerButton(BuildContext context, FaIconData icon, String label, {VoidCallback? onPressed, GlobalKey? guideKey}) {
    Widget child = TextButton.icon(
      onPressed: onPressed ?? () {},
      style: ButtonStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
      ),
      icon: FaIcon(icon, size: textSM, color: context.colours.secondaryLight),
      label: Text(
        label.toUpperCase(),
        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
      ),
    );
    if (guideKey != null) {
      child = CustomShowcase(
        globalKey: guideKey,
        cornerRadius: cornerRadiusMax,
        richContent: ShowcaseTooltipContent(
          title: context.t.showcaseGlobalSettingsTitle,
          subtitle: context.t.showcaseGlobalSettingsSubtitle,
          featureRows: [
            ShowcaseFeatureRow(icon: FontAwesomeIcons.sliders, text: context.t.showcaseGlobalSettingsFeatureTheme),
            ShowcaseFeatureRow(icon: FontAwesomeIcons.solidFloppyDisk, text: context.t.showcaseGlobalSettingsFeatureBackup),
            ShowcaseFeatureRow(icon: FontAwesomeIcons.chalkboardUser, text: context.t.showcaseGlobalSettingsFeatureSetup),
          ],
        ),
        child: child,
      );
    }
    return child;
  }
}
