import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/icons.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Widget remoteIcon(BuildContext context, String url, {double size = textLG, Color? color}) {
  final lower = url.toLowerCase();
  if (lower.contains('codeberg')) return FaIcon(codeberg_logo, size: size, color: context.colours.codebergBlue);
  if (lower.contains('gitea')) return FaIcon(gitea_logo, size: size, color: context.colours.giteaGreen);
  if (lower.contains('gitlab')) return FaIcon(gitlab_logo, size: size, color: context.colours.gitlabOrange);
  if (lower.contains('github')) return FaIcon(FontAwesomeIcons.github, size: size, color: color ?? context.colours.primaryLight);
  if (url.startsWith('git@') || url.startsWith('ssh://')) {
    return FaIcon(FontAwesomeIcons.terminal, size: size, color: color ?? context.colours.primaryLight);
  }
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return FaIcon(FontAwesomeIcons.lock, size: size, color: context.colours.tertiaryInfo);
  }
  return FaIcon(FontAwesomeIcons.codeBranch, size: size, color: color ?? context.colours.secondaryLight);
}
