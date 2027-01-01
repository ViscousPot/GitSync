import 'dart:async';
import 'dart:io';

import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/auth/auth_profile_manager.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/settings_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/api/manager/storage_migrations.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/repo_summary.dart';
import 'package:GitSync/ui/component/auth_method_icon.dart';
import 'package:GitSync/ui/component/branch_picker.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/auth_profiles_sheet.dart';
import 'package:GitSync/ui/dialog/auth_sheet.dart';
import 'package:GitSync/ui/dialog/confirm_clone_overwrite.dart' as ConfirmCloneOverwriteDialog;
import 'package:GitSync/ui/dialog/error_sheet.dart' as ErrorSheetDialog;
import 'package:GitSync/ui/dialog/info_dialog.dart' as InfoDialog;
import 'package:GitSync/ui/dialog/prompt_disable_ssl.dart' as PromptDisableSslDialog;
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:wakelock_plus/wakelock_plus.dart';

class AddRepoSelection {
  const AddRepoSelection({required this.name, this.cloneUrl = '', this.owner = '', this.localFolder, this.defaultBranch});

  final String name;
  final String cloneUrl;
  final String owner;
  final String? localFolder;
  final String? defaultBranch;

  bool get isLocal => localFolder != null;
}

enum _AddRepoTab { repos, url, local }

Future<bool?> showAddRepositorySheet(BuildContext context, {bool setup = false, String? replacing, bool preferLocal = false}) =>
    showUiSheet<bool>(
      context,
      builder: (_) => AddRepositorySheet(setup: setup, replacing: replacing, preferLocal: preferLocal),
    );

Future<bool?> showAddRepositoryOptionsSheet(
  BuildContext context, {
  required AddRepoSelection repo,
  bool setup = false,
  String? replacing,
  bool addNew = false,
  AuthProfile? profile,
}) => showUiSheet<bool>(
  context,
  builder: (_) => AddRepositoryOptionsSheet(repo: repo, setup: setup, replacing: replacing, addNew: addNew, profile: profile),
);

String? _urlKind(String url) {
  final value = url.trim();
  if (value.isEmpty) return null;
  if (RegExp(r'^(ssh://|[\w.-]+@[\w.-]+:)').hasMatch(value)) return 'SSH';
  if (RegExp(r'^https?://[\w.-]+/.+').hasMatch(value)) return 'HTTPS';
  return '';
}

String _ownerFromUrl(String url) {
  var value = url.trim();
  final ssh = RegExp(r'^[^@]+@[^:]+:(.+)$').firstMatch(value);
  if (ssh != null) {
    value = ssh.group(1)!;
  } else {
    final uri = Uri.tryParse(value);
    if (uri != null && uri.path.isNotEmpty) value = uri.path;
  }
  value = value.replaceAll(RegExp(r'^/+'), '').replaceAll(RegExp(r'\.git$'), '');
  final parts = value.split('/').where((part) => part.isNotEmpty).toList();
  return parts.length > 1 ? parts.sublist(0, parts.length - 1).join('/') : '';
}

String _nestedPath(String base, String name) {
  if (Platform.isIOS) {
    final bookmarkParts = base.split(conflictSeparator);
    final bookmark = bookmarkParts.first;
    final pathSuffix = base.contains(conflictSeparator) ? bookmarkParts.last : "";
    return "$bookmark$conflictSeparator${pathSuffix.isEmpty ? name : "$pathSuffix/$name"}";
  }
  return "$base/$name";
}

class AddRepositorySheet extends ConsumerStatefulWidget {
  const AddRepositorySheet({super.key, this.setup = false, this.replacing, this.preferLocal = false});

  final bool setup;
  final String? replacing;
  final bool preferLocal;

  @override
  ConsumerState<AddRepositorySheet> createState() => _AddRepositorySheetState();
}

class _AddRepositorySheetState extends ConsumerState<AddRepositorySheet> {
  final _searchController = TextEditingController();
  final _urlController = TextEditingController();
  final _reposScrollController = ScrollController();
  final List<RepoSummary> _repos = [];

  AuthProfile? _profile;
  bool _authLoaded = false;
  _AddRepoTab _tab = _AddRepoTab.url;
  bool _loadingRepos = false;
  bool _loadingMore = false;
  bool _hasRepos = false;
  int _searchGeneration = 0;
  Function()? _loadNextRepos;
  bool get _canBrowse => _profile?.provider.isOAuthProvider == true;
  bool get _addNew => !widget.setup && widget.replacing == null;

  @override
  void initState() {
    super.initState();
    _reposScrollController.addListener(_reposScrollListener);
    _initAuth();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _urlController.dispose();
    _reposScrollController.dispose();
    super.dispose();
  }

