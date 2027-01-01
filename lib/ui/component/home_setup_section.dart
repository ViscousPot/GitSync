import 'dart:io';

import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/auth_method_icon.dart';
import 'package:GitSync/ui/component/home_connection_card.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/dialog/add_repository_sheet.dart';
import 'package:GitSync/ui/dialog/repo_auth_flow.dart';
import 'package:GitSync/ui/dialog/remotes_sheet.dart';
import 'package:GitSync/ui/dialog/sync_settings_sheets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

enum _SetupItemState { pending, done, skipped }

class HomeSetupSection extends ConsumerStatefulWidget {
  const HomeSetupSection({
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
  ConsumerState<HomeSetupSection> createState() => _HomeSetupSectionState();
}

class _HomeSetupSectionState extends ConsumerState<HomeSetupSection> with WidgetsBindingObserver {
  bool _loaded = false;
  int _repoIndex = 0;
  AuthProfile? _profile;
  bool _authSkipped = false;
  bool _syncSkipped = false;
  bool _syncEditing = false;
  bool _accessibilityEnabled = false;
  bool _appSyncOpened = false;
  bool _appSyncClosed = false;
  int _appSyncDebounceSeconds = 60;
  Set<String> _apps = {};
  bool _scheduleEnabled = false;
  String _scheduleUnit = 'min';
  int _scheduleRate = 15;
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  bool get _appSyncActive =>
      _accessibilityEnabled && (_appSyncOpened || _appSyncClosed) && (Platform.isIOS || _apps.isNotEmpty);

  bool get _autoSyncActive => _appSyncActive || _scheduleEnabled;

  Future<void> _load() async {
    final token = ++_loadToken;
    final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(repoIndex);
    final profile = await manager.getActiveAuthProfile();
    final authSkipped = await manager.getBool(StorageKey.setman_setupAuthSkipped);
    final syncSkipped = await manager.getBool(StorageKey.setman_setupSyncSkipped);
    final accessibilityEnabled = Platform.isIOS || await AccessibilityServiceHelper.isAccessibilityServiceEnabled();
    final opened = await manager.getBool(StorageKey.setman_syncOnAppOpened);
    final closed = await manager.getBool(StorageKey.setman_syncOnAppClosed);
    final debounce = await manager.getInt(StorageKey.setman_appSyncDebounceSeconds);
    final apps = await manager.getApplicationPackages();
    final schedule = await manager.getString(StorageKey.setman_schedule);
    final parts = schedule.split('|');
    final frequency = parts.isNotEmpty ? parts.first : 'never';
    final parsedRate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final scheduleEnabled = frequency != 'never' && parsedRate > 0;
    final scheduleUnit = ['min', 'hour', 'day', 'week'].contains(frequency) ? frequency : 'min';
    if (!mounted || token != _loadToken) return;
    setState(() {
      _loaded = true;
      _repoIndex = repoIndex;
      _profile = profile;
      _authSkipped = authSkipped;
      _syncSkipped = syncSkipped;
      _accessibilityEnabled = accessibilityEnabled;
      _appSyncOpened = opened;
      _appSyncClosed = closed;
      _appSyncDebounceSeconds = debounce;
      _apps = apps;
      _scheduleEnabled = scheduleEnabled;
      _scheduleUnit = scheduleUnit;
      _scheduleRate = parsedRate > 0 ? parsedRate : 15;
    });
  }

  Future<void> _persistSkipState({required bool authSkipped, required bool syncSkipped}) async {
    final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
    await manager.setBool(StorageKey.setman_setupAuthSkipped, authSkipped);
    await manager.setBool(StorageKey.setman_setupSyncSkipped, syncSkipped);
  }

  Future<void> _skipAuth() async {
    setState(() => _authSkipped = true);
    await _persistSkipState(authSkipped: true, syncSkipped: _syncSkipped);
  }

  Future<void> _revisitAuth() async {
    setState(() => _authSkipped = false);
    await _persistSkipState(authSkipped: false, syncSkipped: _syncSkipped);
  }

  Future<void> _skipSync() async {
    if (_autoSyncActive) {
      setState(() => _syncEditing = false);
      return;
    }
    setState(() => _syncSkipped = true);
    await _persistSkipState(authSkipped: _authSkipped, syncSkipped: true);
  }

  Future<void> _revisitSync() async {
    setState(() => _syncSkipped = false);
    await _persistSkipState(authSkipped: _authSkipped, syncSkipped: false);
  }

  Future<void> _finishSetup() async {
    final authenticated = ref.read(isAuthenticatedProvider).valueOrNull ?? false;
    final authSkipped = _authSkipped || !authenticated;
    final syncSkipped = _autoSyncActive ? _syncSkipped : true;
    setState(() {
      _syncEditing = false;
      _authSkipped = authSkipped;
      _syncSkipped = syncSkipped;
    });
    await _persistSkipState(authSkipped: authSkipped, syncSkipped: syncSkipped);
  }

  Future<void> _openAuth() async {
    final changed = await pickRepoAuth(context, ref);
    if (!changed || !mounted) return;
    setState(() => _authSkipped = false);
    await _persistSkipState(authSkipped: false, syncSkipped: _syncSkipped);
    await widget.onAuthChanged();
    if (mounted) await _load();
  }

  Future<void> _afterRepoChange() async {
    await widget.onReload();
    if (mounted) await _load();
  }

  Future<void> _openSetupClone() async {
    await showAddRepositorySheet(context, setup: true);
    if (mounted) await _afterRepoChange();
  }

  Future<void> _openSetupLocal() async {
    await showAddRepositorySheet(context, setup: true, preferLocal: true);
    if (mounted) await _afterRepoChange();
  }

  Future<void> _changeRepository() async {
    final repoName = await repoManager.getRepoName(await repoManager.getInt(StorageKey.repoman_repoIndex));
    if (!mounted) return;
    await showAddRepositorySheet(context, setup: false, replacing: repoName);
    if (mounted) await _afterRepoChange();
  }

  Future<void> _openRemotes() async {
    final dirPath = ref.read(gitDirPathProvider).valueOrNull?.$2;
    if (dirPath == null) return;
    await showRemotesSheet(context, dirPath: dirPath, onReload: widget.onReload);
    if (mounted) await _load();
  }

  Future<void> _openAppSyncSheet() => showAppSyncSheet(
    context,
    repoIndex: _repoIndex,
    accessibilityEnabled: _accessibilityEnabled,
    opened: _appSyncOpened,
    closed: _appSyncClosed,
    apps: _apps,
    debounceSeconds: _appSyncDebounceSeconds,
    onChanged: _load,
  );

  Future<void> _openScheduledSyncSheet() => showScheduledSyncSheet(
    context,
    repoIndex: _repoIndex,
    enabled: _scheduleEnabled,
    unit: _scheduleUnit,
    rate: _scheduleRate,
    onChanged: _load,
  );

  String _syncSummary(BuildContext context) {
    final parts = <String>[
      if (_appSyncActive) appSyncSummary(context, opened: _appSyncOpened, closed: _appSyncClosed),
      if (_scheduleEnabled) sprintf(context.t.scheduledEvery, [syncIntervalSummary(context, _scheduleUnit, _scheduleRate)]),
    ];
    return parts.isEmpty ? context.t.manualOnly : parts.join(', ');
  }

  Widget _wideButton(
    BuildContext context,
    String label,
    FaIconData icon,
    Color colour,
    Color textColour,
    VoidCallback? onPressed,
  ) => TextButton.icon(
    onPressed: onPressed,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(colour),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceMD)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
    ),
    icon: FaIcon(icon, size: textMD, color: textColour),
    label: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: textColour, fontSize: textMD, fontWeight: FontWeight.bold),
    ),
  );

  Widget _linkButton(BuildContext context, String label, VoidCallback onPressed, {Color? colour}) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(color: colour ?? context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
    ),
  );

  Widget _caption(BuildContext context, String text) => Padding(
    padding: EdgeInsets.only(left: spaceXS, top: spaceXS),
    child: Text(
      text,
      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
    ),
  );

  Widget _authItem(BuildContext context, bool authenticated) {
    if (authenticated) {
      final profile = _profile;
      final provider = profile?.provider ?? ref.watch(gitProviderProvider).valueOrNull ?? GitProvider.GITHUB;
      final scoped = profile?.scopedOauth ?? (ref.watch(githubScopedOauthProvider).valueOrNull ?? false);
      return UiLabeledField(
        label: profile != null ? '${context.t.auth} · ${profile.methodLabel}' : context.t.auth,
        value: profile?.account ?? context.t.statusOn,
        leading: FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.primaryPositive),
        trailing: authMethodIcon(
          context,
          provider: provider,
          scopedOauth: scoped,
          size: textLG,
          color: context.colours.secondaryLight,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: UiLabeledField(
                label: context.t.auth,
                value: context.t.setupNotSignedIn,
                valueColor: context.colours.secondaryLight,
              ),
            ),
            SizedBox(width: spaceXS),
            _wideButton(
              context,
              context.t.auth.toUpperCase(),
              FontAwesomeIcons.key,
              context.colours.tertiaryInfo,
              context.colours.tertiaryDark,
              _openAuth,
            ),
          ],
        ),
        _caption(context, context.t.setupAuthCaption),
      ],
    );
  }

  Widget _repoItem(
    BuildContext context, {
    required bool hasRepo,
    required bool hasRemote,
    required String remoteName,
    required String? remoteUrl,
    required String? dirPath,
    required bool authenticated,
  }) {
    if (!hasRepo) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _wideButton(
                  context,
                  context.t.clone.toUpperCase(),
                  FontAwesomeIcons.cloudArrowDown,
                  context.colours.primaryPositive,
                  context.colours.primaryDark,
                  _openSetupClone,
                ),
              ),
              SizedBox(width: spaceXS),
              Expanded(
                child: _wideButton(
                  context,
                  context.t.setupLocalRepo.toUpperCase(),
                  FontAwesomeIcons.solidFolderOpen,
                  context.colours.secondaryDark,
                  context.colours.primaryLight,
                  _openSetupLocal,
                ),
              ),
            ],
          ),
          _caption(context, authenticated ? context.t.setupRepoCaptionSignedIn : context.t.setupRepoCaptionOffline),
        ],
      );
    }
    if (!hasRemote) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UiLabeledField(
            label: context.t.directory,
            value: widget.formatDirectory(dirPath!),
            ellipsizeStart: true,
            onTap: _changeRepository,
            trailing: FaIcon(FontAwesomeIcons.solidFolderOpen, size: textMD, color: context.colours.secondaryLight),
          ),
          SizedBox(height: spaceXS),
          Container(
            padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXS, bottom: spaceXS),
            decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t.remote.toUpperCase(), style: uiTinyLabelStyle(context)),
                      Text(
                        context.t.setupLocalOnly,
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textMD),
                      ),
                    ],
                  ),
                ),
                UiPill(context.t.setupOptional),
                SizedBox(width: spaceXS),
                _linkButton(context, context.t.setupAddRemote, _openRemotes),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiLabeledField(
          label: remoteName.isNotEmpty ? '${context.t.remote} · $remoteName' : context.t.remote,
          value: remoteUrl ?? context.t.noRemoteConfigured,
          ellipsizeStart: true,
          onTap: _openRemotes,
          trailing: FaIcon(FontAwesomeIcons.caretDown, size: textMD, color: context.colours.secondaryLight),
        ),
        SizedBox(height: spaceXS),
        UiLabeledField(
          label: context.t.directory,
          value: widget.formatDirectory(dirPath!),
          ellipsizeStart: true,
          onTap: _changeRepository,
          trailing: FaIcon(FontAwesomeIcons.solidFolderOpen, size: textMD, color: context.colours.secondaryLight),
        ),
      ],
    );
  }

  Widget _syncItem(BuildContext context) {
    if (_autoSyncActive && !_syncEditing) {
      return Material(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _syncEditing = true),
          child: Padding(
            padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXS, bottom: spaceXS),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _syncSummary(context),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM),
                  ),
                ),
                UiPill(
                  context.t.statusOn,
                  icon: FontAwesomeIcons.check,
                  color: context.colours.secondaryPositive.withAlpha(120),
                  textColor: context.colours.tertiaryPositive,
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiSettingsRow(
          icon: FontAwesomeIcons.mobileScreenButton,
          title: context.t.appSync,
          subtitle: !_accessibilityEnabled
              ? context.t.setupAppSyncSubtitle
              : appSyncSummary(context, opened: _appSyncOpened, closed: _appSyncClosed),
          status: !_accessibilityEnabled ? context.t.statusOff : (_appSyncActive ? context.t.statusOn : context.t.statusOff),
          onTap: _openAppSyncSheet,
        ),
        UiSettingsRow(
          icon: FontAwesomeIcons.clock,
          title: context.t.scheduledSync,
          subtitle: _scheduleEnabled
              ? sprintf(context.t.scheduledEvery, [syncIntervalSummary(context, _scheduleUnit, _scheduleRate)])
              : context.t.setupScheduledSyncSubtitle,
          status: _scheduleEnabled ? syncIntervalShort(_scheduleUnit, _scheduleRate) : context.t.statusOff,
          onTap: _openScheduledSyncSheet,
        ),
        _caption(context, context.t.setupSyncCaption),
      ],
    );
  }

  Widget _item(
    BuildContext context, {
    required String title,
    required bool required,
    required _SetupItemState state,
    required Widget child,
    bool locked = false,
    VoidCallback? onSkip,
    String? skippedLabel,
    VoidCallback? onRevisit,
    String? revisitLabel,
  }) {
    final done = state == _SetupItemState.done;
    final skipped = state == _SetupItemState.skipped;
    final pending = state == _SetupItemState.pending;
    return Padding(
      padding: EdgeInsets.only(bottom: spaceSM),
      child: AnimatedOpacity(
        duration: animFast,
        opacity: locked ? 0.4 : 1,
        child: IgnorePointer(
          ignoring: locked,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(left: spaceXS, bottom: spaceXXS),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done ? context.colours.tertiaryPositive : (skipped ? context.colours.tertiaryDark : Colors.transparent),
                        shape: BoxShape.circle,
                        border: pending
                            ? Border.all(color: required ? context.colours.tertiaryWarning : context.colours.secondaryLight, width: 1.5)
                            : null,
                      ),
                      child: done
                          ? FaIcon(FontAwesomeIcons.check, size: textSM, color: context.colours.primaryDark)
                          : (skipped ? FaIcon(FontAwesomeIcons.minus, size: textSM, color: context.colours.secondaryLight) : null),
                    ),
                    SizedBox(width: spaceXS),
                    Text(
                      title.toUpperCase(),
                      style: TextStyle(
                        color: pending ? context.colours.primaryLight : context.colours.secondaryLight,
                        fontSize: textXS,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(width: spaceXS),
                    if (pending)
                      required
                          ? UiPill(context.t.setupRequired, color: context.colours.secondaryWarning, textColor: context.colours.primaryDark)
                          : UiPill(context.t.setupOptional),
                    Spacer(),
                    if (pending && onSkip != null && !locked)
                      _linkButton(context, context.t.setupNotNow, onSkip, colour: context.colours.secondaryLight),
                  ],
                ),
              ),
              AnimatedSize(
                duration: animFast,
                alignment: Alignment.topCenter,
                child: skipped
                    ? Container(
                        padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXS, bottom: spaceXS),
                        decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                skippedLabel ?? '',
                                style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                              ),
                            ),
                            if (onRevisit != null) _linkButton(context, revisitLabel ?? '', onRevisit),
                          ],
                        ),
                      )
                    : child,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _setupSection(
    BuildContext context, {
    required bool hasRepo,
    required bool hasRemote,
    required String remoteName,
    required String? remoteUrl,
    required String? dirPath,
    required bool authenticated,
  }) {
    final repoPending = !hasRepo;
    final authPending = !authenticated && !_authSkipped;
    final syncPending = (!_autoSyncActive && !_syncSkipped) || (_autoSyncActive && _syncEditing);
    final optionalLeft = (authPending ? 1 : 0) + (syncPending ? 1 : 0);
    final authState = authenticated
        ? _SetupItemState.done
        : (_authSkipped ? _SetupItemState.skipped : _SetupItemState.pending);
    final syncState = _autoSyncActive && !_syncEditing
        ? _SetupItemState.done
        : ((!_autoSyncActive && _syncSkipped) ? _SetupItemState.skipped : _SetupItemState.pending);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(left: spaceXS, bottom: spaceSM),
          child: Row(
            children: [
              Text(
                context.t.setupFinishTitle.toUpperCase(),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w900),
              ),
              SizedBox(width: spaceXS),
              if (repoPending) ...[
                UiPill(
                  sprintf(context.t.setupRequiredCount, ['1']),
                  color: context.colours.secondaryWarning,
                  textColor: context.colours.primaryDark,
                ),
                SizedBox(width: spaceXXXS),
              ],
              if (optionalLeft > 0) UiPill(sprintf(context.t.setupOptionalCount, ['$optionalLeft'])),
              Spacer(),
              if (!repoPending)
                _linkButton(context, context.t.setupHide, _finishSetup, colour: context.colours.secondaryLight),
            ],
          ),
        ),
        _item(
          context,
          title: context.t.setupSignIn,
          required: false,
          state: authState,
          onSkip: _skipAuth,
          skippedLabel: context.t.setupUsingOffline,
          onRevisit: _revisitAuth,
          revisitLabel: context.t.setupSignIn,
          child: _authItem(context, authenticated),
        ),
        KeyedSubtree(
          key: const ValueKey('home-repository-setup'),
          child: _item(
            context,
            title: context.t.repositoryCard,
            required: true,
            state: repoPending ? _SetupItemState.pending : _SetupItemState.done,
            child: _repoItem(
              context,
              hasRepo: hasRepo,
              hasRemote: hasRemote,
              remoteName: remoteName,
              remoteUrl: remoteUrl,
              dirPath: dirPath,
              authenticated: authenticated,
            ),
          ),
        ),
        _item(
          context,
          title: context.t.setupAutoSync,
          required: false,
          state: syncState,
          locked: repoPending,
          onSkip: _skipSync,
          skippedLabel: context.t.setupManualSyncOnly,
          onRevisit: _revisitSync,
          revisitLabel: context.t.setupSetUp,
          child: _syncItem(context),
        ),
        SizedBox(height: spaceSM),
        _wideButton(
          context,
          context.t.done.toUpperCase(),
          FontAwesomeIcons.check,
          repoPending ? context.colours.tertiaryDark : context.colours.primaryPositive,
          repoPending ? context.colours.tertiaryLight : context.colours.primaryDark,
          repoPending ? null : _finishSetup,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<int>>(repoIndexProvider, (_, __) => _load());
    ref.listen<AsyncValue<bool>>(isAuthenticatedProvider, (_, __) => _load());
    final gitDirPathAsync = ref.watch(gitDirPathProvider);
    final remoteUrlAsync = ref.watch(remoteUrlLinkProvider);
    final remoteNameAsync = ref.watch(remoteNameProvider);
    final remotesAsync = ref.watch(listRemotesProvider);
    final authAsync = ref.watch(isAuthenticatedProvider);
    if (!_loaded ||
        (!gitDirPathAsync.hasValue && gitDirPathAsync.isLoading) ||
        (!remoteUrlAsync.hasValue && remoteUrlAsync.isLoading) ||
        (!remoteNameAsync.hasValue && remoteNameAsync.isLoading) ||
        (!remotesAsync.hasValue && remotesAsync.isLoading) ||
        (!authAsync.hasValue && authAsync.isLoading)) {
      return const HomeRepositoryCardSkeleton();
    }
    final gitDirPath = gitDirPathAsync.valueOrNull;
    final remoteUrlLink = remoteUrlAsync.valueOrNull;
    final remoteName = remoteNameAsync.valueOrNull ?? '';
    final remotes = remotesAsync.valueOrNull ?? const <String>[];
    final authenticated = authAsync.valueOrNull ?? false;
    final dirPath = gitDirPath?.$2;
    final hasRepo = dirPath != null;
    final hasRemote = remotes.isNotEmpty || (remoteUrlLink?.$1 ?? '').isNotEmpty;
    final authPending = !authenticated && !_authSkipped;
    final syncPending = (!_autoSyncActive && !_syncSkipped) || (_autoSyncActive && _syncEditing);
    if (hasRepo && !authPending && !syncPending) {
      return HomeConnectionCard(
        onEdit: widget.onEdit,
        onReload: widget.onReload,
        onAuthChanged: widget.onAuthChanged,
        formatDirectory: widget.formatDirectory,
      );
    }
    return _setupSection(
      context,
      hasRepo: hasRepo,
      hasRemote: hasRemote,
      remoteName: remoteName,
      remoteUrl: remoteUrlLink?.$1,
      dirPath: dirPath,
      authenticated: authenticated,
    );
  }
}
