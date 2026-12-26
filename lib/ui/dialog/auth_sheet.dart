import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/api/manager/auth/github_app_manager.dart';
import 'package:GitSync/api/manager/auth/github_manager.dart';
import 'package:GitSync/api/manager/auth/auth_profile_store.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/auth_method_icon.dart';
import 'package:GitSync/ui/component/ssh_auth_form.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/github_scoped_guide.dart' as github_scoped_guide;
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

Future<AuthProfile?> showAuthSheet(
  BuildContext context, {
  GitProvider initialProvider = GitProvider.GITHUB,
  bool initialScopedOauth = false,
  String? title,
  String? subtitle,
}) => showUiSheet<AuthProfile>(
  context,
  builder: (_) => AuthSheet(
    initialProvider: initialProvider,
    initialScopedOauth: initialScopedOauth,
    title: title,
    subtitle: subtitle,
  ),
);

class AuthSheet extends StatefulWidget {
  const AuthSheet({super.key, this.initialProvider = GitProvider.GITHUB, this.initialScopedOauth = false, this.title, this.subtitle});

  final GitProvider initialProvider;
  final bool initialScopedOauth;
  final String? title;
  final String? subtitle;

  @override
  State<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends State<AuthSheet> {
  static const _oauthProviders = [GitProvider.CODEBERG, GitProvider.GITHUB, GitProvider.GITEA, GitProvider.GITLAB];

  late String _provider = widget.initialProvider.name;
  late final TextEditingController _httpsUsername = TextEditingController();
  late final TextEditingController _httpsToken = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _httpsUsername.dispose();
    _httpsToken.dispose();
    super.dispose();
  }

  GitProvider get _selectedProvider => GitProvider.values.byName(_provider);

  bool get _isOAuth => _oauthProviders.contains(_selectedProvider);

  bool get _canLoginHttps => _httpsUsername.text.trim().isNotEmpty && _httpsToken.text.trim().isNotEmpty;

  String _providerLabel(GitProvider provider) => switch (provider) {
    GitProvider.CODEBERG => 'Codeberg',
    GitProvider.GITHUB => 'GitHub',
    GitProvider.GITEA => 'Gitea',
    GitProvider.GITLAB => 'GitLab',
    GitProvider.HTTPS => 'HTTPS',
    GitProvider.SSH => 'SSH',
  };

