import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/provider_icons.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/dialog/remotes_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class RemoteSelectorButton extends ConsumerWidget {
  const RemoteSelectorButton({super.key, required this.onReload});

  final Future<void> Function() onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gitDirPath = ref.watch(gitDirPathProvider).valueOrNull;
    final remoteUrlLink = ref.watch(remoteUrlLinkProvider).valueOrNull;
    final currentRemoteName = ref.watch(remoteNameProvider).valueOrNull;
    final provider = ref.watch(gitProviderProvider).valueOrNull;

    final dirPath = gitDirPath?.$2;
    final hasDir = dirPath != null;
    final remoteUrl = remoteUrlLink?.$1;
    final label = remoteUrl != null && currentRemoteName != null && currentRemoteName.isNotEmpty
        ? '${context.t.remote} · $currentRemoteName'
        : context.t.remote;
    final value = remoteUrl ?? (hasDir ? context.t.noRemoteConfigured : context.t.repoNotFound);

    Future<void> openRemotes() async {
      if (dirPath == null) return;
      await showRemotesSheet(context, dirPath: dirPath, onReload: onReload);
    }

    return UiLabeledField(
      label: label,
      value: value,
      ellipsizeStart: remoteUrl != null,
      leading: remoteUrl != null
          ? remoteIcon(context, remoteUrl, fallbackProvider: provider, size: textLG)
          : FaIcon(
              hasDir ? FontAwesomeIcons.linkSlash : FontAwesomeIcons.codeBranch,
              size: textLG,
              color: context.colours.secondaryLight,
            ),
      trailing: hasDir ? FaIcon(FontAwesomeIcons.caretDown, size: textMD, color: context.colours.secondaryLight) : null,
      valueColor: remoteUrl != null ? null : context.colours.secondaryLight,
      onTap: hasDir ? openRemotes : null,
    );
  }
}
