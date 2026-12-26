import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/auth_method_icon.dart';
import 'package:GitSync/ui/dialog/repo_auth_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class RepoAuthButton extends ConsumerWidget {
  const RepoAuthButton({super.key, required this.onAuthChanged});

  final Future<void> Function() onAuthChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authenticated = ref.watch(isAuthenticatedProvider).valueOrNull ?? false;
    final provider = ref.watch(gitProviderProvider).valueOrNull ?? GitProvider.GITHUB;
    final scoped = ref.watch(githubScopedOauthProvider).valueOrNull ?? false;

    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final changed = await pickRepoAuth(context, ref);
          if (!changed || !context.mounted) return;
          await onAuthChanged();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              authenticated
                  ? authMethodIcon(context, provider: provider, scopedOauth: scoped, size: textLG, badgeColour: context.colours.secondaryDark)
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
      ),
    );
  }
}