  DropdownMenuItem<String> _providerItem(BuildContext context, GitProvider provider) => DropdownMenuItem<String>(
    value: provider.name,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        authMethodIcon(context, provider: provider, size: textMD),
        SizedBox(width: spaceSM),
        Text(
          _providerLabel(provider).toUpperCase(),
          style: TextStyle(fontSize: textSM, fontWeight: FontWeight.bold, color: context.colours.primaryLight, backgroundColor: Colors.transparent),
        ),
      ],
    ),
  );

  DropdownMenuItem<String> _separatorItem(BuildContext context) => DropdownMenuItem<String>(
    value: '__separator__',
    enabled: false,
    onTap: () {},
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.t.oauthProviders.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
        ),
        SizedBox(height: spaceXXXS),
        Container(height: 1, color: context.colours.tertiaryDark),
        SizedBox(height: spaceXXXS),
        Text(
          context.t.gitProtocols.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );

  AuthProfile _oauthProfile(GitProvider provider, (String, String, String) result, {bool scoped = false}) {
    final username = result.$1.trim();
    final email = result.$2.trim();
    final token = result.$3.trim();
    final account = username.isNotEmpty ? username : (email.isNotEmpty ? email : provider.name.toLowerCase());
    return AuthProfile(
      id: AuthProfileStore.newId(),
      provider: provider,
      account: account,
      username: username,
      email: email,
      token: token,
      scopedOauth: scoped,
      host: AuthProfileStore.defaultHost(provider, scopedOauth: scoped),
    );
  }

  Future<void> _launchOAuth(GitProvider provider, {bool scoped = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (provider == GitProvider.GITHUB && scoped) {
        final manager = GithubAppManager();
        if (!await github_scoped_guide.showLoginGuide(context)) return;
        final result = await manager.launchOAuthFlow();
        if (result == null) return;
        final token = await manager.getToken(result.$3, (_, _, _) async {});
        if (token == null) return;
        final installations = await manager.getGitHubAppInstallations(token);
        if (!await github_scoped_guide.showRepoSelectionGuide(context)) return;
        if (installations.isEmpty) {
          await launchUrl(Uri.parse(githubAppsLink), mode: LaunchMode.inAppBrowserView);
        } else {
          await launchUrl(Uri.parse(sprintf(githubInstallationsLink, [installations[0]["id"]])), mode: LaunchMode.inAppBrowserView);
        }
        if (!mounted) return;
        Navigator.of(context).pop(_oauthProfile(provider, result, scoped: true));
        return;
      }

      final manager = provider == GitProvider.GITHUB ? GithubManager() : GitProviderManager.getGitProviderManager(provider, false);
      final result = await manager?.launchOAuthFlow();
      if (result == null) return;
      if (!mounted) return;
      Navigator.of(context).pop(_oauthProfile(provider, result));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _oauthBody(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.only(top: spaceMD),
        child: Text(
          context.t.oauthNoAffiliation,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
        ),
      ),
      SizedBox(height: spaceMD),
      if (_selectedProvider == GitProvider.GITHUB) ...[
        uiWideActionButton(
          context,
          context.t.oauthAllRepos,
          icon: FontAwesomeIcons.squareArrowUpRight,
          enabled: !_busy,
          onPressed: () => _launchOAuth(GitProvider.GITHUB),
        ),
        SizedBox(height: spaceXS),
        uiWideActionButton(
          context,
          context.t.oauthScoped,
          icon: FontAwesomeIcons.squareArrowUpRight,
          enabled: !_busy,
          secondary: true,
          onPressed: () => _launchOAuth(GitProvider.GITHUB, scoped: true),
        ),
      ] else
        uiWideActionButton(
          context,
          context.t.oauth,
          icon: FontAwesomeIcons.squareArrowUpRight,
          enabled: !_busy,
          onPressed: () => _launchOAuth(_selectedProvider),
        ),
      if (_busy) ...[
        SizedBox(height: spaceMD),
        Center(child: CircularProgressIndicator(color: context.colours.primaryLight)),
      ],
    ],
  );

  Widget _httpsBody(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(height: spaceMD),
      Text(
        context.t.ensureTokenScope,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
      ),
      SizedBox(height: spaceMD),
      uiDialogTextField(
        context,
        controller: _httpsUsername,
        label: context.t.user,
        hint: context.t.exampleUser,
        onChanged: (_) => setState(() {}),
      ),
      SizedBox(height: spaceSM),
      uiDialogTextField(
        context,
        controller: _httpsToken,
        label: context.t.token,
        hint: context.t.exampleToken,
        obscure: true,
        onChanged: (_) => setState(() {}),
      ),
      SizedBox(height: spaceMD),
      uiWideActionButton(
        context,
        context.t.login,
        enabled: _canLoginHttps,
        onPressed: () {
          final username = _httpsUsername.text.trim();
          Navigator.of(context).pop(
            AuthProfile(
              id: AuthProfileStore.newId(),
              provider: GitProvider.HTTPS,
              account: username,
              username: username,
              token: _httpsToken.text.trim(),
            ),
          );
        },
      ),
    ],
  );

  Widget _sshBody(BuildContext context) => SshAuthForm(
    parentContext: context,
    onAuthenticated: (passphrase, privateKey) async {
      if (!mounted) return;
      Navigator.of(context).pop(
        AuthProfile(
          id: AuthProfileStore.newId(),
          provider: GitProvider.SSH,
          account: 'id_ed25519',
          sshPassphrase: passphrase,
          sshPrivateKey: privateKey,
        ),
      );
    },
  );

  Widget _buildContent(BuildContext context) {
    if (_isOAuth) return _oauthBody(context);
    if (_selectedProvider == GitProvider.HTTPS) return _httpsBody(context);
    return _sshBody(context);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      bottom: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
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
              Text(widget.title ?? context.t.addSignIn, textAlign: TextAlign.center, style: uiDialogTitleStyle(context)),
              if (widget.subtitle != null) ...[
                SizedBox(height: spaceXXS),
                Center(child: UiPill(widget.subtitle!)),
              ],
              SizedBox(height: spaceMD),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.t.selectYourGitProviderAndAuthenticate,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
                      ),
                      SizedBox(height: spaceMD),
                      Container(
                        decoration: BoxDecoration(borderRadius: BorderRadius.all(cornerRadiusMD), color: context.colours.secondaryDark),
                        child: DropdownButton<String>(
                          borderRadius: BorderRadius.all(cornerRadiusMD),
                          isExpanded: true,
                          padding: EdgeInsets.only(left: spaceSM),
                          icon: Padding(
                            padding: EdgeInsets.only(right: spaceMD),
                            child: FaIcon(FontAwesomeIcons.caretDown, color: context.colours.secondaryLight, size: textMD),
                          ),
                          value: _provider,
                          style: TextStyle(
                            backgroundColor: context.colours.secondaryDark,
                            color: context.colours.primaryLight,
                            fontWeight: FontWeight.bold,
                            fontSize: textMD,
                          ),
                          underline: const SizedBox.shrink(),
                          dropdownColor: context.colours.secondaryDark,
                          onChanged: (value) {
                            if (value == null || value == '__separator__') return;
                            setState(() => _provider = value);
                          },
                          items: [
                            for (final provider in _oauthProviders) _providerItem(context, provider),
                            _separatorItem(context),
                            _providerItem(context, GitProvider.HTTPS),
                            _providerItem(context, GitProvider.SSH),
                          ],
                        ),
                      ),
                      _buildContent(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
