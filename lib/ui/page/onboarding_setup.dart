import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/auth_method_icon.dart';
import 'package:GitSync/ui/component/scheduled_sync_settings.dart' show registerScheduledSync;
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/add_repository_sheet.dart';
import 'package:GitSync/ui/dialog/auth_sheet.dart';
import 'package:GitSync/ui/dialog/backup_restore_sheets.dart';
import 'package:GitSync/ui/dialog/prominent_disclosure.dart' as ProminentDisclosureDialog;
import 'package:GitSync/ui/dialog/sync_settings_sheets.dart';
import 'package:GitSync/ui/page/unlock_premium.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:sprintf/sprintf.dart';

enum _OnboardingStep { legacy, why, host, author, pick, firstWin, mode, keepUp, headsUp, ready, restoreAuth, restoreSync }

enum _OnboardingHost { provider, ownServer, device }

enum _OnboardingSheet { allFiles, appPicker, accessibility, shortcuts }

Widget _authMethodIcon(BuildContext context, String method, {double size = textLG, Color? badgeColour}) {
  final lower = method.toLowerCase();
  if (lower.contains('gitlab')) return authMethodIcon(context, provider: GitProvider.GITLAB, size: size);
  if (lower.contains('gitea')) return authMethodIcon(context, provider: GitProvider.GITEA, size: size);
  if (lower.contains('codeberg')) return authMethodIcon(context, provider: GitProvider.CODEBERG, size: size);
  if (lower.contains('github app')) {
    return authMethodIcon(context, provider: GitProvider.GITHUB, scopedOauth: true, size: size, badgeColour: badgeColour);
  }
  if (lower.contains('github')) return authMethodIcon(context, provider: GitProvider.GITHUB, size: size);
  if (lower.contains('https')) return authMethodIcon(context, provider: GitProvider.HTTPS, size: size);
  if (lower.contains('ssh')) return authMethodIcon(context, provider: GitProvider.SSH, size: size);
  return FaIcon(FontAwesomeIcons.key, size: size, color: context.colours.primaryLight);
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.clientModeEnabled, required this.onChanged});

  final bool clientModeEnabled;
  final ValueChanged<bool> onChanged;

  Widget _portraitSegment(
    BuildContext context, {
    required String title,
    required String description,
    required FaIconData icon,
    required bool selected,
    required VoidCallback onPressed,
    required BorderRadius borderRadius,
    bool iconAtEnd = false,
  }) => TextButton.icon(
    onPressed: onPressed,
    iconAlignment: iconAtEnd ? IconAlignment.end : IconAlignment.start,
    style: ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 44)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceMD)),
      backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryInfo : context.colours.tertiaryDark),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: selected ? BorderSide.none : BorderSide(width: 3, color: context.colours.tertiaryInfo),
        ),
      ),
    ),
    icon: FaIcon(icon, color: selected ? context.colours.primaryDark : context.colours.primaryLight, size: textMD),
    label: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? context.colours.primaryDark : context.colours.primaryLight,
              fontSize: textMD,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spaceXXXXS),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? context.colours.primaryDark : context.colours.primaryLight,
              fontSize: textXS,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _landscapeSegment(
    BuildContext context, {
    required String title,
    required String description,
    required FaIconData icon,
    required bool selected,
    required VoidCallback onPressed,
    required BorderRadius borderRadius,
    bool iconAtEnd = false,
  }) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? context.colours.primaryDark : context.colours.primaryLight,
            fontSize: textMD,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: spaceXXXXS),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? context.colours.primaryDark : context.colours.primaryLight,
            fontSize: textXS,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
    final iconWidget = FaIcon(icon, color: selected ? context.colours.primaryDark : context.colours.primaryLight, size: textLG);
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, 44)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceMD)),
        backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryInfo : context.colours.tertiaryDark),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: selected ? BorderSide.none : BorderSide(width: 3, color: context.colours.tertiaryInfo),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!iconAtEnd) ...[iconWidget, SizedBox(width: spaceLG + spaceXS), Flexible(child: content)],
          if (iconAtEnd) ...[Flexible(child: content), SizedBox(width: spaceLG + spaceXS), iconWidget],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    Widget segment({required bool client, required VoidCallback onPressed, required BorderRadius borderRadius, required bool iconAtEnd}) {
      final title = client ? context.t.clientMode : context.t.syncMode;
      final description = client ? context.t.clientModeDescription : context.t.syncModeDescription;
      final icon = client ? FontAwesomeIcons.codeCompare : FontAwesomeIcons.arrowsRotate;
      final selected = client ? clientModeEnabled : !clientModeEnabled;
      return landscape
          ? _landscapeSegment(
              context,
              title: title,
              description: description,
              icon: icon,
              selected: selected,
              onPressed: onPressed,
              borderRadius: borderRadius,
              iconAtEnd: iconAtEnd,
            )
          : _portraitSegment(
              context,
              title: title,
              description: description,
              icon: icon,
              selected: selected,
              onPressed: onPressed,
              borderRadius: borderRadius,
              iconAtEnd: iconAtEnd,
            );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: segment(
              client: false,
              onPressed: () => onChanged(false),
              borderRadius: BorderRadius.only(topLeft: cornerRadiusMD, bottomLeft: cornerRadiusMD),
              iconAtEnd: false,
            ),
          ),
          Expanded(
            child: segment(
              client: true,
              onPressed: () => onChanged(true),
              borderRadius: BorderRadius.only(topRight: cornerRadiusMD, bottomRight: cornerRadiusMD),
              iconAtEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _RestoredRepo {
  const _RestoredRepo(
    this.name,
    this.authMethod,
    this.authAccount, {
    this.appSyncApps = const {},
    this.scheduleUnit,
    this.scheduleRate,
    this.quickSync = const {},
  });

  final String name;
  final String authMethod;
  final String authAccount;
  final Set<String> appSyncApps;
  final String? scheduleUnit;
  final int? scheduleRate;
  final Set<String> quickSync;

  String get authKey => '$authMethod · $authAccount';
  bool get hasAppSync => appSyncApps.isNotEmpty;
  bool get hasScheduledSync => scheduleUnit != null && scheduleRate != null;
  bool get hasQuickSync => quickSync.isNotEmpty;
  bool get hasAutomation => hasAppSync || hasScheduledSync || hasQuickSync;
}

class OnboardingSetup extends ConsumerStatefulWidget {
  const OnboardingSetup({super.key, this.legacy = false});

  final bool legacy;

  @override
  ConsumerState<OnboardingSetup> createState() => _OnboardingSetupState();
}

class _OnboardingSetupState extends ConsumerState<OnboardingSetup> with SingleTickerProviderStateMixin {
  static const _foundUsOptions = <(String, FaIconData)>[
    ('reddit', FontAwesomeIcons.redditAlien),
    ('youtube', FontAwesomeIcons.youtube),
    ('search', FontAwesomeIcons.magnifyingGlass),
    ('app_store', FontAwesomeIcons.store),
    ('friend', FontAwesomeIcons.userGroup),
    ('other', FontAwesomeIcons.ellipsis),
  ];

  late _OnboardingStep _step = widget.legacy ? _OnboardingStep.legacy : _OnboardingStep.why;
  bool _fastLane = false;
  bool _restored = false;
  _OnboardingHost _host = _OnboardingHost.provider;
  bool _fromFolder = false;
  _OnboardingSheet? _sheet;
  final Set<String> _selectedApps = {};
  final Map<String, String> _appLabels = {};
  bool _accessibilityAllowed = Platform.isIOS;
  final Set<String> _syncChoices = {'app', 'scheduled', 'manual'};
  bool _clientMode = false;
  bool _notifications = true;
  String? _foundUs;
  String _provider = 'GitHub';
  String _repoName = 'repository';
  String _repoOwner = '';
  String _remoteHost = 'git.example.com';
  String _scheduleUnit = 'min';
  int _scheduleRate = 15;
  Set<String> _quickSyncSelected = {'tileSync', 'widgetSync'};
  List<_RestoredRepo> _restoredRepos = [];
  final _history = <_OnboardingStep>[];
  final _authorNameController = TextEditingController();
  final _authorEmailController = TextEditingController();
  final Set<String> _restoredAuthsDone = {};
  final Set<String> _restoredSyncDone = {};
  late final AnimationController _intro;
  final _lines = <_OnboardingLinesState>{};
  bool _leaving = false;
  int _repoFileCount = 0;
  int _repoCommitCount = 0;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..forward();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    try {
      final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
      final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
      final manager = await SettingsManager.scoped(index);
      final name = index >= 0 && index < names.length ? names[index] : await repoManager.getRepoName(index);
      final authorName = await manager.getAuthorName();
      final authorEmail = await manager.getAuthorEmail();
      final clientMode = await manager.getClientModeEnabled();
      final opened = await manager.getBool(StorageKey.setman_syncOnAppOpened);
      final closed = await manager.getBool(StorageKey.setman_syncOnAppClosed);
      final packages = await manager.getApplicationPackages();
      final schedule = await manager.getString(StorageKey.setman_schedule);
      final parts = schedule.split('|');
      final frequency = parts.isNotEmpty ? parts.first : 'never';
      final rate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      final scheduleOn = frequency != 'never' && rate > 0;
      final unit = ['min', 'hour', 'day', 'week'].contains(frequency) ? frequency : 'min';
      final quick = await loadQuickSyncSelection(index);
      final remote = await GitManager.getRemoteUrlLink(repoIndex: index);
      final labels = <String, String>{};
      for (final package in packages) {
        try {
          labels[package] = await AccessibilityServiceHelper.getApplicationLabel(package);
        } catch (_) {
          labels[package] = package;
        }
      }
      if (!mounted) return;
      setState(() {
        _repoName = name;
        _clientMode = clientMode;
        if (authorName.isNotEmpty) _authorNameController.text = authorName;
        if (authorEmail.isNotEmpty) _authorEmailController.text = authorEmail;
        _selectedApps
          ..clear()
          ..addAll(packages);
        _appLabels
          ..clear()
          ..addAll(labels);
        if (packages.isNotEmpty || opened || closed) {
          _syncChoices.add('app');
        }
        if (scheduleOn) {
          _syncChoices.add('scheduled');
          _scheduleUnit = unit;
          _scheduleRate = rate;
        }
        if (quick.isNotEmpty) _quickSyncSelected = quick.map((option) => option.name).toSet();
        if (remote != null) {
          _repoOwner = _ownerFromUrl(remote.$1);
          final uri = Uri.tryParse(remote.$1);
          if (uri != null && uri.host.isNotEmpty) {
            _remoteHost = uri.host;
            _provider = switch (uri.host.toLowerCase()) {
              'github.com' => 'GitHub',
              'gitlab.com' => 'GitLab',
              'codeberg.org' => 'Codeberg',
              'gitea.com' => 'Gitea',
              _ => _provider,
            };
          }
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _authorNameController.dispose();
    _authorEmailController.dispose();
    _intro.dispose();
    super.dispose();
  }

  List<_OnboardingStep> get _progressSteps => _restored
      ? [_OnboardingStep.restoreAuth, _OnboardingStep.restoreSync]
      : [
          _OnboardingStep.host,
          if (_host != _OnboardingHost.provider) _OnboardingStep.author,
          _OnboardingStep.pick,
          _OnboardingStep.firstWin,
          _OnboardingStep.mode,
          _OnboardingStep.keepUp,
          _OnboardingStep.headsUp,
          _OnboardingStep.ready,
        ];

  String _restoredAuthKey(String method, String account) => '$method · $account';

  List<({String method, String account, List<String> repos})> get _restoredAuthGroups {
    final grouped = <String, ({String method, String account, List<String> repos})>{};
    for (final repo in _restoredRepos) {
      if (repo.authMethod.isEmpty) continue;
      final key = repo.authKey;
      final existing = grouped[key];
      if (existing == null) {
        grouped[key] = (method: repo.authMethod, account: repo.authAccount, repos: [repo.name]);
      } else {
        existing.repos.add(repo.name);
      }
    }
    return grouped.values.toList();
  }

  bool get _restoredNeedsAlerts => _restoredRepos.any((repo) => repo.hasAppSync || repo.hasScheduledSync);

  int get _restoredSyncTotal {
    var count = 0;
    for (final repo in _restoredRepos) {
      if (repo.hasAppSync) count++;
      if (repo.hasScheduledSync) count++;
      if (repo.hasQuickSync) count++;
    }
    if (_restoredNeedsAlerts) count++;
    return count;
  }

  String _joinAppNames(Iterable<String> apps) {
    final list = apps.toList();
    if (list.isEmpty) return 'Obsidian';
    if (list.length == 1) return list.first;
    if (list.length == 2) return sprintf(context.t.onboardingAppsOr, [list[0], list[1]]);
    return sprintf(context.t.onboardingAppsOr, [list.sublist(0, list.length - 1).join(', '), list.last]);
  }

  String get _appLabel => _joinAppNames(_selectedApps.map((app) => _appLabels[app] ?? app));

  String get _hostLabel => switch (_host) {
    _OnboardingHost.provider => _provider,
    _OnboardingHost.ownServer => _remoteHost,
    _OnboardingHost.device => context.t.onboardingHostDeviceOnly,
  };

  String get _scheduleSummary => sprintf(context.t.scheduledEvery, [syncIntervalSummary(context, _scheduleUnit, _scheduleRate)]);

  String get _quickSyncSummary {
    if (_quickSyncSelected.isEmpty) return context.t.onboardingOn;
    final parts = <String>[];
    if (_quickSyncSelected.any((id) => id.startsWith('tile'))) parts.add(context.t.onboardingTile);
    if (_quickSyncSelected.any((id) => id.startsWith('widget'))) parts.add(context.t.onboardingWidget);
    if (_quickSyncSelected.any((id) => id.startsWith('shortcut'))) parts.add(context.t.onboardingShortcut);
    return parts.isEmpty ? context.t.onboardingOn : parts.join(' · ');
  }

  String get _repoTarget {
    final target = _host == _OnboardingHost.provider
        ? sprintf(context.t.onboardingRepoTargetProvider, [_provider, _repoOwner.isEmpty ? _repoName : '$_repoOwner/$_repoName'])
        : sprintf(context.t.onboardingRepoTargetHost, [_hostLabel, _repoName]);
    if (_fromFolder) {
      return _host == _OnboardingHost.device
          ? sprintf(context.t.onboardingDocumentsPath, [_repoName])
          : sprintf(context.t.onboardingRepoFolderTarget, [_repoName, target]);
    }
    return sprintf(context.t.onboardingRepoDocumentsTarget, [target, _repoName]);
  }

  String get _syncSummary {
    final parts = <String>[
      if (_syncChoices.contains('app'))
        _selectedApps.length > 1
            ? context.t.onboardingSyncWhenAppsOpenClose
            : sprintf(context.t.onboardingSyncWhenAppCloses, [_appLabel]),
      if (_syncChoices.contains('scheduled'))
        Platform.isIOS
            ? context.t.onboardingInTheBackground
            : sprintf(context.t.onboardingSyncEveryShort, [syncIntervalShort(_scheduleUnit, _scheduleRate)]),
      if (_syncChoices.contains('manual')) context.t.onboardingWhenYouTap,
    ];
    if (parts.isEmpty) return context.t.onboardingOnlyWhenYouSyncManually;
    final text = parts.join(' + ');
    return sprintf(context.t.onboardingSyncsSummary, [text]);
  }

  String get _firstSyncMode {
    if (_fastLane) return 'none';
    if (_syncChoices.contains('app')) return 'app';
    if (_syncChoices.contains('scheduled')) return 'scheduled';
    return 'manual';
  }

  Future<bool> _leave() async {
    if (_leaving) return false;
    _leaving = true;
    await Future.wait([for (final lines in _lines.toList()) lines.exit()]);
    _leaving = false;
    return mounted;
  }

  Future<bool> _go(_OnboardingStep step) async {
    if (!await _leave()) return false;
    setState(() {
      _history.add(_step);
      _step = step;
      _sheet = null;
      if (step == _OnboardingStep.why) _intro.forward(from: 0);
    });
    return true;
  }

  Future<void> _back() async {
    if (_sheet != null) {
      setState(() => _sheet = null);
      return;
    }
    if (_history.isEmpty || !await _leave()) return;
    setState(() => _step = _history.removeLast());
  }

  void _next() {
    const steps = [
      _OnboardingStep.host,
      _OnboardingStep.pick,
      _OnboardingStep.firstWin,
      _OnboardingStep.mode,
      _OnboardingStep.keepUp,
      _OnboardingStep.headsUp,
      _OnboardingStep.ready,
    ];
    final index = steps.indexOf(_step);
    _go(index >= 0 && index + 1 < steps.length ? steps[index + 1] : _OnboardingStep.ready);
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));

  String _ownerFromUrl(String url) {
    var value = url.trim();
    final scp = RegExp(r'^[^@]+@[^:]+:(.+)$').firstMatch(value);
    if (scp != null) {
      value = scp.group(1)!;
    } else {
      final uri = Uri.tryParse(value);
      if (uri != null && uri.path.isNotEmpty) value = uri.path;
    }
    value = value.replaceAll(RegExp(r'^\.git$'), '').replaceAll(RegExp(r'\.git$'), '');
    final parts = value.split('/').where((part) => part.isNotEmpty).toList();
    return parts.length > 1 ? parts[parts.length - 2] : '';
  }

  String _quickSyncLabel(BuildContext context, String id) => switch (id) {
    'tileSync' => context.t.onboardingQuickSyncTileSync,
    'tileManual' => context.t.onboardingQuickSyncManualTile,
    'shortcutSync' => context.t.onboardingQuickSyncShortcutSync,
    'shortcutManual' => context.t.onboardingQuickSyncManualShortcut,
    'widgetSync' => context.t.onboardingQuickSyncWidgetSync,
    'widgetManual' => context.t.onboardingQuickSyncManualWidget,
    _ => id,
  };

  String _authMethodLabel(AuthProfile? profile) {
    if (profile == null) return '';
    return switch (profile.provider) {
      GitProvider.GITHUB => profile.scopedOauth ? context.t.onboardingAuthGithubApp : context.t.onboardingAuthGithubOAuth,
      GitProvider.GITLAB => context.t.onboardingAuthGitlabOAuth,
      GitProvider.GITEA => context.t.onboardingAuthGiteaOAuth,
      GitProvider.CODEBERG => context.t.onboardingAuthCodebergOAuth,
      GitProvider.HTTPS => context.t.onboardingAuthHttps,
      GitProvider.SSH => context.t.onboardingAuthSshKey,
    };
  }

  GitProvider _providerFromMethod(String method) {
    final lower = method.toLowerCase();
    if (lower.contains('gitlab')) return GitProvider.GITLAB;
    if (lower.contains('gitea')) return GitProvider.GITEA;
    if (lower.contains('codeberg')) return GitProvider.CODEBERG;
    if (lower.contains('ssh')) return GitProvider.SSH;
    if (lower.contains('https')) return GitProvider.HTTPS;
    return GitProvider.GITHUB;
  }

  bool _authProvidesAuthor(AuthProfile profile) => profile.provider.isOAuthProvider;

  Future<void> _startFast() async {
    if (_step == _OnboardingStep.legacy) {
      try {
        await AccessibilityServiceHelper.deleteLegacySettings();
      } catch (_) {}
    }
    _fastLane = true;
    _restored = false;
    _go(_OnboardingStep.host);
  }

  Future<void> _startRestore() async {
    final restored = await showRestoreSheet(context);
    if (restored != true || !mounted) return;
    await uiSettingsManager.reinit();
    try {
      await ref.read(authProfilesProvider.notifier).refreshProfiles();
    } catch (_) {}
    final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
    final repos = <_RestoredRepo>[];
    for (var i = 0; i < names.length; i++) {
      final manager = SettingsManager.forRepoName(names[i]);
      final profile = await manager.getActiveAuthProfile();
      final opened = await manager.getBool(StorageKey.setman_syncOnAppOpened);
      final closed = await manager.getBool(StorageKey.setman_syncOnAppClosed);
      final packages = await manager.getApplicationPackages();
      final schedule = await manager.getString(StorageKey.setman_schedule);
      final parts = schedule.split('|');
      final frequency = parts.isNotEmpty ? parts.first : 'never';
      final rate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      final scheduleOn = frequency != 'never' && rate > 0;
      final quick = await loadQuickSyncSelection(i);
      repos.add(
        _RestoredRepo(
          names[i],
          _authMethodLabel(profile),
          profile?.account ?? '',
          appSyncApps: (opened || closed) && packages.isNotEmpty ? packages : const {},
          scheduleUnit: scheduleOn ? frequency : null,
          scheduleRate: scheduleOn ? rate : null,
          quickSync: quick.map((option) => option.name).toSet(),
        ),
      );
    }
    if (!mounted) return;
    setState(() {
      _restored = true;
      _fastLane = true;
      _restoredRepos = repos;
      _history.clear();
      _step = _OnboardingStep.restoreAuth;
      _sheet = null;
      _restoredAuthsDone.clear();
      _restoredSyncDone.clear();
      _selectedApps
        ..clear()
        ..addAll({for (final repo in _restoredRepos) ...repo.appSyncApps});
      _syncChoices
        ..clear()
        ..addAll({'app', 'scheduled', 'manual'});
      _notifications = false;
    });
  }

  Future<void> _reconnectRestoredAuth(({String method, String account, List<String> repos}) group) async {
    final result = await showAuthSheet(
      context,
      initialProvider: _providerFromMethod(group.method),
      title: context.t.onboardingSignInAgain,
      subtitle: sprintf(context.t.onboardingAuthProfileSubtitle, [group.method, group.account]),
    );
    if (result == null || !mounted) return;
    final stored = await ref.read(authProfilesProvider.notifier).addOrReuse(result);
    final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
    for (final repoName in group.repos) {
      final index = names.indexOf(repoName);
      if (index < 0) continue;
      await ref
          .read(authProfilesProvider.notifier)
          .assignToCurrentRepo(stored, allRemotes: true, remoteNames: const [], activeRemote: 'origin', repoIndex: index);
    }
    if (!mounted) return;
    setState(() => _restoredAuthsDone.add(_restoredAuthKey(group.method, group.account)));
    final count = group.repos.length;
    _toast(sprintf(count == 1 ? context.t.onboardingSignedInAgainOne : context.t.onboardingSignedInAgainMany, [count]));
  }

  Future<bool> _showRestorePermissionSheet({
    required FaIconData icon,
    required String title,
    required String body,
    String? fineprint,
    required String allow,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: uiSheetMaxWidth(context)),
      builder: (ctx) => _permissionSheet(
        ctx,
        icon: icon,
        title: title,
        body: body,
        fineprint: fineprint,
        allow: allow,
        onAllow: () => Navigator.of(ctx).pop(true),
        onLater: () => Navigator.of(ctx).pop(false),
      ),
    );
    return result == true;
  }

  Future<void> _restoreAppSync(_RestoredRepo repo) async {
    final appLabel = _joinAppNames(repo.appSyncApps);
    final allowed = await _showRestorePermissionSheet(
      icon: FontAwesomeIcons.universalAccess,
      title: repo.appSyncApps.length > 1
          ? sprintf(context.t.onboardingLetNoticeApps, [appLabel])
          : sprintf(context.t.onboardingLetNoticeAppOpens, [appLabel]),
      body: repo.appSyncApps.length > 1
          ? context.t.onboardingAndroidNeedsAccessibilityTurnedOnForGitSyncTo
          : sprintf(context.t.onboardingAccessibilityApp, [appLabel]),
      fineprint: context.t.onboardingGitSyncOnlyChecksWhichAppIsOpenIt,
      allow: context.t.onboardingTurnOnInSettings,
    );
    if (!allowed || !mounted) return;
    if (!Platform.isIOS) {
      await ProminentDisclosureDialog.showDialog(context, () async {
        await AccessibilityServiceHelper.openAccessibilitySettings();
      });
    }
    if (!mounted) return;
    setState(() => _restoredSyncDone.add('${repo.name}|app'));
    _toast(sprintf(context.t.onboardingAppSyncRestored, [repo.name]));
  }

  Future<void> _restoreScheduledSync(_RestoredRepo repo) async {
    final interval = syncIntervalSummary(context, repo.scheduleUnit!, repo.scheduleRate!);
    final allowed = await _showRestorePermissionSheet(
      icon: FontAwesomeIcons.clock,
      title: context.t.onboardingRestoreScheduledSync,
      body: sprintf(context.t.onboardingRestoreScheduledBody, [sprintf(context.t.scheduledEvery, [interval]), repo.name]),
      fineprint: sprintf(context.t.onboardingRestoreScheduledFineprint, [repo.name]),
      allow: context.t.onboardingAllowBackgroundSync,
    );
    if (!allowed || !mounted) return;
    if (Platform.isAndroid) {
      final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
      final index = names.indexOf(repo.name);
      if (index >= 0) {
        try {
          await registerScheduledSync(index, '${repo.scheduleUnit}|${repo.scheduleRate}');
        } catch (_) {}
      }
    }
    if (!mounted) return;
    setState(() => _restoredSyncDone.add('${repo.name}|scheduled'));
    _toast(sprintf(context.t.onboardingScheduledRestoredToast, [interval, repo.name]));
  }

  Future<void> _restoreQuickSync(_RestoredRepo repo) async {
    final labels = repo.quickSync.map((id) => _quickSyncLabel(context, id)).join(', ');
    final done = await _showRestorePermissionSheet(
      icon: FontAwesomeIcons.tableCellsLarge,
      title: context.t.onboardingAddQuickSyncShortcuts,
      body: sprintf(context.t.onboardingQuickRestoreBody, [labels.toLowerCase(), repo.name]),
      fineprint: sprintf(context.t.onboardingQuickRestoreFineprint, [repo.name]),
      allow: context.t.onboardingIVeAddedThem,
    );
    if (!done || !mounted) return;
    setState(() => _restoredSyncDone.add('${repo.name}|quick'));
    _toast(sprintf(context.t.onboardingQuickRestoredToast, [repo.name]));
  }

  Future<void> _restoreAlerts() async {
    final allowed = await _showRestorePermissionSheet(
      icon: FontAwesomeIcons.solidBell,
      title: context.t.onboardingTurnOnSyncAlerts,
      body: context.t.onboardingGitSyncOnlyNotifiesYouWhenSyncNeedsYou,
      fineprint: context.t.onboardingNoNoiseForNormalSyncsYouCanChange,
      allow: context.t.onboardingAllowNotifications,
    );
    if (!allowed || !mounted) return;
    final granted = await Permission.notification.request().isGranted;
    if (granted) {
      await uiSettingsManager.setBool(StorageKey.setman_syncMessageEnabled, true);
    }
    if (!mounted) return;
    setState(() {
      _notifications = granted;
      _restoredSyncDone.add('alerts');
    });
    _toast(granted ? context.t.onboardingSyncAlertsTurnedOn : context.t.onboardingNotificationsNotGranted);
  }

  Future<void> _loadRepoReady() async {
    final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
    final manager = await SettingsManager.scoped(index);
    final name = index >= 0 && index < names.length ? names[index] : await repoManager.getRepoName(index);
    final remote = await GitManager.getRemoteUrlLink(repoIndex: index);
    final directory = (await manager.getGitDirPath())?.$2;
    var owner = '';
    var host = '';
    var provider = _provider;
    if (remote != null) {
      owner = _ownerFromUrl(remote.$1);
      final uri = Uri.tryParse(remote.$1);
      if (uri != null && uri.host.isNotEmpty) {
        host = uri.host;
        provider = switch (host.toLowerCase()) {
          'github.com' => 'GitHub',
          'gitlab.com' => 'GitLab',
          'codeberg.org' => 'Codeberg',
          'gitea.com' => 'Gitea',
          _ => provider,
        };
      }
    }
    var files = 0;
    if (directory != null) {
      try {
        await for (final entity in Directory(directory).list(recursive: true, followLinks: false)) {
          if (entity is File && !entity.path.contains('${Platform.pathSeparator}.git${Platform.pathSeparator}')) files++;
          if (files >= 100000) break;
        }
      } catch (_) {}
    }
    var commits = 0;
    try {
      commits = (await manager.getStringList(StorageKey.setman_recentCommits)).length;
    } catch (_) {}
    if (!mounted || !await _leave()) return;
    setState(() {
      _repoName = name;
      _repoOwner = owner;
      if (host.isNotEmpty) _remoteHost = host;
      _provider = provider;
      _fromFolder = remote == null;
      _repoFileCount = files;
      _repoCommitCount = commits;
      _step = _OnboardingStep.firstWin;
      _sheet = null;
    });
  }

  Future<void> _openCloneSetup({bool preferLocal = false}) async {
    final completed = await showAddRepositorySheet(context, setup: true, preferLocal: preferLocal);
    if (!mounted || completed != true) return;
    await _loadRepoReady();
  }

  Future<void> _storeAndAssignProfile(AuthProfile profile) async {
    final stored = await ref.read(authProfilesProvider.notifier).addOrReuse(profile);
    final manager = await SettingsManager.scoped(await repoManager.getInt(StorageKey.repoman_repoIndex));
    final remote = await manager.getRemote();
    final remoteNames = await manager.getStringList(StorageKey.setman_remotes);
    await ref
        .read(authProfilesProvider.notifier)
        .assignToCurrentRepo(
          stored,
          allRemotes: true,
          remoteNames: remoteNames,
          activeRemote: remote.isEmpty ? 'origin' : remote,
        );
    if (stored.username.isNotEmpty && (await manager.getAuthorName()).isEmpty) {
      await manager.setStringNullable(StorageKey.setman_authorName, stored.username);
    }
    if (stored.email.isNotEmpty && (await manager.getAuthorEmail()).isEmpty) {
      await manager.setStringNullable(StorageKey.setman_authorEmail, stored.email);
    }
  }

  Future<void> _chooseProvider(String provider) async {
    _provider = provider;
    _host = _OnboardingHost.provider;
    final initial = switch (provider) {
      'GitLab' => GitProvider.GITLAB,
      'Codeberg' => GitProvider.CODEBERG,
      'Gitea' => GitProvider.GITEA,
      _ => GitProvider.GITHUB,
    };
    final profile = await showAuthSheet(context, initialProvider: initial);
    if (profile == null || !mounted) return;
    await _storeAndAssignProfile(profile);
    if (!mounted || !await _go(_OnboardingStep.pick)) return;
    await _openCloneSetup();
  }

  Future<void> _chooseOwnServer() async {
    final profile = await showAuthSheet(context, initialProvider: GitProvider.HTTPS, title: context.t.onboardingSignInToYourServer);
    if (profile == null || !mounted) return;
    await _storeAndAssignProfile(profile);
    if (!mounted) return;
    _host = _OnboardingHost.ownServer;
    if (_authProvidesAuthor(profile)) {
      if (!await _go(_OnboardingStep.pick)) return;
      await _openCloneSetup();
      return;
    }
    await _go(_OnboardingStep.author);
  }

  Future<void> _chooseDevice() async {
    _host = _OnboardingHost.device;
    await _go(_OnboardingStep.author);
  }

  Future<void> _continueFromAuthor() async {
    final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(index);
    final name = _authorNameController.text.trim();
    final email = _authorEmailController.text.trim();
    if (name.isNotEmpty) await manager.setStringNullable(StorageKey.setman_authorName, name);
    if (email.isNotEmpty) await manager.setStringNullable(StorageKey.setman_authorEmail, email);
    if (!mounted || !await _go(_OnboardingStep.pick)) return;
    await _openCloneSetup(preferLocal: _host == _OnboardingHost.device);
  }

  Future<void> _reloadSyncSettings() async {
    final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(index);
    final opened = await manager.getBool(StorageKey.setman_syncOnAppOpened);
    final closed = await manager.getBool(StorageKey.setman_syncOnAppClosed);
    final schedule = await manager.getString(StorageKey.setman_schedule);
    final parts = schedule.split('|');
    final frequency = parts.isNotEmpty ? parts.first : 'never';
    final rate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final scheduleOn = frequency != 'never' && rate > 0;
    final packages = await manager.getApplicationPackages();
    final labels = <String, String>{};
    for (final package in packages) {
      try {
        labels[package] = await AccessibilityServiceHelper.getApplicationLabel(package);
      } catch (_) {
        labels[package] = package;
      }
    }
    if (!mounted) return;
    setState(() {
      if (packages.isNotEmpty) {
        _selectedApps
          ..clear()
          ..addAll(packages);
        _appLabels
          ..clear()
          ..addAll(labels);
      }
      if (opened || closed) _syncChoices.add('app');
      if (scheduleOn) {
        _syncChoices.add('scheduled');
        if (['min', 'hour', 'day', 'week'].contains(frequency)) _scheduleUnit = frequency;
        _scheduleRate = rate;
      } else {
        _syncChoices.remove('scheduled');
      }
    });
  }

  Future<void> _openAppPicker() async {
    final result = await showUiSheet<Set<String>>(
      context,
      builder: (_) => AppPickerSheet(selected: {..._selectedApps}),
    );
    if (result == null || !mounted) return;
    final labels = <String, String>{};
    for (final package in result) {
      try {
        labels[package] = await AccessibilityServiceHelper.getApplicationLabel(package);
      } catch (_) {
        labels[package] = package;
      }
    }
    if (!mounted) return;
    setState(() {
      _selectedApps
        ..clear()
        ..addAll(result);
      _appLabels
        ..clear()
        ..addAll(labels);
      if (_selectedApps.isEmpty) _syncChoices.remove('app');
    });
    if (_selectedApps.isNotEmpty && !_accessibilityAllowed) {
      await _requestAccessibility();
    }
  }

  Future<void> _requestAccessibility() async {
    if (Platform.isIOS) {
      if (mounted) {
        setState(() {
          _accessibilityAllowed = true;
          _syncChoices.add('app');
        });
      }
      return;
    }
    final enabled = await AccessibilityServiceHelper.isAccessibilityServiceEnabled();
    if (enabled) {
      if (mounted) {
        setState(() {
          _accessibilityAllowed = true;
          _syncChoices.add('app');
        });
      }
      return;
    }
    if (!mounted) return;
    final result = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: uiSheetMaxWidth(context)),
      builder: (ctx) {
        final names = _selectedApps.map((app) => _appLabels[app] ?? app).toList();
        return _permissionSheet(
          ctx,
          icon: FontAwesomeIcons.universalAccess,
          title: names.length > 1
              ? context.t.onboardingLetGitSyncNoticeYourApps
              : sprintf(context.t.onboardingLetNoticeAppOpens, [names.isEmpty ? context.t.onboardingYourApp : names.first]),
          body: names.length > 1
              ? context.t.onboardingAndroidNeedsAccessibilityTurnedOnForGitSyncTo
              : sprintf(context.t.onboardingAccessibilityApp, [names.isEmpty ? context.t.onboardingYourApp : names.first]),
          fineprint: context.t.onboardingGitSyncOnlyChecksWhichAppIsOpenIt,
          allow: context.t.onboardingTurnOnInSettings,
          onAllow: () => Navigator.of(ctx).pop(true),
          onLater: () => Navigator.of(ctx).pop(false),
        );
      },
    );
    if (result != true || !mounted) return;
    await ProminentDisclosureDialog.showDialog(context, () async {
      await AccessibilityServiceHelper.openAccessibilitySettings();
    });
    final nowEnabled = await AccessibilityServiceHelper.isAccessibilityServiceEnabled();
    if (nowEnabled && mounted) {
      setState(() {
        _accessibilityAllowed = true;
        _syncChoices.add('app');
      });
    }
  }

  void _toggleSyncChoice(String id) {
    if (id == 'manual') return;
    if (id == 'app' && !_syncChoices.contains('app')) {
      if (_selectedApps.isEmpty) {
        _openAppPicker();
        return;
      }
      if (!_accessibilityAllowed) {
        if (Platform.isIOS) {
          setState(() => _sheet = _OnboardingSheet.shortcuts);
        } else {
          _requestAccessibility();
        }
        return;
      }
    }
    setState(() => _syncChoices.contains(id) ? _syncChoices.remove(id) : _syncChoices.add(id));
  }

  Future<void> _persistSyncSettings() async {
    final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(index);
    final appOn = _syncChoices.contains('app');
    await manager.setBool(StorageKey.setman_syncOnAppOpened, appOn);
    await manager.setBool(StorageKey.setman_syncOnAppClosed, appOn);
    await manager.setStringList(StorageKey.setman_packageNames, _selectedApps.toList());
    final scheduleOn = _syncChoices.contains('scheduled');
    final schedule = scheduleOn ? '$_scheduleUnit|$_scheduleRate' : 'never|0';
    await manager.setString(StorageKey.setman_schedule, schedule);
    if (Platform.isAndroid) {
      try {
        await registerScheduledSync(index, schedule);
      } catch (_) {}
    }
  }

  Future<void> _continueFromKeepUp() async {
    if (_syncChoices.contains('app') && _selectedApps.isEmpty) {
      await _openAppPicker();
      if (_selectedApps.isEmpty) return;
    }
    await _persistSyncSettings();
    if (!mounted) return;
    _next();
  }

  Future<void> _openScheduledSync() async {
    final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final manager = await SettingsManager.scoped(index);
    final schedule = await manager.getString(StorageKey.setman_schedule);
    final parts = schedule.split('|');
    final frequency = parts.isNotEmpty ? parts.first : 'never';
    final rate = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    if (!mounted) return;
    await showScheduledSyncSheet(
      context,
      repoIndex: index,
      enabled: frequency != 'never' && rate > 0,
      unit: _scheduleUnit,
      rate: _scheduleRate,
      onChanged: _reloadSyncSettings,
    );
    if (!mounted) return;
    await _reloadSyncSettings();
  }

  Future<void> _openQuickSync() async {
    final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final selected = await loadQuickSyncSelection(index);
    if (!mounted) return;
    await showQuickSyncSheet(
      context,
      repoIndex: index,
      selected: selected,
      onChanged: () {},
    );
    if (!mounted) return;
    final updated = await loadQuickSyncSelection(index);
    if (!mounted) return;
    setState(() => _quickSyncSelected = updated.map((option) => option.name).toSet());
  }

  String _foundUsLabel(BuildContext context, String id) => switch (id) {
    'reddit' => context.t.onboardingSourceReddit,
    'youtube' => context.t.onboardingSourceYoutube,
    'search' => context.t.onboardingSourceSearch,
    'app_store' => context.t.onboardingSourceAppStore,
    'friend' => context.t.onboardingSourceFriend,
    _ => context.t.onboardingSourceOther,
  };

  Future<void> _submitDiscovery() async {
    final key = switch (_foundUs) {
      'reddit' => 'reddit',
      'youtube' => 'youtube',
      'search' => 'google',
      'app_store' => 'store',
      'friend' => 'word_of_mouth',
      'other' => 'other',
      _ => null,
    };
    if (key == null) return;
    try {
      await http.post(
        Uri.parse('$apiBaseUrl/api/v1/discovery'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'app_type': isOssBuild ? 'oss' : 'store', 'source': key}),
      );
    } catch (_) {}
  }

  Future<void> _continueFromReady(BuildContext context) async {
    final hasPremium = ref.read(premiumStatusProvider) == true;
    if (!hasPremium) {
      await Navigator.of(context).push(createUnlockPremiumRoute(context, {"onboarding": true}));
      if (!mounted) return;
    }
    await _submitDiscovery();
    if (!mounted) return;
    await _openHome(context);
  }

  Future<void> _openHome(BuildContext context) async {
    if (!_restored) await ref.read(clientModeEnabledProvider.notifier).set(_clientMode);
    if (!_restored) {
      await _persistSyncSettings();
      final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
      final manager = await SettingsManager.scoped(index);
      final mode = _firstSyncMode;
      final labels = _selectedApps.isEmpty ? const ['Obsidian'] : _selectedApps.map((app) => _appLabels[app] ?? app).toList();
      await manager.setString(StorageKey.setman_firstSyncMode, mode);
      await manager.setStringList(StorageKey.setman_firstSyncApps, labels);
      await manager.setString(StorageKey.setman_firstSyncScheduleUnit, _scheduleUnit);
      await manager.setInt(StorageKey.setman_firstSyncScheduleRate, _scheduleRate);
    } else {
      final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
      final manager = await SettingsManager.scoped(index);
      await manager.setString(StorageKey.setman_firstSyncMode, 'none');
    }
    final startUiGuide = !_fastLane && !_restored;
    final step = startUiGuide ? 5 : -1;
    if (await repoManager.getInt(StorageKey.repoman_onboardingStep) != -1) {
      await repoManager.setOnboardingStep(step);
    }
    if (!mounted) return;
    Navigator.of(context).pop(startUiGuide ? 'guided' : 'done');
  }

  Color _onPage(BuildContext context, Color colour) => Color.alphaBlend(colour, context.colours.primaryDark);

  TextStyle _titleStyle(BuildContext context) =>
      TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold, height: 1.2);

  TextStyle _bodyStyle(BuildContext context) =>
      TextStyle(color: context.colours.secondaryLight, fontSize: textMD, fontWeight: FontWeight.w500, height: 1.4);

  Widget _title(BuildContext context, String text) => Text(text, style: _titleStyle(context));

  Widget _body(BuildContext context, String text) => Padding(
    padding: EdgeInsets.only(top: spaceXS),
    child: Text(text, style: _bodyStyle(context)),
  );

  Widget _primary(BuildContext context, String label, VoidCallback? onPressed, {FaIconData? icon}) {
    final enabled = onPressed != null;
    final fg = enabled ? context.colours.primaryDark : context.colours.tertiaryLight;
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(enabled ? context.colours.primaryPositive : context.colours.tertiaryDark),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM + spaceXXXS)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        icon: icon == null ? null : FaIcon(icon, size: textMD, color: fg),
        label: Text(
          label.toUpperCase(),
          style: TextStyle(color: fg, fontSize: textMD, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _link(BuildContext context, String label, VoidCallback onPressed, {Color? colour}) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      label,
      style: TextStyle(color: colour ?? context.colours.tertiaryInfo, fontSize: textSM, fontWeight: FontWeight.bold),
    ),
  );

  Widget _card(
    BuildContext context, {
    required Widget leading,
    required String title,
    String? subtitle,
    Widget? trailing,
    Widget? footer,
    bool selected = false,
    VoidCallback? onTap,
    String? badge,
    bool wrapTitle = false,
  }) => Padding(
    padding: EdgeInsets.only(bottom: spaceXS),
    child: Material(
      color: selected ? _onPage(context, context.colours.secondaryInfo.withAlpha(45)) : context.colours.secondaryDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(cornerRadiusMD),
        side: BorderSide(color: selected ? context.colours.tertiaryInfo : Colors.transparent, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spaceSM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: spaceLG,
                    child: Center(child: leading),
                  ),
                  SizedBox(width: spaceSM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (wrapTitle)
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: spaceXS,
                            runSpacing: spaceXXXS,
                            children: [
                              Text(
                                title,
                                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                              ),
                              if (badge != null)
                                UiPill(badge, color: context.colours.secondaryPositive.withAlpha(90), textColor: context.colours.tertiaryPositive),
                            ],
                          )
                        else
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  title,
                                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                                ),
                              ),
                              if (badge != null) ...[
                                SizedBox(width: spaceXS),
                                UiPill(badge, color: context.colours.secondaryPositive.withAlpha(90), textColor: context.colours.tertiaryPositive),
                              ],
                            ],
                          ),
                        if (subtitle != null) ...[
                          SizedBox(height: spaceXXXXS),
                          Text(
                            subtitle,
                            style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[SizedBox(width: spaceXS), trailing],
                ],
              ),
              if (footer != null) ...[SizedBox(height: spaceSM), footer],
            ],
          ),
        ),
      ),
    ),
  );

  Widget _chevron(BuildContext context) => FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: context.colours.tertiaryLight);

  Widget _multiCheck(BuildContext context, bool selected) => FaIcon(
    selected ? FontAwesomeIcons.solidCircleCheck : FontAwesomeIcons.circle,
    size: textLG,
    color: selected ? context.colours.tertiaryInfo : context.colours.tertiaryLight,
  );

  Widget _icon(BuildContext context, FaIconData icon, {Color? colour}) => FaIcon(icon, size: textLG, color: colour ?? context.colours.primaryLight);

  Widget _chip(BuildContext context, String label, {FaIconData? icon, VoidCallback? onTap, bool selected = false}) => Material(
    color: selected ? context.colours.secondaryInfo.withAlpha(60) : context.colours.tertiaryDark,
    borderRadius: BorderRadius.all(cornerRadiusMax),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXXS),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[FaIcon(FontAwesomeIcons.check, size: textSM, color: context.colours.tertiaryInfo), SizedBox(width: spaceXXXS)],
            if (icon != null && !selected) ...[FaIcon(icon, size: textSM, color: context.colours.secondaryLight), SizedBox(width: spaceXXXS)],
            Text(
              label,
              style: TextStyle(
                color: selected ? context.colours.tertiaryInfo : context.colours.primaryLight,
                fontSize: textSM,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _note(BuildContext context, FaIconData icon, String text, {Color? colour}) => Container(
    padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
    decoration: BoxDecoration(
      color: _onPage(context, (colour ?? context.colours.tertiaryInfo).withAlpha(30)),
      borderRadius: BorderRadius.all(cornerRadiusMD),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: spaceXXXXS),
          child: FaIcon(icon, size: textSM, color: colour ?? context.colours.tertiaryInfo),
        ),
        SizedBox(width: spaceXS),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );

  Widget _progressBar(BuildContext context) {
    final steps = _progressSteps;
    final index = steps.indexOf(_step);
    if (index < 0) return const SizedBox.shrink();
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) SizedBox(width: spaceXXXS),
          Expanded(
            child: AnimatedContainer(
              duration: animMedium,
              height: 4,
              decoration: BoxDecoration(
                color: i <= index ? context.colours.tertiaryInfo : context.colours.tertiaryDark,
                borderRadius: BorderRadius.all(cornerRadiusMax),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _header(BuildContext context, {required bool landscape}) => SizedBox(
    height: 48,
    child: Row(
      children: [
        SizedBox(
          width: 48,
          child: _history.isEmpty
              ? null
              : IconButton(
                  onPressed: _back,
                  icon: FaIcon(FontAwesomeIcons.arrowLeft, size: textLG, color: context.colours.primaryLight),
                ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: landscape ? 360 : double.infinity),
              child: _progressBar(context),
            ),
          ),
        ),
        SizedBox(width: spaceXL),
      ],
    ),
  );

  Widget _frame(
    BuildContext context, {
    required Widget hero,
    List<Widget> content = const [],
    List<Widget> footer = const [],
    bool center = false,
    bool centerLandscape = false,
    int landscapeHeroFlex = 5,
    int landscapeContentFlex = 6,
    FaIconData? landscapeIcon,
    _OnboardingLines? lines,
    _OnboardingLines? landscapeLines,
    bool landscapeLinesRight = false,
  }) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final centerLandscapeLayout = center || centerLandscape;
    final header = _header(context, landscape: landscape);
    Widget footerBar({required double top, required double bottom}) => Padding(
      padding: EdgeInsets.only(left: spaceMD + spaceXS, right: spaceMD + spaceXS, bottom: bottom, top: top),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: footer),
    );
    if (!landscape) {
      Widget portrait([Widget? marker]) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.only(top: spaceMD, bottom: spaceMD),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: center ? (constraints.maxHeight - spaceMD * 2).clamp(0.0, double.infinity) : 0),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: spaceMD + spaceXS),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
                      mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
                      children: [
                        hero,
                        if (content.isNotEmpty) ...[SizedBox(height: spaceMD), ...content],
                        ?marker,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (footer.isNotEmpty) footerBar(top: spaceXS, bottom: spaceMD),
        ],
      );
      if (lines == null) return portrait();
      return _LinedPage(
        lines: lines,
        builder: (linesLayer, marker) => Stack(
          children: [
            Positioned(top: 48, left: 0, right: 0, bottom: 0, child: linesLayer),
            portrait(marker),
          ],
        ),
      );
    }
    final panelLines = !landscapeLinesRight;
    Widget landscapeLayout([Widget? linesLayer, Widget? marker]) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spaceMD + spaceXS),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: landscapeHeroFlex,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: spaceSM),
                    child: Container(
                      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (panelLines && linesLayer != null) linesLayer,
                          Padding(
                            padding: EdgeInsets.all(spaceMD + spaceXS),
                            child: LayoutBuilder(
                              builder: (context, constraints) => SingleChildScrollView(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      if (landscapeIcon != null) ...[
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            width: 50,
                                            height: 50,
                                            decoration: BoxDecoration(color: context.colours.tertiaryDark, shape: BoxShape.circle),
                                            child: Center(
                                              child: FaIcon(landscapeIcon, size: textLG, color: context.colours.tertiaryInfo),
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: spaceMD),
                                      ],
                                      hero,
                                      if (panelLines) ?marker,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: spaceMD),
                Expanded(
                  flex: landscapeContentFlex,
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      if (!panelLines && linesLayer != null)
                        Positioned(
                          top: 0,
                          bottom: 0,
                          left: 0,
                          right: -(spaceMD + spaceXS),
                          child: ClipRect(child: linesLayer),
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) => SingleChildScrollView(
                                padding: EdgeInsets.only(top: spaceSM, bottom: spaceSM),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: centerLandscapeLayout ? (constraints.maxHeight - spaceSM * 2).clamp(0.0, double.infinity) : 0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    mainAxisAlignment: centerLandscapeLayout ? MainAxisAlignment.center : MainAxisAlignment.start,
                                    mainAxisSize: centerLandscapeLayout ? MainAxisSize.min : MainAxisSize.max,
                                    children: [...content, if (!panelLines) ?marker],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (footer.isNotEmpty) footerBar(top: spaceXS, bottom: spaceSM),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    if (landscapeLines == null) return landscapeLayout();
    return _LinedPage(lines: landscapeLines, fitOnly: true, builder: landscapeLayout);
  }

  Widget _legacy(BuildContext context) => _frame(
    context,
    lines: _legacyLines,
    landscapeLines: _legacyLandscapeLines,
    centerLandscape: true,
    hero: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: MediaQuery.orientationOf(context) == Orientation.landscape ? Alignment.centerLeft : Alignment.center,
          child: FaIcon(FontAwesomeIcons.wandMagicSparkles, size: textLG, color: context.colours.tertiaryPositive),
        ),
        SizedBox(height: spaceLG),
        _title(context, context.t.onboardingWelcomeToTheNewGitSync),
      ],
    ),
    content: [
      _body(context, context.t.onboardingWeRebuiltTheAppFromTheGroundUp),
      _body(context, context.t.onboardingMultiRepoSupportIsNowPartOfA),
      SizedBox(height: spaceMD),
      Text(
        context.t.onboardingThanksForStickingWithUs,
        style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
      ),
    ],
    footer: [_primary(context, context.t.onboardingSetUp, () => _startFast(), icon: FontAwesomeIcons.arrowRight)],
  );

  Widget _whyPoint(BuildContext context, int index, FaIconData icon, String text) {
    final start = 0.35 + index * 0.13;
    final animation = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, (start + 0.25).clamp(0, 1), curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(animation),
        child: Padding(
          padding: EdgeInsets.only(bottom: spaceSM),
          child: Row(
            children: [
              Container(
                width: spaceLG,
                height: spaceLG,
                decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                child: Center(
                  child: FaIcon(icon, size: textMD, color: context.colours.tertiaryPositive),
                ),
              ),
              SizedBox(width: spaceSM),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _why(BuildContext context) => _frame(
    context,
    centerLandscape: true,
    hero: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 150,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                left: -(spaceMD + spaceXS),
                right: -(spaceMD + spaceXS),
                top: 0,
                bottom: 0,
                child: const _OnboardingLines.split(gap: _whyLogoSize / 2 + spaceMD),
              ),
              Image.asset(
                'assets/app_icon.png',
                width: _whyLogoSize,
                height: _whyLogoSize,
                color: context.colours.darkMode ? null : context.colours.primaryLight,
              ),
            ],
          ),
        ),
        SizedBox(height: spaceLG + spaceSM),
        _title(context, context.t.onboardingEveryDeviceOneHistory),
        Padding(
          padding: EdgeInsets.only(top: spaceXS),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: context.t.onboardingNoMore),
                TextSpan(
                  text: context.t.onboardingExampleFileName,
                  style: TextStyle(fontFamily: 'RobotoMono', color: context.colours.primaryLight),
                ),
              ],
            ),
            style: _bodyStyle(context),
          ),
        ),
      ],
    ),
    content: [
      _whyPoint(context, 0, FontAwesomeIcons.clockRotateLeft, context.t.onboardingEveryChangeIsSaved),
      _whyPoint(context, 1, FontAwesomeIcons.codeMerge, context.t.onboardingEditsMergeInsteadOfOverwriting),
      _whyPoint(context, 2, FontAwesomeIcons.plane, context.t.onboardingWorksOffline),
      _whyPoint(context, 3, FontAwesomeIcons.houseLock, context.t.onboardingYourFilesLiveWhereYouChooseNotIn),
    ],
    footer: [
      _primary(context, context.t.onboardingLetSSetItUp, () {
        _fastLane = false;
        _restored = false;
        _go(_OnboardingStep.host);
      }, icon: FontAwesomeIcons.arrowRight),
      SizedBox(height: spaceXS),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _link(context, context.t.onboardingIKnowGit, () => _startFast(), colour: context.colours.secondaryLight),
          Text(
            '·',
            style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
          ),
          _link(context, context.t.onboardingRestoreABackup, _startRestore, colour: context.colours.secondaryLight),
        ],
      ),
    ],
  );

  Widget _providerTile(BuildContext context, String provider) => Expanded(
    child: Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _chooseProvider(provider),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: spaceMD),
          child: Column(
            children: [
              _authMethodIcon(context, sprintf(context.t.onboardingProviderOAuth, [provider]), size: textLG),
              SizedBox(height: spaceXS),
              Text(
                provider,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _restoreAuthStep(BuildContext context) {
    final groups = _restoredAuthGroups;
    final doneCount = groups.where((group) => _restoredAuthsDone.contains(_restoredAuthKey(group.method, group.account))).length;
    final allDone = doneCount == groups.length;
    return _frame(
      context,
      centerLandscape: true,
      lines: _hostLines,
      landscapeLines: _hostLandscapeLines,
      landscapeIcon: FontAwesomeIcons.key,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context, context.t.onboardingReconnectYourAccounts),
          _body(
            context,
            sprintf(context.t.onboardingRestoreAuthBody, [_restoredRepos.length]),
          ),
        ],
      ),
      content: [
        Row(
          children: [
            Text(sprintf(context.t.onboardingReconnectedProgress, [doneCount, groups.length]), style: uiTinyLabelStyle(context)),
            Spacer(),
            if (allDone) UiPill(context.t.onboardingAllSet, color: context.colours.secondaryPositive.withAlpha(90), textColor: context.colours.tertiaryPositive),
          ],
        ),
        SizedBox(height: spaceXS),
        for (final group in groups) ...[
          _card(
            context,
            leading: SizedBox(
              width: spaceLG,
              child: Center(
                child: _authMethodIcon(context, group.method, size: textLG, badgeColour: context.colours.secondaryDark),
              ),
            ),
            title: sprintf(context.t.onboardingAuthProfileSubtitle, [group.method, group.account]),
            subtitle: sprintf(context.t.onboardingUsedBy, [group.repos.join(', ')]),
            trailing: _restoredAuthsDone.contains(_restoredAuthKey(group.method, group.account))
                ? FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.primaryPositive)
                : Text(
                    context.t.onboardingSIGNIN,
                    style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
                  ),
            onTap: _restoredAuthsDone.contains(_restoredAuthKey(group.method, group.account)) ? null : () => _reconnectRestoredAuth(group),
          ),
        ],
        SizedBox(height: spaceXS),
        _note(context, FontAwesomeIcons.lock, context.t.onboardingSignInsStayOnTheDeviceThatMade),
      ],
      footer: [
        _primary(
          context,
          allDone ? context.t.onboardingContinue : sprintf(context.t.onboardingSignInMore, [groups.length - doneCount]),
          allDone ? () => _go(_OnboardingStep.restoreSync) : null,
          icon: FontAwesomeIcons.arrowRight,
        ),
      ],
    );
  }

  Widget _restoreTaskRow(
    BuildContext context, {
    required FaIconData icon,
    required String title,
    required String summary,
    required bool done,
    required VoidCallback onPressed,
  }) => Padding(
    padding: EdgeInsets.only(bottom: spaceXS),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: textXXL,
          height: textXXL,
          decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
          child: Center(
            child: FaIcon(icon, size: textMD, color: done ? context.colours.tertiaryPositive : context.colours.tertiaryInfo),
          ),
        ),
        SizedBox(width: spaceSM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: spaceXXXXS),
              Text(
                summary,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, height: 1.35),
              ),
            ],
          ),
        ),
        SizedBox(width: spaceXS),
        done
            ? Padding(
                padding: EdgeInsets.only(top: spaceXXS),
                child: FaIcon(FontAwesomeIcons.solidCircleCheck, size: textLG, color: context.colours.primaryPositive),
              )
            : TextButton(
                onPressed: onPressed,
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryInfo),
                  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
                  minimumSize: WidgetStatePropertyAll(Size.zero),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                ),
                child: Text(
                  context.t.onboardingSETUP,
                  style: TextStyle(color: context.colours.tertiaryDark, fontSize: textXXS, fontWeight: FontWeight.w900),
                ),
              ),
      ],
    ),
  );

  Widget _restoreRepoAutomationCard(BuildContext context, _RestoredRepo repo) => Container(
    margin: EdgeInsets.only(bottom: spaceXS),
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          repo.name,
          style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: spaceXS),
        if (repo.hasAppSync)
          _restoreTaskRow(
            context,
            icon: FontAwesomeIcons.mobileScreenButton,
            title: context.t.onboardingAppSync,
            summary: sprintf(context.t.onboardingWhenAppsVerb, [_joinAppNames(repo.appSyncApps), repo.appSyncApps.length > 1 ? context.t.onboardingOpenOrClose : context.t.onboardingOpensOrCloses]),
            done: _restoredSyncDone.contains('${repo.name}|app'),
            onPressed: () => _restoreAppSync(repo),
          ),
        if (repo.hasScheduledSync)
          _restoreTaskRow(
            context,
            icon: FontAwesomeIcons.clock,
            title: context.t.onboardingScheduledSync,
            summary: sprintf(context.t.onboardingScheduledTaskSummary, [syncIntervalSummary(context, repo.scheduleUnit!, repo.scheduleRate!)]),
            done: _restoredSyncDone.contains('${repo.name}|scheduled'),
            onPressed: () => _restoreScheduledSync(repo),
          ),
        if (repo.hasQuickSync)
          _restoreTaskRow(
            context,
            icon: FontAwesomeIcons.tableCellsLarge,
            title: context.t.onboardingQuickSync,
            summary: repo.quickSync.map((id) => _quickSyncLabel(context, id)).join(' · '),
            done: _restoredSyncDone.contains('${repo.name}|quick'),
            onPressed: () => _restoreQuickSync(repo),
          ),
      ],
    ),
  );

  Widget _restoreSyncStep(BuildContext context) {
    final done = _restoredSyncDone.length;
    final total = _restoredSyncTotal;
    final allDone = done >= total;
    return _frame(
      context,
      centerLandscape: true,
      lines: _keepUpLines,
      landscapeLines: _keepUpLandscapeLines,
      landscapeIcon: FontAwesomeIcons.arrowsRotate,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context, context.t.onboardingBringYourAutomationsBack),
          _body(
            context,
            context.t.onboardingYourBackupRemembersTheseSyncOptionsButDevice,
          ),
        ],
      ),
      content: [
        Row(
          children: [
            Text(sprintf(context.t.onboardingRestoreSyncProgress, [done, total]), style: uiTinyLabelStyle(context)),
            Spacer(),
            if (allDone) UiPill(context.t.onboardingReady, color: context.colours.secondaryPositive.withAlpha(90), textColor: context.colours.tertiaryPositive),
          ],
        ),
        SizedBox(height: spaceXS),
        for (final repo in _restoredRepos)
          if (repo.hasAutomation) _restoreRepoAutomationCard(context, repo),
        if (_restoredNeedsAlerts)
          Container(
            padding: EdgeInsets.all(spaceSM),
            decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
            child: _restoreTaskRow(
              context,
              icon: FontAwesomeIcons.solidBell,
              title: context.t.onboardingSyncAlerts,
              summary: context.t.onboardingKnowWhenASyncNeedsYouOrGets,
              done: _restoredSyncDone.contains('alerts'),
              onPressed: _restoreAlerts,
            ),
          ),
      ],
      footer: [
        _primary(context, allDone ? context.t.onboardingOpenGitSync : context.t.onboardingSetUpTheRemainingOptions, () => _openHome(context), icon: FontAwesomeIcons.arrowRight),
      ],
    );
  }

  Widget _hostStep(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final hero = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context, context.t.onboardingWhereShouldYourFilesLive),
        _body(context, context.t.onboardingThisIsWhereYourHistoryIsKeptSo),
      ],
    );
    final ownServer = _card(
      context,
      leading: _icon(context, FontAwesomeIcons.server),
      title: context.t.onboardingMyOwnServer,
      subtitle: context.t.onboardingAnyGitHostOverHTTPSOrSSH,
      trailing: _chevron(context),
      onTap: _chooseOwnServer,
    );
    final device = _card(
      context,
      leading: _icon(context, FontAwesomeIcons.mobileScreen),
      title: context.t.onboardingJustThisDeviceForNow,
      subtitle: context.t.onboardingKeepYourHistoryOnThisPhoneConnectA,
      trailing: _chevron(context),
      onTap: _chooseDevice,
    );
    final providerLabel = Text(context.t.onboardingONLINESIGNINWITHONETAP, style: uiTinyLabelStyle(context));
    final providerFineprint = Text(
      context.t.onboardingFreePrivateRepositoriesThirdPartySignInNo,
      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontWeight: FontWeight.w500),
    );
    if (landscape) {
      return _frame(
        context,
        centerLandscape: true,
        landscapeIcon: FontAwesomeIcons.cloud,
        landscapeLines: _hostLandscapeLines,
        hero: hero,
        content: [
          providerLabel,
          SizedBox(height: spaceXS),
          Row(
            children: [
              _providerTile(context, 'GitHub'),
              SizedBox(width: spaceXS),
              _providerTile(context, 'GitLab'),
              SizedBox(width: spaceXS),
              _providerTile(context, 'Codeberg'),
              SizedBox(width: spaceXS),
              _providerTile(context, 'Gitea'),
            ],
          ),
          SizedBox(height: spaceXXS),
          providerFineprint,
          SizedBox(height: spaceMD),
          Text(context.t.onboardingOTHER, style: uiTinyLabelStyle(context)),
          SizedBox(height: spaceXS),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: ownServer),
                SizedBox(width: spaceXS),
                Expanded(child: device),
              ],
            ),
          ),
        ],
      );
    }
    return _frame(
      context,
      lines: _hostLines,
      hero: hero,
      content: [
        providerLabel,
        SizedBox(height: spaceXS),
        Row(
          children: [
            _providerTile(context, 'GitHub'),
            SizedBox(width: spaceXS),
            _providerTile(context, 'GitLab'),
          ],
        ),
        SizedBox(height: spaceXS),
        Row(
          children: [
            _providerTile(context, 'Codeberg'),
            SizedBox(width: spaceXS),
            _providerTile(context, 'Gitea'),
          ],
        ),
        SizedBox(height: spaceXXS),
        providerFineprint,
        SizedBox(height: spaceLG),
        Text(context.t.onboardingOTHER, style: uiTinyLabelStyle(context)),
        SizedBox(height: spaceXS),
        ownServer,
        device,
      ],
    );
  }

  Widget _authorStep(BuildContext context) => _frame(
    context,
    lines: _authorLines,
    landscapeLines: _authorLandscapeLines,
    centerLandscape: true,
    landscapeIcon: FontAwesomeIcons.userPen,
    hero: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context, context.t.onboardingHowShouldYourChangesBeSigned),
        _body(context, context.t.onboardingThisIsTheNameAndEmailAttachedTo),
      ],
    ),
    content: [
      _authorField(context, context.t.onboardingNAME, context.t.onboardingAuthorNameHint, _authorNameController),
      _authorField(context, context.t.onboardingEMAIL, context.t.onboardingAuthorEmailHint, _authorEmailController),
      SizedBox(height: spaceXS),
      _note(context, FontAwesomeIcons.circleInfo, context.t.onboardingYouCanChangeThisLaterInAppSettings),
    ],
    footer: [_primary(context, context.t.onboardingContinue, _continueFromAuthor, icon: FontAwesomeIcons.arrowRight)],
  );

  Widget _pickStep(BuildContext context) => _frame(
    context,
    lines: _pickLines,
    landscapeLines: _pickLandscapeLines,
    landscapeLinesRight: true,
    centerLandscape: true,
    landscapeIcon: FontAwesomeIcons.layerGroup,
    hero: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_title(context, context.t.onboardingPickWhatToSync), _body(context, context.t.onboardingChooseARepositoryPasteAURLOrStart)],
    ),
    content: [
      _card(
        context,
        leading: _icon(context, FontAwesomeIcons.layerGroup, colour: context.colours.tertiaryInfo),
        title: context.t.onboardingChooseARepositoryOrFolder,
        subtitle: context.t.onboardingBrowseYourReposPasteAURLOrPick,
        trailing: _chevron(context),
        onTap: () => _openCloneSetup(),
      ),
    ],
  );

  static const _legacyLines = _OnboardingLines([
    [Offset(1.2, 0.3), Offset(0.3, 0.3), Offset(0.3, 1.2)],
  ]);

  static const _hostLines = _OnboardingLines([
    [Offset(0.2, 1.2), Offset(0.2, 0.5), Offset(1.2, 0.5)],
  ]);

  static const _authorLines = _OnboardingLines([
    [Offset(-0.2, 0.3), Offset(0.38, 0.3), Offset(0.59, 0.46), Offset(1.2, 0.46)],
  ], radius: 80);

  static const _pickLines = _OnboardingLines([
    [Offset(-0.2, 0.33), Offset(0.7, 0.33), Offset(0.7, 1.2)],
  ]);

  static const _modeLines = _OnboardingLines([
    [Offset(1.2, 0.3), Offset(0.62, 0.3), Offset(0.41, 0.6), Offset(-0.2, 0.6)],
  ], radius: 80);

  static const _keepUpLines = _OnboardingLines([
    [Offset(0.8, 1.2), Offset(0.8, 0.39), Offset(-0.2, 0.39)],
  ]);

  static const _headsUpLines = _OnboardingLines([
    [Offset(-0.2, 0.67), Offset(0.42, 0.67), Offset(0.63, 0.51), Offset(1.2, 0.51)],
  ], radius: 80);

  static const _heroIconSize = textLG;
  static const _whyLogoSize = spaceXXL + spaceLG;

  static const _legacyLandscapeLines = _OnboardingLines([
    [Offset(1.2, 0.3), Offset(0.3, 0.3), Offset(0.3, 1.2)],
  ]);

  static const _hostLandscapeLines = _OnboardingLines([
    [Offset(0.22, 1.2), Offset(0.22, 0.45), Offset(1.2, 0.45)],
  ]);

  static const _authorLandscapeLines = _OnboardingLines([
    [Offset(-0.2, 0.3), Offset(0.32, 0.3), Offset(0.52, 0.62), Offset(1.2, 0.62)],
  ], radius: 80);

  static const _pickLandscapeLines = _OnboardingLines([
    [Offset(1.2, 0.3), Offset(0.62, 0.3), Offset(0.45, 0.7), Offset(0.45, 1.2)],
  ], radius: 80);

  static const _modeLandscapeLines = _OnboardingLines([
    [Offset(1.2, 0.3), Offset(0.68, 0.3), Offset(0.48, 0.62), Offset(-0.2, 0.62)],
  ], radius: 80);

  static const _keepUpLandscapeLines = _OnboardingLines([
    [Offset(0.75, 1.2), Offset(0.75, 0.4), Offset(-0.2, 0.4)],
  ]);

  static const _headsUpLandscapeLines = _OnboardingLines([
    [Offset(1.2, 0.25), Offset(0.25, 0.25), Offset(0.25, 1.2)],
  ]);

  Widget _arrivalIcon(BuildContext context, FaIconData icon, double size) {
    final glyph = FaIcon(icon, size: size, color: context.colours.primaryPositive);
    if (MediaQuery.orientationOf(context) == Orientation.landscape) {
      final overhang = math.max(0.0, _LinesPainter.halfBand * 2 + spaceXS - size) / 2;
      return SizedBox(
        width: double.infinity,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: -(spaceMD + spaceXS),
              top: -overhang,
              bottom: -overhang,
              child: _OnboardingLines.arrival(gap: size + spaceMD, oneSided: true),
            ),
            Align(alignment: Alignment.centerLeft, child: glyph),
          ],
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: math.max(size, _LinesPainter.halfBand * 2 + spaceXS),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: -(spaceMD + spaceXS),
            right: -(spaceMD + spaceXS),
            top: 0,
            bottom: 0,
            child: _OnboardingLines.arrival(gap: size / 2 + spaceMD),
          ),
          glyph,
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) => Expanded(
    child: Container(
      padding: EdgeInsets.symmetric(vertical: spaceSM),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: spaceXXXXS),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );

  Widget _firstWinStep(BuildContext context) {
    final name = _fromFolder ? _repoName : _repoName;
    return _frame(
      context,
      centerLandscape: true,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _arrivalIcon(context, FontAwesomeIcons.solidCircleCheck, _heroIconSize),
          SizedBox(height: spaceLG),
          _title(context, sprintf(context.t.onboardingRepoOnPhone, [name])),
          _body(context, _repoTarget),
        ],
      ),
      content: [
        Row(
          children: [
            _stat(context, '$_repoFileCount', context.t.onboardingFilesLabel),
            SizedBox(width: spaceXS),
            _stat(context, '${_fromFolder ? (_repoCommitCount > 0 ? _repoCommitCount : 1) : _repoCommitCount}', _fromFolder ? context.t.onboardingSavedVersion : context.t.onboardingSavedVersions),
            SizedBox(width: spaceXS),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: spaceSM),
                decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
                child: Column(
                  children: [
                    FaIcon(FontAwesomeIcons.plane, size: textLG, color: context.colours.primaryLight),
                    SizedBox(height: spaceXXXXS),
                    Text(
                      context.t.onboardingAllOffline,
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: spaceMD),
        _note(
          context,
          FontAwesomeIcons.clockRotateLeft,
          _fromFolder
              ? context.t.onboardingFromNowOnEverySyncSavesYourChanges
              : context.t.onboardingYouCanGoBackToAnyOfThose,
        ),
      ],
      footer: [_primary(context, context.t.onboardingContinue, _next, icon: FontAwesomeIcons.arrowRight)],
    );
  }

  Widget _modeStep(BuildContext context) {
    final features = _clientMode
        ? [
            (FontAwesomeIcons.codeBranch, context.t.onboardingBranchManagement, context.t.onboardingCreateSwitchAndMergeBranchesFromYourPhone),
            (FontAwesomeIcons.arrowUpFromBracket, context.t.onboardingManualCommitPush, context.t.onboardingReviewChangesWriteTheMessageAndPushYourself),
            (FontAwesomeIcons.codePullRequest, context.t.onboardingDiffViewer, context.t.onboardingSeeEveryChangedLineBeforeYouCommit),
          ]
        : [
            (FontAwesomeIcons.clockRotateLeft, context.t.onboardingAutoCommitPush, context.t.onboardingGitSyncSavesAndUploadsYourChangesForYou),
            (FontAwesomeIcons.gear, context.t.onboardingBackgroundOperation, context.t.onboardingRunsOnAScheduleOrWhenYourNotes),
            (FontAwesomeIcons.triangleExclamation, context.t.onboardingEasyConflictResolution, context.t.onboardingPickWhatToKeepWithoutUsingTheTerminal),
          ];
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    return _frame(
      context,
      center: true,
      lines: _modeLines,
      landscapeLines: _modeLandscapeLines,
      landscapeIcon: FontAwesomeIcons.codeCompare,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context, context.t.onboardingHowDoYouWantToWork),
          _body(context, context.t.onboardingPickTheInterfaceThatFitsYouYouCan),
        ],
      ),
      content: [
        _ModeToggle(clientModeEnabled: _clientMode, onChanged: (value) => setState(() => _clientMode = value)),
        SizedBox(height: landscape ? spaceXS : spaceMD),
        Container(
          padding: EdgeInsets.all(landscape ? spaceSM : spaceMD),
          decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  FaIcon(
                    _clientMode ? FontAwesomeIcons.codeCompare : FontAwesomeIcons.arrowsRotate,
                    size: textMD,
                    color: context.colours.tertiaryInfo,
                  ),
                  SizedBox(width: spaceXS),
                  Expanded(
                    child: Text(
                      _clientMode ? context.t.onboardingFORSOMEONEWHOWANTSMORECONTROL : context.t.onboardingFORSOMEONEWHOWANTSITAUTOMATIC,
                      style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXS, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              SizedBox(height: landscape ? spaceSM : spaceMD),
              for (var i = 0; i < features.length; i++) ...[
                if (i > 0) SizedBox(height: landscape ? spaceXXS : spaceSM),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: textXXL,
                      height: textXXL,
                      decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
                      child: Center(
                        child: FaIcon(features[i].$1, size: textMD, color: context.colours.tertiaryInfo),
                      ),
                    ),
                    SizedBox(width: spaceSM),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            features[i].$2,
                            style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: spaceXXXXS),
                          Text(
                            features[i].$3,
                            style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
      footer: [_primary(context, context.t.onboardingContinue, _next, icon: FontAwesomeIcons.arrowRight)],
    );
  }

  Widget _keepUpStep(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final appSelected = _syncChoices.contains('app');
    final scheduledSelected = _syncChoices.contains('scheduled');
    final manualSelected = _syncChoices.contains('manual');
    final appCard = _card(
      context,
      leading: _icon(context, Platform.isIOS ? FontAwesomeIcons.wandMagicSparkles : FontAwesomeIcons.mobileScreenButton),
      title: Platform.isIOS
          ? (_selectedApps.length > 1 ? context.t.onboardingWhenYourAppsOpenOrClose : sprintf(context.t.onboardingAppOpensOrCloses, [_appLabel]))
          : context.t.onboardingWhenIOpenCloseAnApp,
      subtitle: Platform.isIOS ? context.t.onboardingAOneMinuteShortcutsAutomation : context.t.onboardingSyncsAsYouStartAndFinishWriting,
      badge: context.t.onboardingRecommended,
      selected: appSelected,
      trailing: _multiCheck(context, appSelected),
      onTap: () => _toggleSyncChoice('app'),
      footer: appSelected && _selectedApps.isNotEmpty
          ? Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: spaceXS,
              runSpacing: spaceXS,
              children: [
                for (final app in _selectedApps) _chip(context, _appLabels[app] ?? app, icon: FontAwesomeIcons.scroll),
                _link(context, context.t.onboardingChange, _openAppPicker),
              ],
            )
          : null,
      wrapTitle: landscape,
    );
    final scheduledCard = _card(
      context,
      leading: _icon(context, FontAwesomeIcons.solidClock),
      title: context.t.onboardingEverySoOftenInTheBackground,
      subtitle: Platform.isIOS ? sprintf(context.t.onboardingWhenIosAllows, [_scheduleSummary.toLowerCase()]) : _scheduleSummary,
      selected: scheduledSelected,
      trailing: _multiCheck(context, scheduledSelected),
      onTap: () => _toggleSyncChoice('scheduled'),
      footer: scheduledSelected
          ? Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: spaceXS,
              runSpacing: spaceXS,
              children: [
                _chip(context, _scheduleSummary, icon: FontAwesomeIcons.clock),
                _link(context, context.t.onboardingChange, _openScheduledSync),
              ],
            )
          : null,
      wrapTitle: landscape,
    );
    final manualCard = _card(
      context,
      leading: _icon(context, FontAwesomeIcons.handPointer),
      title: context.t.onboardingWhenITap,
      subtitle: Platform.isIOS ? context.t.onboardingWidgetControlCenterOrShortcut : context.t.onboardingQuickTileWidgetOrShortcut,
      selected: true,
      trailing: _multiCheck(context, true),
      onTap: null,
      footer: manualSelected
          ? Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: spaceXS,
              runSpacing: spaceXS,
              children: [
                _chip(context, _quickSyncSummary, icon: FontAwesomeIcons.tableCellsLarge),
                _link(context, context.t.onboardingSetUp, _openQuickSync),
              ],
            )
          : null,
      wrapTitle: landscape,
    );
    final continueButton = _primary(context, context.t.onboardingContinue, _syncChoices.isEmpty ? null : _continueFromKeepUp, icon: FontAwesomeIcons.arrowRight);
    final hero = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_title(context, context.t.onboardingHowShouldGitSyncKeepUp), _body(context, context.t.onboardingPickAsManyAsYouLikeYouCan)],
    );
    if (MediaQuery.orientationOf(context) == Orientation.landscape) {
      return _frame(
        context,
        centerLandscape: true,
        landscapeHeroFlex: 4,
        landscapeContentFlex: 7,
        landscapeIcon: FontAwesomeIcons.arrowsRotate,
        landscapeLines: _keepUpLandscapeLines,
        hero: hero,
        content: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 420) {
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [appCard, scheduledCard, manualCard]);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  appCard,
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: scheduledCard),
                        SizedBox(width: spaceXS),
                        Expanded(child: manualCard),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
        footer: [continueButton],
      );
    }
    return _frame(context, lines: _keepUpLines, hero: hero, content: [appCard, scheduledCard, manualCard], footer: [continueButton]);
  }

  Widget _mockNotification(BuildContext context) => Container(
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(
      color: MediaQuery.orientationOf(context) == Orientation.landscape ? context.colours.tertiaryDark : context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: spaceLG,
          height: spaceLG,
          decoration: BoxDecoration(color: context.colours.tertiaryDark, shape: BoxShape.circle),
          child: Center(
            child: FaIcon(FontAwesomeIcons.codeMerge, size: textSM, color: context.colours.tertiaryWarning),
          ),
        ),
        SizedBox(width: spaceSM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'GitSync',
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    context.t.onboardingNow,
                    style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS),
                  ),
                ],
              ),
              SizedBox(height: spaceXXXXS),
              Text(
                sprintf(context.t.onboardingMergeConflictPreviewTitle, [_repoName]),
                style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
              Text(
                context.t.onboardingMergeConflictPreviewBody,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _authorField(BuildContext context, String label, String hint, TextEditingController controller) => Padding(
    padding: EdgeInsets.only(bottom: spaceXS),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: uiTinyLabelStyle(context)),
        SizedBox(height: spaceXXS),
        TextField(
          controller: controller,
          style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500),
          cursorColor: context.colours.primaryLight,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD),
            filled: true,
            fillColor: context.colours.secondaryDark,
            border: const OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusSM), borderSide: BorderSide.none),
            isCollapsed: true,
            contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
          ),
        ),
      ],
    ),
  );

  Widget _headsUpStep(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    return _frame(
      context,
      centerLandscape: true,
      lines: _headsUpLines,
      landscapeLines: _headsUpLandscapeLines,
      landscapeLinesRight: true,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context, context.t.onboardingWantAHeadsUpWhenSomethingNeedsYou),
          _body(context, context.t.onboardingSyncRunsQuietlyInTheBackgroundAlertsAre),
          SizedBox(height: landscape ? spaceMD : spaceLG),
          _mockNotification(context),
        ],
      ),
      content: [
        for (final (icon, text, colour) in [
          (FontAwesomeIcons.codeMerge, context.t.onboardingAChangeNeedsYouToPickAVersion, context.colours.tertiaryWarning),
          (FontAwesomeIcons.ban, context.t.onboardingSyncIsStuckAndCanTFixItself, context.colours.tertiaryNegative),
          (FontAwesomeIcons.bellSlash, context.t.onboardingNoNoiseForNormalSyncs, context.colours.secondaryLight),
        ])
          Padding(
            padding: EdgeInsets.only(bottom: spaceSM),
            child: Row(
              children: [
                SizedBox(
                  width: spaceLG,
                  child: FaIcon(icon, size: textMD, color: colour),
                ),
                SizedBox(width: spaceXS),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
      ],
      footer: [
        _primary(context, context.t.onboardingTurnOnAlerts, () {
          setState(() => _notifications = true);
          _next();
        }, icon: FontAwesomeIcons.solidBell),
        SizedBox(height: spaceXS),
        _link(context, context.t.onboardingNotNow, () {
          setState(() => _notifications = false);
          _next();
        }, colour: context.colours.secondaryLight),
      ],
    );
  }

  Widget _recapRow(BuildContext context, FaIconData icon, String text) => Padding(
    padding: EdgeInsets.symmetric(vertical: spaceXS),
    child: Row(
      children: [
        SizedBox(
          width: spaceLG,
          child: FaIcon(icon, size: textMD, color: context.colours.tertiaryInfo),
        ),
        SizedBox(width: spaceXS),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget _foundUsOption(BuildContext context, String id, FaIconData icon) {
    final selected = _foundUs == id;
    final label = _foundUsLabel(context, id);
    return Material(
      color: selected ? context.colours.secondaryInfo.withAlpha(60) : context.colours.tertiaryDark,
      borderRadius: BorderRadius.all(cornerRadiusSM),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _foundUs = selected ? null : id),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
          child: Row(
            children: [
              FaIcon(icon, size: textSM, color: selected ? context.colours.tertiaryInfo : context.colours.secondaryLight),
              SizedBox(width: spaceXS),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? context.colours.tertiaryInfo : context.colours.primaryLight,
                    fontSize: textSM,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (selected) FaIcon(FontAwesomeIcons.check, size: textSM, color: context.colours.tertiaryInfo),
            ],
          ),
        ),
      ),
    );
  }

  Widget _readyStep(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final name = _fromFolder ? _repoName : _repoName;
    final recapRows = Column(
      children: [
        _recapRow(context, FontAwesomeIcons.solidFolderOpen, _host == _OnboardingHost.device ? sprintf(context.t.onboardingRepoOnPhoneShort, [name]) : sprintf(context.t.onboardingReadyRepoTarget, [name, _hostLabel])),
        _recapRow(context, FontAwesomeIcons.arrowsRotate, _syncSummary),
        _recapRow(context, FontAwesomeIcons.solidBell, _notifications ? context.t.onboardingAlertsOnlyWhenSomethingNeedsYou : context.t.onboardingAlertsOff),
        if (_clientMode) _recapRow(context, FontAwesomeIcons.codeCompare, context.t.onboardingClientModeManualCommitAndPush),
      ],
    );
    final recap = Container(
      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: recapRows,
    );
    final foundUs = Container(
      padding: EdgeInsets.all(spaceSM),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              FaIcon(FontAwesomeIcons.circleQuestion, size: textSM, color: context.colours.secondaryLight),
              SizedBox(width: spaceXS),
              Expanded(
                child: Text(
                  context.t.onboardingHowDidYouFindUs,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                ),
              ),
              UiPill(context.t.onboardingOptional),
            ],
          ),
          SizedBox(height: spaceXXS),
          Text(
            context.t.onboardingOneTapHelpsUsReachMorePeopleLike,
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: spaceSM),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = landscape ? 3 : 2;
              final width = (constraints.maxWidth - spaceXS * (columns - 1)) / columns;
              return Wrap(
                spacing: spaceXS,
                runSpacing: spaceXS,
                children: [for (final (id, icon) in _foundUsOptions) SizedBox(width: width, child: _foundUsOption(context, id, icon))],
              );
            },
          ),
        ],
      ),
    );
    final hero = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _arrivalIcon(context, FontAwesomeIcons.solidCircleCheck, textLG),
        SizedBox(height: spaceMD),
        _title(context, context.t.onboardingYouReAllSet),
        _body(context, context.t.onboardingEverythingIsReadyYouCanChangeAnyOf),
        if (landscape) ...[SizedBox(height: spaceMD), Container(height: 1, color: context.colours.tertiaryDark), recapRows],
      ],
    );
    final hasPremium = ref.watch(premiumStatusProvider) == true;
    final readyLabel = hasPremium ? context.t.onboardingOpenGitSync : context.t.onboardingOneLastThing;
    final readyIcon = hasPremium ? FontAwesomeIcons.arrowRight : FontAwesomeIcons.solidGem;
    if (landscape) {
      return _frame(
        context,
        centerLandscape: true,
        hero: hero,
        content: [foundUs],
        footer: [_primary(context, readyLabel, () => _continueFromReady(context), icon: readyIcon)],
      );
    }
    return _frame(
      context,
      hero: hero,
      content: [
        recap,
        SizedBox(height: spaceLG),
        foundUs,
      ],
      footer: [_primary(context, readyLabel, () => _continueFromReady(context), icon: readyIcon)],
    );
  }

  Widget _sheetFrame(BuildContext context, {required List<Widget> children}) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
    child: Material(
      color: context.colours.primaryDark,
      borderRadius: BorderRadius.vertical(top: cornerRadiusLG),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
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
              Flexible(
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _permissionSheet(
    BuildContext context, {
    required FaIconData icon,
    required String title,
    required String body,
    String? fineprint,
    required String allow,
    required VoidCallback onAllow,
    required VoidCallback onLater,
    String? later,
  }) => _sheetFrame(
    context,
    children: [
      Center(
        child: Container(
          width: spaceXXL,
          height: spaceXXL,
          decoration: BoxDecoration(color: context.colours.secondaryInfo.withAlpha(50), shape: BoxShape.circle),
          child: Center(
            child: FaIcon(icon, size: textLG, color: context.colours.tertiaryInfo),
          ),
        ),
      ),
      SizedBox(height: spaceMD),
      Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
      ),
      SizedBox(height: spaceXS),
      Text(body, textAlign: TextAlign.center, style: _bodyStyle(context)),
      if (fineprint != null) ...[
        SizedBox(height: spaceSM),
        Text(
          fineprint,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, fontWeight: FontWeight.w500),
        ),
      ],
      SizedBox(height: spaceLG),
      _primary(context, allow, onAllow),
      SizedBox(height: spaceXS),
      Center(child: _link(context, later ?? context.t.onboardingNotNow, onLater, colour: context.colours.secondaryLight)),
    ],
  );

  Widget _shortcutStep(BuildContext context, int number, String text) => Padding(
    padding: EdgeInsets.only(bottom: spaceSM),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: spaceLG,
          height: spaceLG,
          decoration: BoxDecoration(color: context.colours.tertiaryDark, shape: BoxShape.circle),
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        SizedBox(width: spaceSM),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: spaceXXXXS),
            child: Text(
              text,
              style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _shortcutsSheet(BuildContext context) => _sheetFrame(
    context,
    children: [
      Text(
        sprintf(context.t.onboardingSyncWhenAppOpensCloses, [_appLabel]),
        style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
      ),
      SizedBox(height: spaceXXS),
      Text(context.t.onboardingIOSDoesThisThroughAShortcutsAutomationIt, style: _bodyStyle(context)),
      SizedBox(height: spaceMD),
      _shortcutStep(context, 1, context.t.onboardingInShortcutsTapAutomationThenNewAutomation),
      _shortcutStep(context, 2, sprintf(context.t.onboardingShortcutsInstruction, [_appLabel])),
      _shortcutStep(context, 3, context.t.onboardingAddTheGitSyncSyncActionAndSetIt),
      SizedBox(height: spaceSM),
      _primary(context, context.t.onboardingOpenShortcuts, () => _toast(context.t.onboardingOpensShortcuts), icon: FontAwesomeIcons.arrowUpRightFromSquare),
      SizedBox(height: spaceXS),
      Center(
        child: _link(context, context.t.onboardingIVeSetItUp, () {
          setState(() {
            _accessibilityAllowed = true;
            _syncChoices.add('app');
            _sheet = null;
          });
        }),
      ),
    ],
  );

  void _allowAccessibility() {
    setState(() {
      _accessibilityAllowed = true;
      _syncChoices.add('app');
      _sheet = null;
    });
  }

  Widget? _sheetContent(BuildContext context) => switch (_sheet) {
    _OnboardingSheet.allFiles => _permissionSheet(
      context,
      icon: FontAwesomeIcons.solidFolderOpen,
      title: context.t.onboardingLetYourOtherAppsSeeTheseFiles,
      body: context.t.onboardingSoObsidianAndYourOtherAppsCanOpen,
      fineprint: context.t.onboardingAndroidCallsThisAllFilesAccessGitSyncOnly,
      allow: context.t.onboardingAllowAccess,
      onAllow: () => setState(() => _sheet = null),
      onLater: () => setState(() => _sheet = null),
    ),
    _OnboardingSheet.appPicker => null,
    _OnboardingSheet.accessibility => _permissionSheet(
      context,
      icon: FontAwesomeIcons.universalAccess,
      title: _selectedApps.length > 1
          ? context.t.onboardingLetGitSyncNoticeYourApps
          : sprintf(context.t.onboardingLetNoticeAppOpens, [_appLabel]),
      body: _selectedApps.length > 1
          ? context.t.onboardingAndroidNeedsAccessibilityTurnedOnForGitSyncTo
          : sprintf(context.t.onboardingAccessibilityApp, [_appLabel]),
      fineprint: context.t.onboardingGitSyncOnlyChecksWhichAppIsOpenIt,
      allow: context.t.onboardingTurnOnInSettings,
      onAllow: _allowAccessibility,
      onLater: () => setState(() => _sheet = null),
    ),
    _OnboardingSheet.shortcuts => _shortcutsSheet(context),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final page = switch (_step) {
      _OnboardingStep.legacy => _legacy(context),
      _OnboardingStep.why => _why(context),
      _OnboardingStep.host => _hostStep(context),
      _OnboardingStep.author => _authorStep(context),
      _OnboardingStep.pick => _pickStep(context),
      _OnboardingStep.firstWin => _firstWinStep(context),
      _OnboardingStep.mode => _modeStep(context),
      _OnboardingStep.keepUp => _keepUpStep(context),
      _OnboardingStep.headsUp => _headsUpStep(context),
      _OnboardingStep.ready => _readyStep(context),
      _OnboardingStep.restoreAuth => _restoreAuthStep(context),
      _OnboardingStep.restoreSync => _restoreSyncStep(context),
    };
    final sheet = _sheetContent(context);
    return _LinesScope(
      lines: _lines,
      child: PopScope(
        canPop: _history.isEmpty && _sheet == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: Scaffold(
          backgroundColor: context.colours.primaryDark,
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: animFast,
                    child: KeyedSubtree(key: ValueKey(_step), child: page),
                  ),
                ),
                if (sheet != null) ...[
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => setState(() => _sheet = null),
                      child: ColoredBox(color: Colors.black54),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: uiSheetMaxWidth(context)),
                      child: sheet,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LinesScope extends InheritedWidget {
  const _LinesScope({required this.lines, required super.child});

  final Set<_OnboardingLinesState> lines;

  static Set<_OnboardingLinesState>? of(BuildContext context) => context.getInheritedWidgetOfExactType<_LinesScope>()?.lines;

  @override
  bool updateShouldNotify(_LinesScope oldWidget) => lines != oldWidget.lines;
}

class _LinedPage extends StatefulWidget {
  const _LinedPage({required this.lines, required this.builder, this.fitOnly = false});

  final _OnboardingLines lines;
  final bool fitOnly;
  final Widget Function(Widget lines, Widget marker) builder;

  @override
  State<_LinedPage> createState() => _LinedPageState();
}

class _LinedPageState extends State<_LinedPage> {
  final _marker = GlobalKey();

  @override
  Widget build(BuildContext context) => widget.builder(
    _OnboardingLines(widget.lines.paths, radius: widget.lines.radius, marker: _marker, fitOnly: widget.fitOnly),
    SizedBox(key: _marker),
  );
}

class _OnboardingLines extends StatefulWidget {
  const _OnboardingLines(this.paths, {this.radius = 52, this.marker, this.fitOnly = false}) : gap = null, split = false, oneSided = false;

  const _OnboardingLines.arrival({required double this.gap, this.oneSided = false})
    : paths = const [],
      radius = 0,
      marker = null,
      split = false,
      fitOnly = false;

  const _OnboardingLines.split({this.gap}) : paths = const [], radius = 60, marker = null, split = true, oneSided = false, fitOnly = false;

  final List<List<Offset>> paths;
  final double radius;
  final double? gap;
  final GlobalKey? marker;
  final bool split;
  final bool oneSided;
  final bool fitOnly;

  @override
  State<_OnboardingLines> createState() => _OnboardingLinesState();
}

class _OnboardingLinesState extends State<_OnboardingLines> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
    reverseDuration: const Duration(milliseconds: 800),
  );
  late final Animation<double> _progress = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
  Set<_OnboardingLinesState>? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = _LinesScope.of(context);
    if (scope == _scope) return;
    _scope?.remove(this);
    _scope = scope?..add(this);
  }

  Future<void> exit() async {
    if (!mounted || _controller.isDismissed) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0;
      return;
    }
    try {
      await _controller.reverse().orCancel;
    } on TickerCanceled {
      return;
    }
  }

  static const _minBand = 0.3;
  static const _minFitHeight = 140.0;
  double? _top;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _start() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  void _measure() {
    if (!mounted) return;
    if (widget.marker == null) {
      setState(() => _top = 0);
      _start();
      return;
    }
    final own = context.findRenderObject() as RenderBox?;
    final marker = widget.marker?.currentContext?.findRenderObject() as RenderBox?;
    if (own == null || marker == null || !own.hasSize || !marker.attached) return;
    final bottom = own.globalToLocal(marker.localToGlobal(Offset.zero)).dy;
    if (widget.fitOnly && own.size.height - bottom < _minFitHeight) return;
    setState(() => _top = bottom.clamp(0.0, own.size.height * (1 - _minBand)));
    _start();
  }

  @override
  void dispose() {
    _scope?.remove(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _LinesPainter(
          progress: _progress,
          top: _top,
          paths: widget.paths,
          radius: widget.radius,
          gap: widget.gap,
          split: widget.split,
          oneSided: widget.oneSided,
          colours: [context.colours.primaryLight, context.colours.tertiaryNegative, context.colours.tertiaryPositive],
        ),
      ),
    ),
  );
}

