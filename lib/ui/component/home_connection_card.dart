import 'dart:io';

import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/auth_method_icon.dart';
import 'package:GitSync/ui/component/provider_icons.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/dialog/repo_auth_flow.dart';
import 'package:GitSync/ui/dialog/remotes_sheet.dart';
import 'package:GitSync/ui/dialog/sync_settings_sheets.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

class HomeRepositoryCardSkeleton extends StatefulWidget {
  const HomeRepositoryCardSkeleton({super.key});

  @override
  State<HomeRepositoryCardSkeleton> createState() => _HomeRepositoryCardSkeletonState();
}

class _HomeRepositoryCardSkeletonState extends State<HomeRepositoryCardSkeleton> with SingleTickerProviderStateMixin {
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
    Widget box({double? width, required double height, BorderRadius? radius}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: bone, borderRadius: radius ?? BorderRadius.all(cornerRadiusSM)),
    );
    Widget well({required double labelWidth, double? valueWidth, bool showTrailing = false, double? height}) => Container(
      height: height ?? 54,
      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
      decoration: BoxDecoration(color: context.colours.primaryDark.withAlpha(150), borderRadius: BorderRadius.all(cornerRadiusSM)),
      child: Row(
        children: [
          box(width: textMD, height: textMD),
          SizedBox(width: spaceSM),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                box(width: labelWidth, height: textXXS, radius: BorderRadius.all(cornerRadiusMax)),
                SizedBox(height: spaceXXS),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: valueWidth == null ? 1 : valueWidth,
                    child: box(height: textSM),
                  ),
                ),
              ],
            ),
          ),
          if (showTrailing) ...[SizedBox(width: spaceXS), box(width: textSM, height: textSM)],
        ],
      ),
    );
    return FadeTransition(
      opacity: _opacity,
      child: Material(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.only(left: spaceXS, right: spaceXS, bottom: spaceXS),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(left: spaceXXXS, right: spaceXXXS, top: spaceXS, bottom: spaceXS),
                child: Row(
                  children: [
                    box(width: 94, height: textXXS, radius: BorderRadius.all(cornerRadiusMax)),
                    Spacer(),
                    box(width: 32, height: textXXS, radius: BorderRadius.all(cornerRadiusMax)),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(child: well(labelWidth: 78, showTrailing: true)),
                  SizedBox(width: spaceXXS),
                  Container(
                    width: 88,
                    height: 54,
                    padding: EdgeInsets.symmetric(horizontal: spaceSM),
                    decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        box(width: textLG, height: textLG, radius: BorderRadius.all(cornerRadiusMax)),
                        SizedBox(width: spaceXS),
                        box(width: 34, height: textXS, radius: BorderRadius.all(cornerRadiusMax)),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: spaceXXS),
              well(labelWidth: 64, valueWidth: 0.55),
              SizedBox(height: spaceXXS),
              well(labelWidth: 74, valueWidth: 0.32),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeConnectionCard extends ConsumerStatefulWidget {
  const HomeConnectionCard({
    super.key,
    required this.onEdit,
    required this.onReload,
    required this.onAuthChanged,
    required this.formatDirectory,
  });

  final Future<void> Function() onEdit;
  final Future<void> Function() onReload;
  final Future<void> Function() onAuthChanged;
  final String Function(String) formatDirectory;

  @override
  ConsumerState<HomeConnectionCard> createState() => _HomeConnectionCardState();
}

class _HomeConnectionCardState extends ConsumerState<HomeConnectionCard> with WidgetsBindingObserver {
  bool _syncLoaded = false;
  bool _appSyncActive = false;
  List<String> _appLabels = const [];
  bool _scheduleEnabled = false;
  String _scheduleUnit = 'min';
  int _scheduleRate = 15;
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSyncInfo();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadSyncInfo();
  }

  Future<void> _loadSyncInfo() async {
    final token = ++_loadToken;
    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    final accessibilityEnabled = Platform.isIOS || await AccessibilityServiceHelper.isAccessibilityServiceEnabled();
    final opened = await manager.getBool(StorageKey.setman_syncOnAppOpened);
    final closed = await manager.getBool(StorageKey.setman_syncOnAppClosed);
    final packages = await manager.getApplicationPackages();
    final schedule = await manager.getString(StorageKey.setman_schedule);
    final parts = schedule.split('|');
    final frequency = parts.isNotEmpty ? parts.first : 'never';
    final parsedRate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final scheduleEnabled = frequency != 'never' && parsedRate > 0;
    final scheduleUnit = ['min', 'hour', 'day', 'week'].contains(frequency) ? frequency : 'min';
    final appSyncActive = accessibilityEnabled && (opened || closed) && (Platform.isIOS || packages.isNotEmpty);
    final appLabels = <String>[];
    if (appSyncActive && Platform.isAndroid) {
      for (final packageName in packages) {
        try {
          appLabels.add(await AccessibilityServiceHelper.getApplicationLabel(packageName));
        } catch (_) {
          appLabels.add(packageName);
        }
      }
    }
    if (!mounted || token != _loadToken) return;
    setState(() {
      _syncLoaded = true;
      _appSyncActive = appSyncActive;
      _appLabels = appLabels;
      _scheduleEnabled = scheduleEnabled;
      _scheduleUnit = scheduleUnit;
      _scheduleRate = parsedRate > 0 ? parsedRate : 15;
    });
  }

  Future<void> _openSettings() async {
    await widget.onEdit();
    if (!mounted) return;
    await _loadSyncInfo();
  }

  Future<void> _openRemotes(BuildContext context) async {
    final dirPath = ref.read(gitDirPathProvider).valueOrNull?.$2;
    if (dirPath == null) return;
    await showRemotesSheet(context, dirPath: dirPath, onReload: widget.onReload);
  }

  Future<void> _openAuth() async {
    final changed = await pickRepoAuth(context, ref);
    if (!changed || !mounted) return;
    await widget.onAuthChanged();
  }

  Widget _wellBox(BuildContext context, {required Widget child, EdgeInsets? padding, VoidCallback? onTap}) {
    final content = Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
      child: child,
    );
    return Material(
      color: onTap == null ? context.colours.primaryDark.withAlpha(150) : context.colours.tertiaryDark,
      borderRadius: BorderRadius.all(cornerRadiusSM),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }

  Widget _well(
    BuildContext context, {
    required FaIconData icon,
    required String label,
    required Widget child,
    Widget? leading,
    Color? iconColour,
    VoidCallback? onTap,
  }) => _wellBox(
    context,
    onTap: onTap,
    child: Row(
      children: [
        SizedBox(
          width: textLG,
          child: Center(
            child: leading ?? FaIcon(icon, size: textMD, color: iconColour ?? context.colours.secondaryLight),
          ),
        ),
        SizedBox(width: spaceSM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: uiTinyLabelStyle(context)),
              SizedBox(height: spaceXXXXS),
              child,
            ],
          ),
        ),
        if (onTap != null) ...[SizedBox(width: spaceXS), FaIcon(FontAwesomeIcons.caretDown, size: textMD, color: context.colours.secondaryLight)],
      ],
    ),
  );

  TextStyle _wellValue(BuildContext context, {bool muted = false, Color? colour}) => TextStyle(
    color: colour ?? (muted ? context.colours.secondaryLight : context.colours.primaryLight),
    fontSize: textSM,
    fontWeight: FontWeight.w500,
  );

  Widget _startEllipsis(BuildContext context, String text, TextStyle style) => ExtendedText(
    text,
    maxLines: 1,
    softWrap: false,
    overflowWidget: TextOverflowWidget(
      position: TextOverflowPosition.start,
      child: Text('…', style: style.copyWith(color: context.colours.tertiaryLight)),
    ),
    style: style,
  );

  List<Widget> _syncPills(BuildContext context) {
    final pills = <Widget>[];
    if (_appSyncActive) {
      if (Platform.isIOS) {
        pills.add(UiPill(context.t.appSync, icon: FontAwesomeIcons.mobileScreen, textColor: context.colours.primaryLight));
      } else {
        for (final label in _appLabels) {
          pills.add(UiPill(label, icon: FontAwesomeIcons.mobileScreen, textColor: context.colours.primaryLight));
        }
      }
    }
    if (_scheduleEnabled) {
      pills.add(
        UiPill(
          sprintf(context.t.scheduledEvery, [syncIntervalSummary(context, _scheduleUnit, _scheduleRate)]),
          icon: FontAwesomeIcons.clock,
          textColor: context.colours.primaryLight,
        ),
      );
    }
    if (pills.isEmpty) {
      pills.add(UiPill(context.t.manualOnly, icon: FontAwesomeIcons.handPointer));
    }
    return pills;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<int>>(repoIndexProvider, (_, __) => _loadSyncInfo());
    final gitDirPathAsync = ref.watch(gitDirPathProvider);
    final remoteUrlAsync = ref.watch(remoteUrlLinkProvider);
    final remoteNameAsync = ref.watch(remoteNameProvider);
    final authAsync = ref.watch(isAuthenticatedProvider);
    if (!_syncLoaded ||
        (!gitDirPathAsync.hasValue && gitDirPathAsync.isLoading) ||
        (!remoteUrlAsync.hasValue && remoteUrlAsync.isLoading) ||
        (!remoteNameAsync.hasValue && remoteNameAsync.isLoading) ||
        (!authAsync.hasValue && authAsync.isLoading)) {
      return const HomeRepositoryCardSkeleton();
    }
    final gitDirPath = gitDirPathAsync.valueOrNull;
    final remoteUrlLink = remoteUrlAsync.valueOrNull;
    final remoteName = remoteNameAsync.valueOrNull ?? '';
    final provider = ref.watch(gitProviderProvider).valueOrNull;
    final authenticated = authAsync.valueOrNull ?? false;
    final scopedOauth = ref.watch(githubScopedOauthProvider).valueOrNull ?? false;
    final dirPath = gitDirPath?.$2;
    final hasDir = dirPath != null;
    final remoteUrl = remoteUrlLink?.$1;
    final remoteLabel = remoteUrl != null && remoteName.isNotEmpty
        ? '${context.t.remote.toUpperCase()} · ${remoteName.toUpperCase()}'
        : context.t.remote.toUpperCase();
    final remoteValue = remoteUrl ?? (hasDir ? context.t.noRemoteConfigured : context.t.repoNotFound);

    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openSettings,
        child: Padding(
          padding: EdgeInsets.only(left: spaceXS, right: spaceXS, bottom: spaceXS),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(left: spaceXXXS, right: spaceXXXS, top: spaceXS, bottom: spaceXS),
                child: Row(
                  children: [
                    Text(context.t.repositoryCard.toUpperCase(), style: uiTinyLabelStyle(context)),
                    Spacer(),
                    Text(
                      context.t.edit.toUpperCase(),
                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(width: spaceXXXS),
                    FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: context.colours.tertiaryLight),
                  ],
                ),
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _well(
                        context,
                        icon: FontAwesomeIcons.codeBranch,
                        leading: remoteUrl != null
                            ? remoteIcon(context, remoteUrl, fallbackProvider: provider, size: textMD)
                            : FaIcon(
                                hasDir ? FontAwesomeIcons.linkSlash : FontAwesomeIcons.codeBranch,
                                size: textMD,
                                color: context.colours.secondaryLight,
                              ),
                        label: remoteLabel,
                        onTap: hasDir ? () => _openRemotes(context) : null,
                        child: _startEllipsis(
                          context,
                          remoteValue,
                          _wellValue(context, muted: remoteUrl == null),
                        ),
                      ),
                    ),
                    SizedBox(width: spaceXXS),
                    _wellBox(
                      context,
                      padding: EdgeInsets.symmetric(horizontal: spaceSM),
                      onTap: _openAuth,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          authenticated
                              ? authMethodIcon(
                                  context,
                                  provider: provider ?? GitProvider.GITHUB,
                                  scopedOauth: scopedOauth,
                                  size: textLG,
                                  badgeColour: context.colours.secondaryDark,
                                )
                              : FaIcon(FontAwesomeIcons.solidCircleXmark, size: textLG, color: context.colours.tertiaryLight),
                          SizedBox(width: spaceXS),
                          Text(
                            context.t.auth.toUpperCase(),
                            style: TextStyle(
                              color: authenticated ? context.colours.primaryLight : context.colours.secondaryLight,
                              fontSize: textSM,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spaceXXS),
              _well(
                context,
                icon: FontAwesomeIcons.solidFolderOpen,
                label: context.t.directory.toUpperCase(),
                child: _startEllipsis(
                  context,
                  hasDir ? widget.formatDirectory(dirPath) : context.t.repoNotFound,
                  _wellValue(context, muted: !hasDir),
                ),
              ),
              SizedBox(height: spaceXXS),
              _well(
                context,
                icon: FontAwesomeIcons.rightLeft,
                label: context.t.syncSettings.toUpperCase(),
                child: Padding(
                  padding: EdgeInsets.only(top: spaceXXXXS),
                  child: _syncLoaded
                      ? Wrap(spacing: spaceXXXS, runSpacing: spaceXXXS, children: _syncPills(context))
                      : SizedBox(height: textSM),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
