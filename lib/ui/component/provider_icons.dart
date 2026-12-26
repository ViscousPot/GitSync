import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/icons.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

GitProvider? gitProviderFromUrl(String url) {
  final lower = url.toLowerCase();
  if (lower.contains('codeberg')) return GitProvider.CODEBERG;
  if (lower.contains('gitea')) return GitProvider.GITEA;
  if (lower.contains('gitlab')) return GitProvider.GITLAB;
  if (lower.contains('github')) return GitProvider.GITHUB;
  return null;
}

Widget gitProviderIcon(BuildContext context, GitProvider provider, {double size = textMD, Color? color}) {
  final useGeneric = Theme.of(context).platform == TargetPlatform.iOS;
  final foreground = color ?? context.colours.primaryLight;
  return switch (provider) {
    GitProvider.CODEBERG => useGeneric
        ? FaIcon(FontAwesomeIcons.gitAlt, size: size, color: foreground)
        : FaIcon(codeberg_logo, size: size, color: context.colours.codebergBlue),
    GitProvider.GITHUB => useGeneric
        ? FaIcon(FontAwesomeIcons.gitAlt, size: size, color: foreground)
        : FaIcon(FontAwesomeIcons.github, size: size, color: foreground),
    GitProvider.GITEA => useGeneric
        ? FaIcon(FontAwesomeIcons.gitAlt, size: size, color: foreground)
        : FaIcon(gitea_logo, size: size, color: context.colours.giteaGreen),
    GitProvider.GITLAB => useGeneric
        ? FaIcon(FontAwesomeIcons.gitAlt, size: size, color: foreground)
        : FaIcon(gitlab_logo, size: size, color: context.colours.gitlabOrange),
    GitProvider.HTTPS => FaIcon(FontAwesomeIcons.lock, size: size, color: foreground),
    GitProvider.SSH => FaIcon(FontAwesomeIcons.terminal, size: size, color: foreground),
  };
}

Widget remoteIcon(BuildContext context, String url, {GitProvider? fallbackProvider, double size = textLG, Color? color}) {
  final provider = gitProviderFromUrl(url) ?? (fallbackProvider?.isOAuthProvider == true ? fallbackProvider : null);
  if (provider != null) return gitProviderIcon(context, provider, size: size, color: color);
  if (url.startsWith('git@') || url.startsWith('ssh://')) return gitProviderIcon(context, GitProvider.SSH, size: size, color: color);
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return gitProviderIcon(context, GitProvider.HTTPS, size: size, color: color ?? context.colours.tertiaryInfo);
  }
  return FaIcon(FontAwesomeIcons.codeBranch, size: size, color: color ?? context.colours.secondaryLight);
}
