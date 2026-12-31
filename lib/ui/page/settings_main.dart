import 'dart:io';

import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sprintf/sprintf.dart';
import 'package:GitSync/ui/component/remote_selector_button.dart';
import 'package:GitSync/ui/component/repo_auth_button.dart';
import 'package:GitSync/ui/component/repo_sync_settings.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_mode_toggle.dart';
import 'package:GitSync/ui/component/ui_page.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:showcaseview/showcaseview.dart';
import '../../../api/manager/git_manager.dart';
import '../../../constant/dimens.dart';
import '../../../constant/strings.dart';
import '../../../global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/dialog/add_repository_sheet.dart';
import 'package:GitSync/ui/dialog/confirm_untrack_all.dart';
import 'package:GitSync/ui/dialog/remove_container.dart' as RemoveContainerDialog;
import 'package:GitSync/ui/dialog/settings_sheets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsMain extends ConsumerStatefulWidget {
  const SettingsMain({super.key, this.showcaseAuthorDetails = false});

  final bool showcaseAuthorDetails;

  @override
  ConsumerState<SettingsMain> createState() => _SettingsMain();
}

class _SettingsMain extends ConsumerState<SettingsMain> {
  late final _authorDetailsKey = GlobalKey();
  bool unstaging = false;
  late Future<String?> _commitSigningKeyFuture;
  Future<bool> getDisableSsl = runGitOperation<bool>(LogType.GetDisableSsl, (event) => event?["result"] ?? false);
  String _gitIgnoreContent = "";
  String _gitInfoExcludeContent = "";
  int get _ignorePatternCount => [
    ..._gitIgnoreContent.split("\n"),
    ..._gitInfoExcludeContent.split("\n"),
  ].where((line) => line.trim().isNotEmpty && !line.trim().startsWith("#")).length;

  @override
  void initState() {
    super.initState();
    _commitSigningKeyFuture = uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);
    _loadIgnoreFiles();