class _LinesPainter extends CustomPainter {
  _LinesPainter({
    required this.progress,
    required this.top,
    required this.paths,
    required this.radius,
    required this.gap,
    required this.split,
    required this.oneSided,
    required this.colours,
  }) : super(repaint: progress);

  static const stroke = 18.0;
  static const pitch = 27.0;
  static const halfBand = pitch + stroke / 2;

  final Animation<double> progress;
  final double? top;
  final List<List<Offset>> paths;
  final double radius;
  final double? gap;
  final bool split;
  final bool oneSided;
  final List<Color> colours;

  Offset _normal(Offset u) => Offset(u.dy, -u.dx);

  Offset _unit(Offset v) => v / v.distance;

  double _cross(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;

  Path _track(List<Offset> points, double offset) {
    final dirs = [for (var i = 0; i < points.length - 1; i++) _unit(points[i + 1] - points[i])];
    final lengths = [for (var i = 0; i < points.length - 1; i++) (points[i + 1] - points[i]).distance];
    final start = points.first + _normal(dirs.first) * offset;
    final path = Path()..moveTo(start.dx, start.dy);
    for (var k = 1; k < points.length - 1; k++) {
      final u1 = dirs[k - 1];
      final u2 = dirs[k];
      final turn = _cross(u1, u2);
      if (turn.abs() < 1e-6) continue;
      final theta = math.acos((u1.dx * u2.dx + u1.dy * u2.dy).clamp(-1.0, 1.0));
      final tanHalf = math.tan(theta / 2);
      final p1 = points[k] + _normal(u1) * offset;
      final p2 = points[k] + _normal(u2) * offset;
      final vertex = p1 + u1 * (_cross(p2 - p1, u2) / turn);
      final allowed = math.min(lengths[k - 1] * (k == 1 ? 1 : 0.5), lengths[k] * (k == points.length - 2 ? 1 : 0.5));
      final centreRadius = math.min(radius, allowed / tanHalf - pitch);
      final trackRadius = math.max(0.0, centreRadius + (turn > 0 ? offset : -offset));
      if (trackRadius < 0.5) {
        path.lineTo(vertex.dx, vertex.dy);
        continue;
      }
      final a = vertex - u1 * (trackRadius * tanHalf);
      final b = vertex + u2 * (trackRadius * tanHalf);
      path
        ..lineTo(a.dx, a.dy)
        ..arcToPoint(b, radius: Radius.circular(trackRadius), clockwise: turn > 0);
    }
    final end = points.last + _normal(dirs.last) * offset;
    path.lineTo(end.dx, end.dy);
    return path;
  }

  double get _crissCrossSpacing => math.max(pitch, radius * 0.75);

  List<List<Offset>> _resolve(Size size) {
    final over = halfBand + spaceXS + _crissCrossSpacing;
    double x(double f) => f < 0 ? -over : (f > 1 ? size.width + over : size.width * f);
    final bandTop = top ?? 0;
    double y(double f) => f > 1 ? size.height + over : bandTop + (size.height - bandTop) * f;
    if (gap != null) {
      final mid = size.height / 2;
      if (oneSided) {
        return [
          [Offset(size.width + over, mid), Offset(gap!, mid)],
        ];
      }
      return [
        [Offset(-over, mid), Offset(size.width / 2 - gap!, mid)],
        [Offset(size.width + over, mid), Offset(size.width / 2 + gap!, mid)],
      ];
    }
    return [
      for (final path in paths) [for (final p in path) Offset(x(p.dx), y(p.dy))],
    ];
  }

  List<List<Offset>> _splitTracks(Size size) {
    final w = size.width;
    final mid = size.height / 2;
    final start = -(halfBand + spaceXS);
    final end = w + halfBand + spaceXS;
    final spread = math.min(pitch * 2.6, (size.height - stroke) / 2);
    final rise = spread - pitch;
    final out = w * 0.22;
    final back = w * 0.78;
    return [
      for (var i = 0; i < colours.length; i++)
        if (i == 1)
          [Offset(start, mid), Offset(end, mid)]
        else
          [
            Offset(start, mid + (1 - i) * pitch),
            Offset(out, mid + (1 - i) * pitch),
            Offset(out + rise, mid + (1 - i) * spread),
            Offset(back - rise, mid + (1 - i) * spread),
            Offset(back, mid + (1 - i) * pitch),
            Offset(end, mid + (1 - i) * pitch),
          ],
    ];
  }

  void _paintSplit(Canvas canvas, Size size) {
    final value = progress.value;
    const stagger = 0.07;
    final tracks = _splitTracks(size);
    for (var i = 0; i < tracks.length; i++) {
      final t = ((value - i * stagger) / (1 - stagger * (tracks.length - 1))).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final paint = Paint()
        ..color = colours[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final straight = tracks[i].length == 2;
      final segments = straight && gap != null
          ? [
              [tracks[i].first, Offset(size.width / 2 - gap!, tracks[i].first.dy)],
              [tracks[i].last, Offset(size.width / 2 + gap!, tracks[i].last.dy)],
            ]
          : [tracks[i]];
      for (final segment in segments) {
        final metric = _track(segment, 0).computeMetrics().first;
        canvas.drawPath(metric.extractPath(0, metric.length * t), paint);
      }
    }
  }

  bool _isSingleRightAngle(List<Offset> line) {
    if (line.length != 3) return false;
    final u1 = _unit(line[1] - line[0]);
    final u2 = _unit(line[2] - line[1]);
    return (u1.dx * u2.dx + u1.dy * u2.dy).abs() < 1e-6;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || top == null) return;
    if (split) {
      _paintSplit(canvas, size);
      return;
    }
    final value = progress.value;
    const stagger = 0.07;
    for (final line in _resolve(size)) {
      final reversed = line.first.dx > line.last.dx || (line.first.dx == line.last.dx && line.first.dy > line.last.dy);
      final singleRightAngle = _isSingleRightAngle(line);
      final crissCross = singleRightAngle ? _unit(line.last - line[1]) - _unit(line.first - line[1]) : null;
      for (var i = 0; i < colours.length; i++) {
        final t = ((value - i * stagger) / (1 - stagger * (colours.length - 1))).clamp(0.0, 1.0);
        if (t <= 0) continue;
        final metrics = crissCross != null
            ? _track([for (final point in line) point + crissCross * ((i - 1) * _crissCrossSpacing)], 0).computeMetrics().toList()
            : _track(line, (i - 1) * pitch * (reversed ? -1 : 1)).computeMetrics().toList();
        if (metrics.isEmpty) continue;
        final metric = metrics.first;
        final paint = Paint()
          ..color = colours[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(metric.extractPath(0, metric.length * t), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LinesPainter oldDelegate) =>
      oldDelegate.top != top ||
      oldDelegate.paths != paths ||
      oldDelegate.radius != radius ||
      oldDelegate.gap != gap ||
      oldDelegate.split != split ||
      oldDelegate.oneSided != oneSided ||
      oldDelegate.progress != progress ||
      !_sameColours(oldDelegate.colours);

  bool _sameColours(List<Color> other) {
    if (other.length != colours.length) return false;
    for (var i = 0; i < colours.length; i++) {
      if (other[i] != colours[i]) return false;
    }
    return true;
  }
}


@pragma('vm:entry-point')
Route<String?> createOnboardingSetupRoute(BuildContext context, Object? args) {
  (args as Map<dynamic, dynamic>);

  return PageRouteBuilder(
    settings: const RouteSettings(name: onboarding_setup),
    pageBuilder: (context, animation, secondaryAnimation) => OnboardingSetup(legacy: args["legacy"] ?? false),
    transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
  );
}