  Future<void> _initAuth() async {
    await ref.read(authProfilesProvider.future);
    final profile = await uiSettingsManager.getActiveAuthProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _authLoaded = true;
      _tab = widget.preferLocal
          ? _AddRepoTab.local
          : (profile?.provider.isOAuthProvider == true ? _AddRepoTab.repos : _AddRepoTab.url);
    });
    if (_canBrowse) await _searchRepos('');
  }

  Future<void> _openAuth() async {
    await ref.read(authProfilesProvider.future);
    if (!mounted) return;
    final profiles = ref.read(authProfilesProvider).valueOrNull ?? const <AuthProfile>[];
    AuthProfile? selected;
    if (profiles.isEmpty) {
      final draft = await showAuthSheet(context);
      if (draft == null || !mounted) return;
      selected = await ref.read(authProfilesProvider.notifier).addOrReuse(draft);
    } else {
      selected = await showAuthProfilePicker(context, selectedProfileId: _profile?.id);
    }
    if (selected == null || !mounted) return;
    final profile = selected;
    if (!_addNew) {
      final remoteNames = await uiSettingsManager.getStringList(StorageKey.setman_remotes);
      var activeRemote = await uiSettingsManager.getRemote();
      if (activeRemote.isEmpty) activeRemote = remoteNames.isNotEmpty ? remoteNames.first : 'origin';
      await ref
          .read(authProfilesProvider.notifier)
          .assignToCurrentRepo(profile, allRemotes: true, remoteNames: remoteNames, activeRemote: activeRemote);
      if (profile.username.isNotEmpty && (await uiSettingsManager.getAuthorName()).isEmpty) {
        await uiSettingsManager.setStringNullable(StorageKey.setman_authorName, profile.username);
      }
      if (profile.email.isNotEmpty && (await uiSettingsManager.getAuthorEmail()).isEmpty) {
        await uiSettingsManager.setStringNullable(StorageKey.setman_authorEmail, profile.email);
      }
    }
    if (!mounted) return;
    setState(() {
      _profile = profile;
      if (widget.preferLocal) {
        _tab = _AddRepoTab.local;
      } else if (profile.provider.isOAuthProvider) {
        if (_tab == _AddRepoTab.url && _urlController.text.isEmpty) _tab = _AddRepoTab.repos;
      } else {
        _tab = _AddRepoTab.url;
      }
    });
    if (profile.provider.isOAuthProvider) {
      await _searchRepos('');
    } else {
      _clearRepos();
    }
  }

  Future<void> _searchRepos(String searchString) async {
    final generation = ++_searchGeneration;
    _loadNextRepos = null;
    _repos.clear();
    _loadingMore = false;
    _hasRepos = false;
    _loadingRepos = true;
    if (mounted) setState(() {});
    final profile = _profile;
    if (profile == null || !profile.provider.isOAuthProvider) {
      if (mounted) setState(() => _loadingRepos = false);
      return;
    }
    final manager = GitProviderManager.getGitProviderManager(profile.provider, profile.scopedOauth);
    if (manager == null) {
      if (mounted) setState(() => _loadingRepos = false);
      return;
    }
    final accessToken = (await uiSettingsManager.getGitHttpAuthCredentialsForProfile(profile)).$2;
    if (!mounted || generation != _searchGeneration) return;
    await manager.getRepos(
      accessToken,
      searchString,
      (repos) {
        if (!mounted || generation != _searchGeneration) return;
        _loadingRepos = false;
        _loadingMore = false;
        _hasRepos = true;
        for (final repo in repos) {
          if (_repos.every((existing) => existing.cloneUrl != repo.cloneUrl)) _repos.add(repo);
        }
        setState(() {});
      },
      (callback) {
        if (!mounted || generation != _searchGeneration) return;
        _loadNextRepos = callback;
      },
    );
    if (!mounted || generation != _searchGeneration) return;
    if (_loadingRepos) {
      setState(() {
        _loadingRepos = false;
        _hasRepos = true;
      });
    }
  }

  void _clearRepos() {
    _searchGeneration++;
    _loadNextRepos = null;
    _repos.clear();
    _loadingRepos = false;
    _loadingMore = false;
    _hasRepos = false;
    if (mounted) setState(() {});
  }

  void _reposScrollListener() {
    if (!_reposScrollController.hasClients || _loadingMore || _loadNextRepos == null) return;
    if (_reposScrollController.position.extentAfter > 200) return;
    final next = _loadNextRepos!;
    _loadNextRepos = null;
    _loadingMore = true;
    setState(() {});
    next();
  }

  void _onSearchChanged(String value) {
    debounce('add_repo_search_string', 500, () {
      if (mounted) _searchRepos(value);
    });
  }

  Future<void> _select(AddRepoSelection repo) async {
    FocusScope.of(context).unfocus();
    final completed = await showAddRepositoryOptionsSheet(
      context,
      repo: repo,
      setup: widget.setup,
      replacing: widget.replacing,
      addNew: _addNew,
      profile: _profile,
    );
    if (completed == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _chooseLocalFolder() async {
    String? selectedDirectory;
    if (await requestStoragePerm()) selectedDirectory = await pickDirectory();
    if (selectedDirectory == null || !mounted) return;
    await _select(AddRepoSelection(name: repoNameFromDirectory(selectedDirectory) ?? context.t.repoSheetLocalFolder, localFolder: selectedDirectory));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final insets = media.viewInsets.bottom;
    final landscape = media.orientation == Orientation.landscape;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: (media.size.height - insets) * (landscape ? 0.92 : 0.85),
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: Padding(
              padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM),
              child: Column(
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
                  Text(
                    widget.replacing != null
                        ? context.t.changeRepositorySheetTitle
                        : widget.setup
                        ? context.t.setUpRepositorySheetTitle
                        : context.t.addRepositorySheetTitle,
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: spaceXXXS),
                  Text(
                    widget.replacing != null
                        ? sprintf(context.t.changeRepositorySheetSubtitle, [widget.replacing])
                        : widget.setup
                        ? context.t.setUpRepositorySheetSubtitle
                        : context.t.addRepositorySheetSubtitle,
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                  ),
                  SizedBox(height: spaceMD),
                  _authRow(context),
                  SizedBox(height: spaceSM),
                  _tabs(context),
                  SizedBox(height: spaceMD),
                  Expanded(
                    child: !_authLoaded
                        ? Center(child: CircularProgressIndicator(color: context.colours.primaryLight))
                        : switch (_tab) {
                            _AddRepoTab.repos => _canBrowse ? _reposTab(context) : _signInCard(context),
                            _AddRepoTab.url => _urlTab(context),
                            _AddRepoTab.local => _localTab(context),
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authRow(BuildContext context) {
    final profile = _profile;
    final signedIn = profile != null;
    final label = !_authLoaded
        ? context.t.loadingElipsis
        : signedIn
        ? profile.label
        : context.t.repoSheetNoAuth;
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _authLoaded ? _openAuth : null,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
          child: Row(
            children: [
              SizedBox(
                width: textLG,
                child: Center(
                  child: signedIn
                      ? authMethodIcon(context, provider: profile.provider, scopedOauth: profile.scopedOauth, size: textMD)
                      : FaIcon(FontAwesomeIcons.solidCircleXmark, size: textMD, color: context.colours.tertiaryLight),
                ),
              ),
              SizedBox(width: spaceSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t.auth, style: uiTinyLabelStyle(context)),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: signedIn ? context.colours.primaryLight : context.colours.secondaryLight,
                        fontSize: textSM,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (_authLoaded) ...[
                SizedBox(width: spaceXS),
                Text(
                  (signedIn ? context.t.change : context.t.repoSheetSignIn).toUpperCase(),
                  style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXXS, fontWeight: FontWeight.w900),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabs(BuildContext context) {
    Widget segment(_AddRepoTab tab, String label, FaIconData icon) {
      final selected = _tab == tab;
      return Expanded(
        child: TextButton.icon(
          onPressed: () => setState(() => _tab = tab),
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryDark : Colors.transparent),
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM, horizontal: spaceXS)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
          ),
          icon: FaIcon(icon, size: textSM, color: selected ? context.colours.primaryLight : context.colours.tertiaryLight),
          label: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? context.colours.primaryLight : context.colours.tertiaryLight,
              fontSize: textXS,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(spaceXXXS),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Row(
        children: [
          segment(_AddRepoTab.repos, context.t.browse, FontAwesomeIcons.magnifyingGlass),
          SizedBox(width: spaceXXXS),
          segment(_AddRepoTab.url, context.t.repoSheetUrlTab, FontAwesomeIcons.link),
          SizedBox(width: spaceXXXS),
          segment(_AddRepoTab.local, context.t.repoSheetLocalTab, FontAwesomeIcons.solidFolderOpen),
        ],
      ),
    );
  }

  Widget _reposTab(BuildContext context) {
    final repos = List<RepoSummary>.from(_repos);
    final countLabel = sprintf(context.t.repoSheetRepositoriesCount, [repos.length]);
    final account = _profile?.account ?? '';
    final header = account.isEmpty ? countLabel : '$countLabel · $account';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          contextMenuBuilder: globalContextMenuBuilder,
          controller: _searchController,
          onChanged: _onSearchChanged,
          maxLines: 1,
          style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            hintText: context.t.repoSheetSearchRepos,
            hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
            filled: true,
            fillColor: context.colours.secondaryDark,
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: spaceSM, right: spaceXS),
              child: FaIcon(FontAwesomeIcons.magnifyingGlass, size: textMD, color: context.colours.secondaryLight),
            ),
            prefixIconConstraints: BoxConstraints(minWidth: textMD, minHeight: textMD),
            suffixIcon: IconButton(
              padding: EdgeInsets.symmetric(horizontal: spaceSM),
              style: ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              constraints: BoxConstraints(),
              onPressed: () => InfoDialog.showDialog(context, context.t.repoSearchLimits, context.t.repoSearchLimitsDescription),
              visualDensity: VisualDensity.compact,
              icon: FaIcon(FontAwesomeIcons.circleInfo, color: context.colours.secondaryLight, size: textMD),
            ),
            suffixIconConstraints: BoxConstraints(minWidth: textMD, minHeight: textMD),
            border: OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusMD), borderSide: BorderSide.none),
            contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
            isDense: true,
          ),
        ),
        SizedBox(height: spaceSM),
        Padding(
          padding: EdgeInsets.only(left: spaceXXXS, bottom: spaceXS),
          child: Text(header.toUpperCase(), style: uiTinyLabelStyle(context)),
        ),
        Expanded(
          child: _loadingRepos && !_hasRepos
              ? Center(child: CircularProgressIndicator(color: context.colours.primaryLight))
              : repos.isEmpty
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(spaceMD),
                    child: Text(
                      _hasRepos ? context.t.repoSheetNoReposFound : '',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                    ),
                  ),
                )
              : ListView.separated(
                  controller: _reposScrollController,
                  padding: EdgeInsets.only(bottom: spaceMD),
                  itemCount: repos.length + (_loadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => SizedBox(height: spaceXS),
                  itemBuilder: (context, index) {
                    if (index >= repos.length) {
                      return Padding(
                        padding: EdgeInsets.all(spaceXS),
                        child: Center(
                          child: SizedBox(
                            width: textLG,
                            height: textLG,
                            child: CircularProgressIndicator(strokeWidth: 2, color: context.colours.primaryLight),
                          ),
                        ),
                      );
                    }
                    return _repoRow(context, repos[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _repoRow(BuildContext context, RepoSummary repo) {
    final owner = repo.owner.isNotEmpty ? repo.owner : _ownerFromUrl(repo.cloneUrl);
    final description = repo.description?.trim();
    final pills = <Widget>[
      if (repo.defaultBranch != null && repo.defaultBranch!.isNotEmpty) _repoPill(context, repo.defaultBranch!, icon: FontAwesomeIcons.codeBranch),
      if (repo.sizeKb != null && repo.sizeKb! > 0) _repoPill(context, '${(repo.sizeKb! / 1024).ceil()} MB'),
      if (repo.updatedAt != null) _repoPill(context, _relativeUpdated(repo.updatedAt!), icon: FontAwesomeIcons.clock),
    ];
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _select(AddRepoSelection(name: repo.name, cloneUrl: repo.cloneUrl, owner: owner, defaultBranch: repo.defaultBranch)),
        child: Padding(
          padding: EdgeInsets.all(spaceSM),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                if (owner.isNotEmpty)
                                  TextSpan(
                                    text: '$owner/',
                                    style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.w500),
                                  ),
                                TextSpan(
                                  text: repo.name,
                                  style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: textMD),
                          ),
                        ),
                        if (repo.isPrivate) ...[
                          SizedBox(width: spaceXXS),
                          FaIcon(FontAwesomeIcons.lock, size: textSM, color: context.colours.tertiaryLight),
                        ],
                      ],
                    ),
                    if (description != null && description.isNotEmpty) ...[
                      SizedBox(height: spaceXXXXS),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                      ),
                    ],
                    if (pills.isNotEmpty) ...[SizedBox(height: spaceXXS), Wrap(spacing: spaceXXXS, runSpacing: spaceXXXS, children: pills)],
                  ],
                ),
              ),
              SizedBox(width: spaceSM),
              FaIcon(FontAwesomeIcons.chevronRight, size: textSM, color: context.colours.tertiaryLight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _repoPill(BuildContext context, String text, {FaIconData? icon}) => Container(
    padding: EdgeInsets.symmetric(horizontal: spaceXS, vertical: spaceXXXXS),
    decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[FaIcon(icon, size: textSM, color: context.colours.secondaryLight), SizedBox(width: spaceXXXS)],
        Text(
          text.toUpperCase(),
          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );

  String _relativeUpdated(DateTime date) {
    final formatted = timeago.format(date, locale: 'en_short');
    return formatted == 'now' ? formatted : '$formatted ago';
  }

  Widget _signInCard(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: Container(
      padding: EdgeInsets.all(spaceMD),
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t.repoSheetSignInToBrowseTitle,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: spaceXXXS),
          Text(
            context.t.repoSheetSignInToBrowseBody,
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
          ),
          SizedBox(height: spaceMD),
          Row(
            children: [
              Expanded(
                child: _sheetButton(
                  context,
                  context.t.repoSheetUseUrl,
                  icon: FontAwesomeIcons.link,
                  background: context.colours.tertiaryDark,
                  foreground: context.colours.primaryLight,
                  onPressed: () => setState(() => _tab = _AddRepoTab.url),
                ),
              ),
              SizedBox(width: spaceXS),
              Expanded(
                child: _sheetButton(
                  context,
                  context.t.repoSheetSignIn,
                  icon: FontAwesomeIcons.key,
                  background: context.colours.tertiaryInfo,
                  foreground: context.colours.primaryDark,
                  onPressed: _openAuth,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _urlTab(BuildContext context) {
    final kind = _urlKind(_urlController.text);
    final valid = kind != null && kind.isNotEmpty;
    final mismatch = kind == 'SSH' && _canBrowse;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            contextMenuBuilder: globalContextMenuBuilder,
            controller: _urlController,
            onChanged: (_) => setState(() {}),
            maxLines: 1,
            keyboardType: TextInputType.url,
            autocorrect: false,
            enableSuggestions: false,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
            decoration: InputDecoration(
              hintText: context.t.gitRepoUrlHint,
              hintStyle: TextStyle(color: context.colours.tertiaryLight, fontSize: textMD),
              filled: true,
              fillColor: context.colours.secondaryDark,
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: spaceSM, right: spaceXS),
                child: FaIcon(FontAwesomeIcons.link, size: textMD, color: context.colours.secondaryLight),
              ),
              prefixIconConstraints: BoxConstraints(minWidth: textMD, minHeight: textMD),
              border: OutlineInputBorder(borderRadius: BorderRadius.all(cornerRadiusMD), borderSide: BorderSide.none),
              contentPadding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM),
              isDense: true,
            ),
          ),
          SizedBox(height: spaceXS),
          if (kind != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXXXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FaIcon(
                    !valid
                        ? FontAwesomeIcons.circleXmark
                        : mismatch
                        ? FontAwesomeIcons.triangleExclamation
                        : FontAwesomeIcons.solidCircleCheck,
                    size: textSM,
                    color: !valid
                        ? context.colours.tertiaryNegative
                        : mismatch
                        ? context.colours.tertiaryWarning
                        : context.colours.primaryPositive,
                  ),
                  SizedBox(width: spaceXS),
                  Expanded(
                    child: Text(
                      !valid
                          ? context.t.repoSheetUrlInvalid
                          : mismatch
                          ? context.t.repoSheetUrlSshMismatch
                          : sprintf(context.t.repoSheetUrlKind, [kind]),
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceXXXS),
              child: Text(
                context.t.repoSheetUrlEmptyHint,
                style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM),
              ),
            ),
          SizedBox(height: spaceMD),
          _sheetButton(
            context,
            context.t.repoSheetContinue,
            icon: FontAwesomeIcons.arrowRight,
            background: valid ? context.colours.primaryPositive : context.colours.tertiaryDark,
            foreground: valid ? context.colours.primaryDark : context.colours.tertiaryLight,
            onPressed: valid
                ? () => _select(
                    AddRepoSelection(
                      name: repoNameFromRemoteUrl(_urlController.text) ?? 'repository',
                      cloneUrl: _urlController.text.trim(),
                      owner: _ownerFromUrl(_urlController.text),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _localTab(BuildContext context) {
    final setup = widget.setup;
    final signedIn = _profile != null;
    final title = setup ? context.t.repoSheetLocalSetupTitle : context.t.repoSheetLocalOpenTitle;
    final body = setup
        ? signedIn
              ? context.t.repoSheetLocalSetupBodySignedIn
              : context.t.repoSheetLocalSetupBody
        : context.t.repoSheetLocalOpenBody;
    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          padding: EdgeInsets.all(spaceMD),
          decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FaIcon(FontAwesomeIcons.solidFolderOpen, size: textLG, color: context.colours.secondaryLight),
              SizedBox(height: spaceSM),
              Text(
                title,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: spaceXXXS),
              Text(
                body,
                style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
              ),
              SizedBox(height: spaceMD),
              _sheetButton(
                context,
                context.t.repoSheetChooseFolder,
                icon: FontAwesomeIcons.solidFolderOpen,
                background: context.colours.tertiaryInfo,
                foreground: context.colours.primaryDark,
                onPressed: _chooseLocalFolder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddRepositoryOptionsSheet extends ConsumerStatefulWidget {
  const AddRepositoryOptionsSheet({
    super.key,
    required this.repo,
    this.setup = false,
    this.replacing,
    this.addNew = false,
    this.profile,
  });

  final AddRepoSelection repo;
  final bool setup;
  final String? replacing;
  final bool addNew;
  final AuthProfile? profile;

  @override
  ConsumerState<AddRepositoryOptionsSheet> createState() => _AddRepositoryOptionsSheetState();
}

class _AddRepositoryOptionsSheetState extends ConsumerState<AddRepositoryOptionsSheet> {
  String? _selectedDirectory;
  bool _createSubfolder = true;
  bool _shallow = false;
  int _depth = 1;
  bool _more = false;
  bool _bare = false;
  bool _preparingClone = false;
  bool _cloning = false;
  double _cloneProgress = 0;
  String _cloneTask = '';
  StreamSubscription? _taskSub;
  StreamSubscription? _progressSub;

  String? _localFolder;
  bool? _isLocalGit;
  bool _submittingLocal = false;
  String? _stagedName;
  SettingsManager? _stagedManager;
  bool _stagedCommitted = false;
  Future<SettingsManager>? _stagedFuture;
  List<String> _branches = const [];
  String? _defaultBranch;
  String? _selectedBranch;
  bool _branchesLoaded = false;

  bool get _cloneBusy => _preparingClone || _cloning;

  @override
  void initState() {
    super.initState();
    _defaultBranch = widget.repo.defaultBranch;
    _localFolder = widget.repo.localFolder;
    if (_localFolder != null) {
      _checkLocalGit();
    } else {
      _loadBranches();
    }
  }

  @override
  void dispose() {
    _cleanupStaged();
    _taskSub?.cancel();
    _progressSub?.cancel();
    super.dispose();
  }

  void _cleanupStaged() {
    if (_stagedCommitted) return;
    final pending = _stagedFuture;
    if (pending == null && _stagedName == null) return;
    unawaited(() async {
      if (pending != null) {
        try {
          await pending;
        } catch (_) {}
      }
      final name = _stagedName;
      if (name != null && !_stagedCommitted) await clearRepoNamespace(name);
    }());
  }

  Future<SettingsManager> _ensureStaged() {
    final existing = _stagedManager;
    if (existing != null) return Future.value(existing);
    return _stagedFuture ??= _prepareStaged();
  }

  Future<SettingsManager> _prepareStaged() async {
    final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
    var name = widget.repo.name.trim();
    if (name.isEmpty) name = 'repository';
    while (names.contains(name)) {
      name = "${name}_alt";
    }
    _stagedName = name;
    final manager = SettingsManager.forRepoName(name);
    final profile = widget.profile;
    if (profile != null) {
      await AuthProfileManager.assignToRepo(manager, profile, allRemotes: true, remoteNames: const [], activeRemote: 'origin');
      if (profile.username.isNotEmpty && (await manager.getAuthorName()).isEmpty) {
        await manager.setStringNullable(StorageKey.setman_authorName, profile.username);
      }
      if (profile.email.isNotEmpty && (await manager.getAuthorEmail()).isEmpty) {
        await manager.setStringNullable(StorageKey.setman_authorEmail, profile.email);
      }
    }
    _stagedManager = manager;
    return manager;
  }

  Future<void> _commitStaged() async {
    final stagedName = _stagedName;
    if (stagedName == null) return;
    final names = List<String>.from(await repoManager.getStringList(StorageKey.repoman_repoNames));
    var target = stagedName;
    while (names.contains(target)) {
      target = "${target}_alt";
    }
    if (target != stagedName) {
      await renameRepoNamespace(stagedName, target);
      _stagedName = target;
    }
    names.add(target);
    await repoManager.setStringList(StorageKey.repoman_repoNames, names);
    await repoManager.setInt(StorageKey.repoman_repoIndex, names.length - 1);
    await uiSettingsManager.reinit();
    ref.invalidate(gitDirPathProvider);
    ref.invalidate(repoNamesProvider);
    ref.invalidate(sidebarRepoProvider);
    _stagedCommitted = true;
  }

  String? get _targetPath {
    final base = _selectedDirectory;
    if (base == null) return null;
    return _createSubfolder ? _nestedPath(base, widget.repo.name) : base;
  }

  Future<void> _loadBranches() async {
    if (widget.repo.owner.isEmpty) {
      if (mounted) setState(() => _branchesLoaded = true);
      return;
    }
    try {
      final profile = await uiSettingsManager.getActiveAuthProfile();
      if (profile == null || !profile.provider.isOAuthProvider) {
        if (mounted) setState(() => _branchesLoaded = true);
        return;
      }
      final manager = GitProviderManager.getGitProviderManager(profile.provider, profile.scopedOauth);
      if (manager == null) {
        if (mounted) setState(() => _branchesLoaded = true);
        return;
      }
      final token = (await uiSettingsManager.getGitHttpAuthCredentialsForProfile(profile)).$2;
      final result = await manager.getRepoBranches(token, widget.repo.owner, widget.repo.name);
      if (!mounted) return;
      setState(() {
        _branches = result.$1.where((branch) => branch.isNotEmpty).toList();
        _defaultBranch = result.$2 ?? _defaultBranch;
        _selectedBranch = _defaultBranch ?? (_branches.isNotEmpty ? _branches.first : _selectedBranch);
        _branchesLoaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _branchesLoaded = true);
    }
  }

  Future<void> _pickBranch() async {
    if (_branches.isEmpty) return;
    final branch = await showBranchSheet(
      context,
      title: context.t.branchesSheetTitle,
      branches: _branches,
      defaultBranch: _defaultBranch,
      selected: _selectedBranch,
    );
    if (branch != null && mounted) setState(() => _selectedBranch = branch);
  }

  Future<void> _pickCloneFolder() async {
    String? selectedDirectory;
    if (await requestStoragePerm()) selectedDirectory = await pickDirectory();
    if (selectedDirectory == null || !mounted) return;
    setState(() => _selectedDirectory = selectedDirectory);
  }

  Future<void> _pickLocalFolder() async {
    String? selectedDirectory;
    if (await requestStoragePerm()) selectedDirectory = await pickDirectory();
    if (selectedDirectory == null || !mounted) return;
    setState(() {
      _localFolder = selectedDirectory;
      _isLocalGit = null;
    });
    await _checkLocalGit();
  }

  Future<void> _checkLocalGit() async {
    final dir = _localFolder;
    if (dir == null) return;
    bool? isGit;
    try {
      isGit = await useDirectory<bool>(dir, (_) async {}, (path) async => GitManager.isGitDir(path));
    } catch (_) {
      isGit = false;
    }
    if (!mounted || _localFolder != dir) return;
    setState(() => _isLocalGit = isGit ?? false);
  }

  Future<void> _renameReplacingContainer() async {
    if (!widget.setup && widget.replacing == null) return;
    try {
      final index = await repoManager.getInt(StorageKey.repoman_repoIndex);
      final oldName = await repoManager.getRepoName(index);
      final target = await syncRepoName(repoIndex: index, preferredName: widget.repo.name);
      if (target != null && target != oldName) {
        ref.invalidate(repoNamesProvider);
        ref.invalidate(sidebarRepoProvider);
      }
    } catch (_) {}
  }

  Future<void> _useLocalFolder() async {
    final dir = _localFolder;
    if (dir == null || _submittingLocal) return;
    setState(() => _submittingLocal = true);
    var completed = false;
    try {
      final staged = widget.addNew ? await _ensureStaged() : null;
      final isRepo = await validateOrInitGitDir(context, dir, manager: staged);
      if (!isRepo || !mounted) return;
      if (staged != null) {
        final submodules = await setGitDirPathGetSubmodules(context, dir, ref, manager: staged, handleSubmodules: false);
        await _commitStaged();
        if (!mounted) return;
        await handleSubmoduleContainers(context, submodules, ref);
      } else {
        await _renameReplacingContainer();
        await setGitDirPathGetSubmodules(context, dir, ref);
      }
      await repoManager.setOnboardingStep(4);
      if (!mounted) return;
      completed = true;
      Navigator.of(context).pop(true);
    } finally {
      if (!completed && mounted) setState(() => _submittingLocal = false);
    }
  }

  Future<void> _beginClone() async {
    if (_cloneBusy) return;
    final target = _targetPath;
    if (target == null) return;
    setState(() => _preparingClone = true);
    try {
      if (_createSubfolder) {
        await useDirectory(target, (_) async {}, (path) async {
          final dir = Directory(path);
          if (!await dir.exists()) await dir.create();
        }, true);
      }
      final isEmpty = await useDirectory<bool>(target, (_) async {}, (path) async {
        final dir = Directory(path);
        return await dir.exists() && (await dir.list().isEmpty);
      });
      if (!mounted) return;
      if (isEmpty == true) {
        await _runClone(target);
      } else {
        await ConfirmCloneOverwriteDialog.showDialog(
          context,
          () async {
            await runGitOperation(LogType.DiscardDir, (event) => event, {"dirPath": target});
          },
          () async {
            if (!mounted) return;
            await _runClone(target);
          },
        );
      }
    } finally {
      if (mounted && !_cloning) setState(() => _preparingClone = false);
    }
  }

  Future<void> _runClone(String target) async {
    if (!mounted || _cloning) return;
    setState(() {
      _cloning = true;
      _preparingClone = false;
      _cloneProgress = 0;
      _cloneTask = '';
    });
    WakelockPlus.enable();
    _taskSub = FlutterBackgroundService().on("cloneTaskCallback").listen((event) {
      if (!mounted || event == null) return;
      setState(() => _cloneTask = '${event["task"] ?? ""}');
    });
    _progressSub = FlutterBackgroundService().on("cloneProgressCallback").listen((event) {
      if (!mounted || event == null) return;
      final value = ((event["progress"] as num?)?.toDouble() ?? 0) / 100.0;
      setState(() => _cloneProgress = value.clamp(0.0, 1.0));
    });
    String? result;
    SettingsManager? staged;
    try {
      if (widget.addNew) staged = await _ensureStaged();
      result = await runGitOperation<String?>(LogType.Clone, (event) => event?["result"] as String?, {
        "repoUrl": widget.repo.cloneUrl,
        "repoPath": target,
        "depth": _shallow ? _depth : null,
        "bare": _bare,
        "branch": _selectedBranch,
        if (staged != null) "repoName": _stagedName,
      });
    } catch (e) {
      result = '$e';
    } finally {
      await _taskSub?.cancel();
      _taskSub = null;
      await _progressSub?.cancel();
      _progressSub = null;
      WakelockPlus.disable();
    }
    if (!mounted) return;
    if (result == null) {
      setState(() => _cloneProgress = 1);
      List<String>? submodules;
      if (staged != null) {
        submodules = await setGitDirPathGetSubmodules(context, target, ref, manager: staged, handleSubmodules: false);
        await _commitStaged();
      } else {
        await _renameReplacingContainer();
        await setGitDirPathGetSubmodules(context, target, ref);
      }
      if (!mounted) return;
      if (widget.repo.cloneUrl.startsWith("http") && !widget.repo.cloneUrl.startsWith("https")) {
        await PromptDisableSslDialog.showDialog(context, () async {
          await runGitOperation(LogType.SetDisableSsl, (event) => event, {"disable": true});
        });
      }
      if (submodules != null) await handleSubmoduleContainers(context, submodules, ref);
      await repoManager.setOnboardingStep(4);
      if (mounted) Navigator.of(context).pop(true);
    } else {
      setState(() {
        _cloning = false;
        _preparingClone = false;
        _cloneProgress = 0;
        _cloneTask = '';
      });
      await ErrorSheetDialog.showErrorSheet(context, result, null, type: LogType.Clone, time: DateTime.now(), onRetry: () => _runClone(target));
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = widget.repo.isLocal
        ? _localOptions(context)
        : _cloning
        ? _progress(context)
        : _cloneOptions(context);
    final content = Column(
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
        _repoCard(context),
        SizedBox(height: spaceMD),
        Flexible(child: SingleChildScrollView(child: body)),
        SizedBox(height: spaceMD),
        if (!_cloning) widget.repo.isLocal ? _localButton(context) : _cloneButton(context),
      ],
    );
    return PopScope(
      canPop: !_cloning,
      child: GestureDetector(
        onVerticalDragStart: _cloning ? (_) {} : null,
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * (MediaQuery.orientationOf(context) == Orientation.landscape ? 0.94 : 0.88),
            ),
            child: Padding(
              padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceMD),
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  Widget _repoCard(BuildContext context) {
    final repo = widget.repo;
    final initial = repo.name.isNotEmpty ? repo.name.substring(0, 1).toUpperCase() : '?';
    final subtitle = repo.isLocal ? context.t.repoSheetLocalFolder : repo.owner;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusSM)),
          child: Text(
            initial,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.w900),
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
                style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
              ),
              if (subtitle.isNotEmpty) Text(subtitle.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: uiTinyLabelStyle(context)),
            ],
          ),
        ),
      ],
    );
  }

  Color get _fieldColour => context.colours.secondaryDark;

  Widget _section(BuildContext context, String label, List<Widget> children) => Padding(
    padding: EdgeInsets.only(bottom: spaceMD),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(left: spaceXXXS, bottom: spaceXS),
          child: Text(label.toUpperCase(), style: uiTinyLabelStyle(context)),
        ),
        ...children,
      ],
    ),
  );

  Widget _cloneOptions(BuildContext context) {
    final repo = widget.repo;
    final target = _targetPath;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.replacing != null) _replaceNote(context),
        _section(context, context.t.repoSheetLocation, [
          UiLabeledField(
            label: context.t.folder,
            value: target ?? context.t.repoSheetChooseFolder,
            ellipsizeStart: true,
            color: _fieldColour,
            leading: FaIcon(FontAwesomeIcons.solidFolderOpen, size: textMD, color: context.colours.secondaryLight),
            trailing: Padding(
              padding: EdgeInsets.only(right: spaceXS),
              child: Text(
                context.t.change.toUpperCase(),
                style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXXS, fontWeight: FontWeight.w900),
              ),
            ),
            onTap: _pickCloneFolder,
          ),
          SizedBox(height: spaceXS),
          _switchRow(
            context,
            sprintf(context.t.repoSheetCreateFolder, [repo.name]),
            context.t.repoSheetCreateFolderSubtitle,
            _createSubfolder,
            (value) => setState(() => _createSubfolder = value),
          ),
          if (!_createSubfolder && _selectedDirectory != null) ...[
            SizedBox(height: spaceXS),
            _note(context, FontAwesomeIcons.triangleExclamation, context.t.repoSheetDirectFolderWarning, context.colours.tertiaryWarning),
          ],
        ]),
        _section(context, context.t.repoSheetBranch, [
          UiLabeledField(
            label: context.t.repoSheetCheckOut,
            value: !_branchesLoaded ? context.t.loadingElipsis : (_selectedBranch ?? _defaultBranch ?? context.t.defaultBranch),
            color: _fieldColour,
            leading: FaIcon(FontAwesomeIcons.codeBranch, size: textMD, color: context.colours.secondaryLight),
            trailing: Padding(
              padding: EdgeInsets.only(right: spaceXS),
              child: FaIcon(FontAwesomeIcons.caretDown, size: textMD, color: context.colours.secondaryLight),
            ),
            onTap: _branches.isNotEmpty ? _pickBranch : null,
          ),
        ]),
        _section(context, context.t.repoSheetHistory, [
          _segmented(context, [context.t.repoSheetFullHistory, context.t.repoSheetRecentOnly], _shallow ? 1 : 0, (index) {
            setState(() => _shallow = index == 1);
          }),
          if (_shallow) ...[
            SizedBox(height: spaceXS),
            Container(
              padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
              decoration: BoxDecoration(color: _fieldColour, borderRadius: BorderRadius.all(cornerRadiusMD)),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _depth == 1 ? context.t.repoSheetLatestCommitOnly : sprintf(context.t.repoSheetLastCommits, [_depth]),
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    ),
                  ),
                  _stepButton(context, FontAwesomeIcons.minus, _depth > 1 ? () => setState(() => _depth--) : null),
                  SizedBox(
                    width: spaceLG + spaceXS,
                    child: Text(
                      '$_depth',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                    ),
                  ),
                  _stepButton(context, FontAwesomeIcons.plus, () => setState(() => _depth++)),
                ],
              ),
            ),
          ],
          SizedBox(height: spaceXS),
          _helper(context, _shallow ? context.t.repoSheetShallowHelper : context.t.repoSheetFullHistoryHelper),
        ]),
        _more ? _moreSection(context) : _moreToggle(context),
      ],
    );
  }

  Widget _localOptions(BuildContext context) {
    final folder = _localFolder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.replacing != null) _replaceNote(context),
        _section(context, context.t.folder, [
          UiLabeledField(
            label: context.t.repoSheetLocation,
            value: folder ?? context.t.repoSheetChooseFolder,
            ellipsizeStart: true,
            color: _fieldColour,
            leading: FaIcon(FontAwesomeIcons.solidFolderOpen, size: textMD, color: context.colours.secondaryLight),
            trailing: Padding(
              padding: EdgeInsets.only(right: spaceXS),
              child: Text(
                context.t.change.toUpperCase(),
                style: TextStyle(color: context.colours.tertiaryInfo, fontSize: textXXS, fontWeight: FontWeight.w900),
              ),
            ),
            onTap: _pickLocalFolder,
          ),
          SizedBox(height: spaceXS),
          if (folder != null)
            if (_isLocalGit == null)
              Row(
                children: [
                  SizedBox(
                    width: textSM,
                    height: textSM,
                    child: CircularProgressIndicator(strokeWidth: 2, color: context.colours.primaryLight),
                  ),
                  SizedBox(width: spaceXS),
                  Text(
                    context.t.loadingElipsis,
                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM),
                  ),
                ],
              )
            else if (_isLocalGit == true)
              _note(context, FontAwesomeIcons.solidCircleCheck, context.t.repoSheetGitRepoFound, context.colours.primaryPositive)
            else
              _note(context, FontAwesomeIcons.circleInfo, context.t.repoSheetLocalNotGit, context.colours.tertiaryInfo),
        ]),
      ],
    );
  }

  Widget _replaceNote(BuildContext context) {
    final replacing = widget.replacing ?? '';
    final sameName = replacing == widget.repo.name;
    final String text;
    if (widget.repo.isLocal) {
      text = sameName
          ? sprintf(context.t.repoSheetReplaceFolder, [replacing])
          : sprintf(context.t.repoSheetReplaceFolderRename, [replacing, widget.repo.name]);
    } else {
      text = sameName
          ? sprintf(context.t.repoSheetReplaceRepo, [replacing])
          : sprintf(context.t.repoSheetReplaceRepoRename, [replacing, widget.repo.name]);
    }
    return Padding(
      padding: EdgeInsets.only(bottom: spaceMD),
      child: _note(context, FontAwesomeIcons.rightLeft, text, context.colours.tertiaryInfo),
    );
  }

  Widget _progress(BuildContext context) {
    final progress = _cloneProgress.clamp(0.0, 1.0);
    final stageIndex = progress < 0.6 ? 0 : (progress < 0.85 ? 1 : 2);
    final steps = [context.t.cloneStageReceivingObjects, context.t.cloneStageResolvingDeltas, context.t.cloneStageCheckingOutFiles];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(spaceSM),
          decoration: BoxDecoration(color: _fieldColour, borderRadius: BorderRadius.all(cornerRadiusMD)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.t.repoSheetCloning,
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textLG, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: TextStyle(color: context.colours.primaryPositive, fontSize: textLG, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              SizedBox(height: spaceXS),
              ClipRRect(
                borderRadius: BorderRadius.all(cornerRadiusMax),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: context.colours.primaryDark,
                  color: context.colours.primaryPositive,
                ),
              ),
              if (_cloneTask.isNotEmpty) ...[
                SizedBox(height: spaceXS),
                Text(
                  _cloneTask,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
              ],
              SizedBox(height: spaceSM),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: spaceXXXS),
                  child: Row(
                    children: [
                      SizedBox(
                        width: textMD,
                        height: textMD,
                        child: i < stageIndex
                            ? FaIcon(FontAwesomeIcons.solidCircleCheck, size: textMD, color: context.colours.primaryPositive)
                            : i == stageIndex
                            ? CircularProgressIndicator(strokeWidth: 2, color: context.colours.primaryPositive)
                            : FaIcon(FontAwesomeIcons.circle, size: textMD, color: context.colours.tertiaryLight),
                      ),
                      SizedBox(width: spaceSM),
                      Text(
                        steps[i],
                        style: TextStyle(
                          color: i <= stageIndex ? context.colours.primaryLight : context.colours.tertiaryLight,
                          fontSize: textSM,
                          fontWeight: i == stageIndex ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: spaceSM),
        _note(context, FontAwesomeIcons.triangleExclamation, context.t.repoSheetKeepOpen, context.colours.tertiaryWarning),
      ],
    );
  }

  Widget _cloneButton(BuildContext context) => _sheetButton(
    context,
    widget.replacing != null && !widget.setup ? context.t.repoSheetCloneAndSwitch : context.t.clone,
    icon: FontAwesomeIcons.solidCircleDown,
    background: _selectedDirectory == null || _cloneBusy ? context.colours.tertiaryDark : context.colours.primaryPositive,
    foreground: _selectedDirectory == null || _cloneBusy ? context.colours.tertiaryLight : context.colours.primaryDark,
    loading: _preparingClone,
    onPressed: _selectedDirectory == null || _cloneBusy ? null : _beginClone,
  );

  Widget _localButton(BuildContext context) {
    final enabled = _localFolder != null && _isLocalGit != null && !_submittingLocal;
    final String label;
    if (_isLocalGit == null) {
      label = context.t.loadingElipsis;
    } else if (widget.setup) {
      label = _isLocalGit == true ? context.t.repoSheetUseThisFolder : context.t.repoSheetSetUpRepoHere;
    } else if (widget.replacing != null) {
      label = _isLocalGit == true ? context.t.repoSheetSwitchToThisFolder : context.t.repoSheetSetUpAndSwitch;
    } else {
      label = _isLocalGit == true ? context.t.repoSheetAddButton : context.t.repoSheetSetUpAndAdd;
    }
    return _sheetButton(
      context,
      label,
      icon: FontAwesomeIcons.plus,
      background: enabled ? context.colours.primaryPositive : context.colours.tertiaryDark,
      foreground: enabled ? context.colours.primaryDark : context.colours.tertiaryLight,
      loading: _submittingLocal,
      onPressed: enabled ? _useLocalFolder : null,
    );
  }

  Widget _switchRow(BuildContext context, String title, String subtitle, bool value, ValueChanged<bool> onChanged) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => onChanged(!value),
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
      decoration: BoxDecoration(color: _fieldColour, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                ),
              ],
            ),
          ),
          SizedBox(width: spaceSM),
          UiSettingsSwitch(value: value, onChanged: onChanged),
        ],
      ),
    ),
  );

  Widget _moreToggle(BuildContext context) => InkWell(
    onTap: () => setState(() => _more = true),
    borderRadius: BorderRadius.all(cornerRadiusSM),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: spaceXXXS, vertical: spaceXS),
      child: Row(
        children: [
          Text(context.t.moreOptions.toUpperCase(), style: uiTinyLabelStyle(context)),
          SizedBox(width: spaceXXS),
          FaIcon(FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.tertiaryLight),
        ],
      ),
    ),
  );

  Widget _moreSection(BuildContext context) => _section(context, context.t.moreOptions, [
    _switchRow(context, context.t.bareClone, context.t.repoSheetBareCloneSubtitle, _bare, (value) => setState(() => _bare = value)),
  ]);

  Widget _segmented(BuildContext context, List<String> labels, int selected, ValueChanged<int> onChanged) => Container(
    padding: EdgeInsets.all(spaceXXXS),
    decoration: BoxDecoration(color: _fieldColour, borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) SizedBox(width: spaceXXXS),
          Expanded(
            child: TextButton(
              onPressed: () => onChanged(i),
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(i == selected ? context.colours.tertiaryInfo : Colors.transparent),
                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceXS)),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
              ),
              child: Text(
                labels[i].toUpperCase(),
                style: TextStyle(
                  color: i == selected ? context.colours.primaryDark : context.colours.secondaryLight,
                  fontSize: textXS,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _stepButton(BuildContext context, FaIconData icon, VoidCallback? onPressed) => IconButton(
    onPressed: onPressed,
    visualDensity: VisualDensity.compact,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(context.colours.primaryDark.withAlpha(150)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
    ),
    icon: FaIcon(icon, size: textSM, color: onPressed == null ? context.colours.tertiaryLight : context.colours.primaryLight),
  );

  Widget _helper(BuildContext context, String text) => Padding(
    padding: EdgeInsets.symmetric(horizontal: spaceXXXS),
    child: Text(
      text,
      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXS, height: 1.35),
    ),
  );

  Widget _note(BuildContext context, FaIconData icon, String text, Color colour) => Container(
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(color: colour.withValues(alpha: 0.12), borderRadius: BorderRadius.all(cornerRadiusMD)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FaIcon(icon, size: textSM, color: colour),
        SizedBox(width: spaceXS),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textXS, height: 1.35),
          ),
        ),
      ],
    ),
  );
}

Widget _sheetButton(
  BuildContext context,
  String label, {
  required Color background,
  required Color foreground,
  required VoidCallback? onPressed,
  FaIconData? icon,
  bool loading = false,
}) => TextButton(
  onPressed: onPressed,
  style: ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(background),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (loading) ...[
        SizedBox(
          width: textSM,
          height: textSM,
          child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
        ),
        SizedBox(width: spaceXS),
      ] else if (icon != null) ...[
        FaIcon(icon, size: textSM, color: foreground),
        SizedBox(width: spaceXS),
      ],
      Flexible(
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: foreground, fontSize: textSM, fontWeight: FontWeight.bold),
        ),
      ),
    ],
  ),
);
