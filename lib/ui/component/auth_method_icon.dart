import 'package:GitSync/api/manager/auth/auth_profile_store.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/provider_icons.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Widget authMethodIcon(BuildContext context, {required GitProvider provider, bool scopedOauth = false, double size = textLG, Color? color, Color? badgeColour}) {
  final foreground = color ?? context.colours.primaryLight;
  if (provider == GitProvider.GITHUB && scopedOauth) {
    final badge = size * 0.75;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          gitProviderIcon(context, provider, size: size, color: foreground),
          Positioned(
            right: -badge * 0.4,
            bottom: -badge * 0.4,
            child: Container(
              width: badge,
              height: badge,
              decoration: BoxDecoration(color: badgeColour ?? context.colours.secondaryDark, shape: BoxShape.circle),
              child: Center(child: FaIcon(FontAwesomeIcons.lock, size: badge * 0.65, color: foreground)),
            ),
          ),
        ],
      ),
    );
  }
  final resolvedColor = switch (provider) {
    GitProvider.HTTPS => color ?? context.colours.tertiaryInfo,
    GitProvider.SSH => color ?? context.colours.primaryLight,
    _ => color,
  };
  return gitProviderIcon(context, provider, size: size, color: resolvedColor);
}

String authProfileDetail(BuildContext context, AuthProfile profile) {
  if (profile.provider == GitProvider.GITHUB) {
    return profile.scopedOauth ? context.t.authDetailSelectedRepos : context.t.authDetailAllRepos;
  }
  if (profile.provider == GitProvider.SSH) {
    return profile.host.isNotEmpty ? profile.host : context.t.authDetailAnySsh;
  }
  if (profile.provider == GitProvider.HTTPS) {
    return profile.host.isNotEmpty ? profile.host : context.t.authDetailHttps;
  }
  return profile.host.isNotEmpty ? profile.host : AuthProfileStore.defaultHost(profile.provider);
}