    if (widget.showcaseAuthorDetails) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        ShowCaseWidget.of(context).startShowCase([_authorDetailsKey]);
      });
    }
  }

  Future<(String, String)> _readIgnoreFiles() async {
    if (demo) return ("", "");
    final gitignore = await runGitOperation<String>(LogType.ReadGitIgnore, (event) => event?["result"] ?? "");
    final exclude = await runGitOperation<String>(LogType.ReadGitInfoExclude, (event) => event?["result"] ?? "");
    return (gitignore, exclude);
  }

  Future<void> _loadIgnoreFiles() async {
    try {
      final values = await _readIgnoreFiles();
      if (!mounted) return;
      setState(() {
        _gitIgnoreContent = values.$1;
        _gitInfoExcludeContent = values.$2;
      });
    } catch (_) {}
  }

  Future<void> _openIgnoreFilesSheet() async {
    final values = await _readIgnoreFiles();
    if (!mounted) return;
    final result = await showIgnoreFilesSettingsSheet(context, initialGitIgnore: values.$1, initialExclude: values.$2);
    if (result == null || !mounted) return;
    try {
      await runGitOperation(LogType.WriteGitIgnore, (event) => event, {"gitignoreString": result.$1});
      await runGitOperation(LogType.WriteGitInfoExclude, (event) => event, {"gitInfoExcludeString": result.$2});
      if (!mounted) return;
      setState(() {
        _gitIgnoreContent = result.$1;
        _gitInfoExcludeContent = result.$2;
      });
    } catch (e) {
      final message = e.toString().replaceFirst("Exception: ", "");
      if (mounted) Fluttertoast.showToast(msg: message, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Future<void> _confirmUntrackAll() async {
    final confirmed = await showConfirmUntrackAllDialog(context);
    if (confirmed != true || !mounted) return;
    setState(() => unstaging = true);
    try {
      await runGitOperation(LogType.UntrackAll, (event) => event);
      if (!mounted) return;
      Fluttertoast.showToast(msg: context.t.untrackedAllFiles, toastLength: Toast.LENGTH_SHORT, gravity: null);
    } catch (e) {
      final message = e.toString().replaceFirst("Exception: ", "");
      if (mounted) Fluttertoast.showToast(msg: message, toastLength: Toast.LENGTH_LONG, gravity: null);
    } finally {
      if (mounted) setState(() => unstaging = false);
    }
  }

  String _ignorePatternSubtitle(BuildContext context) {
    final count = _ignorePatternCount;
    if (count == 0) return context.t.noPatterns;
    return sprintf(count == 1 ? context.t.patternCountOne : context.t.patternCountMany, ["$count"]);
  }

  Future<void> _openAuthorSheet() async {
    final name = await ref.read(authorNameProvider.future).catchError((_) => "");
    final email = await ref.read(authorEmailProvider.future).catchError((_) => "");
    if (!mounted) return;
    final result = await showAuthorSettingsSheet(
      context,
      title: context.t.authorTitle,
      subtitle: context.t.authorSheetSubtitle,
      initialName: name,
      initialEmail: email,
      nameLabel: context.t.authorNameLabel,
      emailLabel: context.t.authorEmailLabel,
    );
    if (result == null || !mounted) return;
    await ref.read(authorNameProvider.notifier).set(result.$1);
    await ref.read(authorEmailProvider.notifier).set(result.$2);
    if (mounted) setState(() {});
  }

  Future<void> _openSyncMessageSheet() async {
    final message = await ref.read(syncMessageProvider.future).catchError((_) => "");
    final timeFormat = await uiSettingsManager.getSyncMessageTimeFormat();
    if (!mounted) return;
    final result = await showSyncMessageSettingsSheet(
      context,
      title: context.t.syncMessageTitle,
      subtitle: context.t.syncMessageSheetSubtitle,
      initialMessage: message,
      initialTimeFormat: timeFormat,
      messageLabel: context.t.syncMessageLabel,
      timeFormatLabel: context.t.syncMessageTimeFormatLabel,
    );
    if (result == null || !mounted) return;
    await ref.read(syncMessageProvider.notifier).set(result.$1);
    await uiSettingsManager.setStringNullable(StorageKey.setman_syncMessageTimeFormat, result.$2);
    if (mounted) setState(() {});
  }

  Future<void> _openCommitSigningSheet() async {
    await showCommitSigningSheet(
      context,
      onChanged: () {
        if (!mounted) return;
        setState(() {
          _commitSigningKeyFuture = uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);
        });
      },
    );
    if (!mounted) return;
    setState(() {
      _commitSigningKeyFuture = uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);
    });
  }

  Future<void> _openPostFooterSheet() async {
    final current = await ref.read(postFooterProvider.future).catchError((_) => "");
    if (!mounted) return;
    final result = await showPostFooterSettingsSheet(context, initial: current);
    if (result == null || !mounted) return;
    await ref.read(postFooterProvider.notifier).set(result);
    if (mounted) setState(() {});
  }

  Future<void> _removeRepository() async {
    var removed = false;
    await RemoveContainerDialog.showDialog(context, (deleteContents) async {
      if (deleteContents) {
        await runGitOperation(LogType.DiscardDir, (event) => event, {"dirPath": null});
      }
      await uiSettingsManager.clearAll();
      final repomanReponames = List<String>.from(await repoManager.getStringList(StorageKey.repoman_repoNames));
      final repoIndex = await repoManager.getInt(StorageKey.repoman_repoIndex);
      if (repoIndex < repomanReponames.length) repomanReponames.removeAt(repoIndex);
      await repoManager.setStringList(StorageKey.repoman_repoNames, repomanReponames);
      if (await repoManager.getInt(StorageKey.repoman_repoIndex) >= repomanReponames.length) {
        await repoManager.setInt(StorageKey.repoman_repoIndex, repomanReponames.isEmpty ? 0 : repomanReponames.length - 1);
      }
      if (await repoManager.getInt(StorageKey.repoman_tileSyncIndex) >= repomanReponames.length) {
        await repoManager.setInt(StorageKey.repoman_tileSyncIndex, repomanReponames.isEmpty ? 0 : repomanReponames.length - 1);
      }
      if (await repoManager.getInt(StorageKey.repoman_tileManualSyncIndex) >= repomanReponames.length) {
        await repoManager.setInt(StorageKey.repoman_tileManualSyncIndex, repomanReponames.isEmpty ? 0 : repomanReponames.length - 1);
      }
      await uiSettingsManager.reinit();
      removed = true;
    });
    if (removed && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _setDisableSsl(bool disable) async {
    await runGitOperation(LogType.SetDisableSsl, (event) => event, {"disable": disable});
    getDisableSsl = runGitOperation<bool>(LogType.GetDisableSsl, (event) => event?["result"] ?? false);
    if (mounted) setState(() {});
  }

  Widget _authorRow(BuildContext context, String name, String email) {
    final summary = [name.trim(), email.trim()].where((value) => value.isNotEmpty).join(" · ");
    return Showcase(
      key: _authorDetailsKey,
      description: context.t.authorDetailsShowcasePrompt,
      tooltipBackgroundColor: context.colours.tertiaryInfo,
      textColor: context.colours.secondaryDark,
      targetBorderRadius: BorderRadius.all(cornerRadiusMD),
      descTextStyle: TextStyle(fontSize: textMD, fontWeight: FontWeight.w500, color: context.colours.primaryDark),
      targetPadding: EdgeInsets.all(spaceSM),
      child: UiSettingsRow(
        icon: FontAwesomeIcons.solidUser,
        title: context.t.authorTitle,
        subtitle: summary.isEmpty ? context.t.authorSheetSubtitle : summary,
        onTap: _openAuthorSheet,
      ),
    );
  }

  Widget _syncMessageRow(BuildContext context, String message) => UiSettingsRow(
    icon: FontAwesomeIcons.solidMessage,
    title: context.t.syncMessageLabel,
    subtitle: message.trim().isEmpty ? context.t.syncMessageSheetSubtitle : message,
    onTap: _openSyncMessageSheet,
  );

  Widget _commitSigningRow(BuildContext context) => FutureBuilder<String?>(
    future: _commitSigningKeyFuture,
    builder: (context, snapshot) {
      final key = snapshot.data;
      final provider = ref.watch(gitProviderProvider).valueOrNull;
      final usingAuthKey = provider == GitProvider.SSH && key == "";
      final imported = (key != null && key.isNotEmpty) || usingAuthKey;
      return UiSettingsRow(
        icon: FontAwesomeIcons.key,
        title: context.t.commitSigningTitle,
        subtitle: imported ? (usingAuthKey ? context.t.authKeyInUse : context.t.commitKeyImported) : context.t.noKeyImported,
        status: imported ? context.t.statusOn : context.t.statusOff,
        iconColour: imported ? context.colours.tertiaryPositive : null,
        onTap: _openCommitSigningSheet,
      );
    },
  );

  Widget _postFooterRow(BuildContext context, String postFooter) {
    final status = postFooter == defaultPostFooter ? null : (postFooter.trim().isEmpty ? context.t.statusOff : context.t.custom);
    return UiSettingsRow(
      icon: FontAwesomeIcons.solidComment,
      title: context.t.postFooterTitle,
      subtitle: context.t.postFooterSheetSubtitle,
      status: status,
      onTap: _openPostFooterSheet,
    );
  }

  Future<void> _reloadRemote() async {
    ref.invalidate(remotesProvider);
    ref.invalidate(listRemotesProvider);
    ref.invalidate(remoteNameProvider);
    ref.invalidate(remoteUrlLinkProvider);
    if (mounted) setState(() {});
  }

  Future<void> _onAuthChanged() async {
    ref.invalidate(gitProviderProvider);
    ref.invalidate(isAuthenticatedProvider);
    ref.invalidate(githubScopedOauthProvider);
    if (mounted) setState(() {});
  }

  String _directoryLabel(String path) {
    if (Platform.isIOS) return path.split("/").last;
    const documents = '/storage/emulated/0/Documents/';
    if (path.startsWith(documents)) return '…/${path.substring(documents.length)}';
    const storage = '/storage/emulated/0/';
    if (path.startsWith(storage)) return '…/${path.substring(storage.length)}';
    return path;
  }

  Future<void> _openDirectorySheet(bool hasDirectory, String repoName) async {
    await showAddRepositorySheet(context, setup: !hasDirectory, replacing: hasDirectory ? repoName : null);
    if (!mounted) return;
    ref.invalidate(gitDirPathProvider);
    ref.invalidate(branchNameProvider);
    ref.invalidate(listRemotesProvider);
    ref.invalidate(remoteNameProvider);
    ref.invalidate(remoteUrlLinkProvider);
    ref.invalidate(remotesProvider);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final authorName = ref.watch(authorNameProvider).valueOrNull ?? "";
    final authorEmail = ref.watch(authorEmailProvider).valueOrNull ?? "";
    final syncMessage = ref.watch(syncMessageProvider).valueOrNull ?? "";
    final gitDirPath = ref.watch(gitDirPathProvider).valueOrNull;
    final provider = ref.watch(gitProviderProvider).valueOrNull;
    final isOAuth = provider?.isOAuthProvider ?? false;
    final postFooter = ref.watch(postFooterProvider).valueOrNull ?? "";
    final clientModeEnabled = ref.watch(clientModeEnabledProvider).valueOrNull ?? false;
    final repoNames = ref.watch(repoNamesProvider).valueOrNull ?? const <String>[];
    final repoIndex = ref.watch(repoIndexProvider).valueOrNull ?? 0;
    final repoName = repoIndex >= 0 && repoIndex < repoNames.length ? repoNames[repoIndex] : context.t.settings;
    final hasDirectory = gitDirPath?.$2 != null;
    return UiPage(
      title: repoName,
      onBack: () => Navigator.of(context).canPop() ? Navigator.pop(context) : null,
      child: ListView(
        key: Key('settings'),
        padding: EdgeInsets.only(left: spaceMD, right: spaceMD, bottom: spaceXL),
        children: [
          UiModeToggle(
            clientModeEnabled: clientModeEnabled,
            onChanged: (value) => ref.read(clientModeEnabledProvider.notifier).set(value),
          ),
          UiSectionLabel(context.t.connectionSection),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: RemoteSelectorButton(onReload: _reloadRemote)),
                SizedBox(width: spaceXS),
                RepoAuthButton(onAuthChanged: _onAuthChanged),
              ],
            ),
          ),
          SizedBox(height: spaceXS),
          UiLabeledField(
            label: context.t.directory,
            value: hasDirectory ? _directoryLabel(gitDirPath!.$2) : context.t.repoNotFound,
            valueColor: hasDirectory ? null : context.colours.secondaryLight,
            leading: FaIcon(FontAwesomeIcons.solidFolderOpen, size: textLG, color: context.colours.primaryLight),
            onTap: () => _openDirectorySheet(hasDirectory, repoName),
            trailing: Padding(
              padding: EdgeInsets.only(right: spaceXS),
              child: FaIcon(FontAwesomeIcons.chevronRight, size: textMD, color: context.colours.secondaryLight),
            ),
          ),
          if (gitDirPath != null) ...[
            SizedBox(height: spaceXS),
            FutureBuilder(
              future: getDisableSsl,
              builder: (context, snapshot) {
                final disabled = snapshot.data ?? false;
                return UiSettingsRow(
                  icon: FontAwesomeIcons.lock,
                  title: context.t.disableSsl,
                  subtitle: context.t.disableSslDescription,
                  iconColour: disabled ? context.colours.tertiaryWarning : null,
                  onTap: () => _setDisableSsl(!disabled),
                  trailing: UiSettingsSwitch(value: disabled, onChanged: _setDisableSsl),
                );
              },
            ),
          ],
          RepoSyncSettings(),
          if (isOAuth) ...[UiSectionLabel(context.t.oauthFeaturesSection), _postFooterRow(context, postFooter)],
          UiSectionLabel(context.t.commitSectionTitle),
          _authorRow(context, authorName, authorEmail),
          _syncMessageRow(context, syncMessage),
          _commitSigningRow(context),
          if (gitDirPath != null) ...[
            UiSectionLabel(context.t.filesSection),
            UiSettingsRow(
              icon: FontAwesomeIcons.eyeSlash,
              title: context.t.gitIgnoreExcludeTitle,
              subtitle: _ignorePatternSubtitle(context),
              onTap: _openIgnoreFilesSheet,
            ),
            UiSettingsRow(
              icon: FontAwesomeIcons.linkSlash,
              title: context.t.untrackAll,
              subtitle: context.t.untrackAllDescription,
              iconColour: context.colours.tertiaryWarning,
              onTap: unstaging ? null : _confirmUntrackAll,
              trailing: unstaging
                  ? SizedBox(
                      height: textMD,
                      width: textMD,
                      child: CircularProgressIndicator(color: context.colours.primaryLight),
                    )
                  : null,
            ),
          ],
          UiSectionLabel(context.t.dangerZone),
          UiSettingsRow(
            icon: FontAwesomeIcons.trash,
            title: context.t.removeFromGitSync,
            subtitle: context.t.removeFromGitSyncSubtitle,
            iconColour: context.colours.tertiaryNegative,
            onTap: repoNames.length > 1 ? _removeRepository : null,
          ),
        ],
      ),
    );
  }
}

@pragma('vm:entry-point')
Route<String?> createSettingsMainRoute(BuildContext context, Object? args) {
  final argsMap = (args as Map).cast<String, dynamic>();

  return PageRouteBuilder<String?>(
    settings: const RouteSettings(name: settings_main),
    pageBuilder: (context, animation, secondaryAnimation) =>
        ShowCaseWidget(builder: (context) => SettingsMain(showcaseAuthorDetails: argsMap["showcaseAuthorDetails"] == true)),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
