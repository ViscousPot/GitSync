import 'package:GitSync/api/helper.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/remote_entry.dart';
import 'package:GitSync/ui/component/provider_icons.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/add_remote.dart' as AddRemoteDialog;
import 'package:GitSync/ui/dialog/confirm_delete_remote.dart' as ConfirmDeleteRemoteDialog;
import 'package:GitSync/ui/dialog/rename_remote.dart' as RenameRemoteDialog;
import 'package:GitSync/ui/dialog/set_remote_url.dart' as SetRemoteUrlDialog;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showRemotesSheet(BuildContext context, {required String dirPath, required Future<void> Function() onReload}) =>
    showUiSheet<void>(context, builder: (_) => RemotesSheet(dirPath: dirPath, onReload: onReload));

class RemotesSheet extends ConsumerWidget {
  const RemotesSheet({super.key, required this.dirPath, required this.onReload});

  final String dirPath;
  final Future<void> Function() onReload;

  Future<void> _select(BuildContext context, WidgetRef ref, String name) async {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    final notifier = ref.read(remotesProvider.notifier);
    Navigator.of(context).pop();
    await notifier.select(name);
    await onReload();
  }

  Future<void> _addRemote(BuildContext context, WidgetRef ref, List<RemoteEntry> remotes) async {
    String? oauthProviderName;
    if (!remotes.any((entry) => !entry.pending)) {
      final provider = await uiSettingsManager.getGitProvider();
      if (provider.isOAuthProvider) oauthProviderName = provider.name;
    }
    if (!context.mounted) return;

    final result = await AddRemoteDialog.showDialog(
      context,
      oauthProviderName: oauthProviderName,
      onCreateRemote: oauthProviderName == null
          ? null
          : () async {
              if (!context.mounted) return;
              await offerCreateRemoteForExistingRepo(context, dirPath);
              if (!context.mounted) return;
              await onReload();
              await ref.read(remotesProvider.notifier).refreshEntries();
            },
    );
    if (result == null || !context.mounted) return;

    final (name, url) = result;
    final added = await ref.read(remotesProvider.notifier).addRemote(name, url);
    if (!context.mounted || !added) return;
    await onReload();
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.addedAndSelectedRemote, [name]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _editUrl(BuildContext context, WidgetRef ref, RemoteEntry remote) async {
    final result = await SetRemoteUrlDialog.showDialog(context, remoteName: remote.name, initialUrl: remote.url);
    if (result == null || !context.mounted) return;
    final updated = await ref.read(remotesProvider.notifier).editUrl(remote.name, result);
    if (!context.mounted || !updated) return;
    await onReload();
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.updatedRemoteUrl, [remote.name]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, RemoteEntry remote) async {
    final current = ref.read(remotesProvider).valueOrNull ?? const <RemoteEntry>[];
    final result = await RenameRemoteDialog.showDialog(
      context,
      currentName: remote.name,
      existingNames: [
        for (final entry in current)
          if (!entry.pending && entry.name != remote.name) entry.name,
      ],
    );
    if (result == null || !context.mounted) return;
    final renamed = await ref.read(remotesProvider.notifier).rename(remote.name, result);
    if (!context.mounted || !renamed) return;
    await onReload();
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.renamedTo, [result]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, RemoteEntry remote) async {
    final confirmed = await ConfirmDeleteRemoteDialog.showDialog(context, remoteName: remote.name);
    if (confirmed != true || !context.mounted) return;
    final deleted = await ref.read(remotesProvider.notifier).remove(remote.name);
    if (!context.mounted || !deleted) return;
    await onReload();
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.removedRemote, [remote.name]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _copyUrl(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: context.t.urlCopied, toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _openBrowser(BuildContext context, String url) async {
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: context.t.openingInBrowser, toastLength: Toast.LENGTH_SHORT, gravity: null);
    await launchUrl(Uri.parse(url));
  }

  void _handleAction(BuildContext context, WidgetRef ref, String action, RemoteEntry remote) {
    switch (action) {
      case 'edit':
        _editUrl(context, ref, remote);
      case 'rename':
        _rename(context, ref, remote);
      case 'open':
        _openBrowser(context, remote.webUrl);
      case 'copy':
        _copyUrl(context, remote.url);
      case 'remove':
        _remove(context, ref, remote);
    }
  }

  String _protocol(String url) => (url.startsWith('git@') || url.startsWith('ssh://')) ? 'SSH' : 'HTTPS';

  PopupMenuItem<String> _menuItem(BuildContext context, String value, FaIconData icon, String label, Color colour) => PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        SizedBox(
          width: textLG,
          child: FaIcon(icon, size: textSM, color: colour),
        ),
        SizedBox(width: spaceSM),
        Text(label, style: TextStyle(color: colour, fontSize: textSM, fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Widget _remoteCard(
    BuildContext context,
    WidgetRef ref,
    RemoteEntry remote, {
    required String? activeName,
    required GitProvider? provider,
    required bool canRemove,
  }) {
    final active = remote.name == activeName;
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXS),
      child: Material(
        color: context.colours.secondaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(cornerRadiusMD),
          side: BorderSide(color: active ? context.colours.tertiaryInfo : Colors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _select(context, ref, remote.name),
                child: Padding(
                  padding: EdgeInsets.only(left: spaceSM, top: spaceSM, bottom: spaceSM, right: spaceXS),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: spaceXXXXS),
                        child: remoteIcon(
                          context,
                          remote.url,
                          fallbackProvider: provider,
                          size: textLG,
                          color: active ? context.colours.primaryLight : context.colours.secondaryLight,
                        ),
                      ),
                      SizedBox(width: spaceSM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    remote.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (active) ...[
                                  SizedBox(width: spaceXS),
                                  UiPill(
                                    context.t.active,
                                    icon: FontAwesomeIcons.check,
                                    color: context.colours.secondaryPositive.withAlpha(90),
                                    textColor: context.colours.tertiaryPositive,
                                  ),
                                ],
                              ],
                            ),
                            SizedBox(height: spaceXXXXS),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(top: spaceXXXXS + 1),
                                    child: Text(
                                      remote.url,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                                    ),
                                  ),
                                ),
                                SizedBox(width: spaceXS),
                                UiPill(_protocol(remote.url)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: spaceXXS),
              child: PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                tooltip: context.t.remoteActions,
                color: context.colours.secondaryDark,
                position: PopupMenuPosition.under,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD)),
                onSelected: (action) => _handleAction(context, ref, action, remote),
                itemBuilder: (context) => [
                  _menuItem(context, 'edit', FontAwesomeIcons.squarePen, context.t.editUrl, context.colours.tertiaryInfo),
                  _menuItem(context, 'rename', FontAwesomeIcons.penToSquare, context.t.rename, context.colours.tertiaryInfo),
                  _menuItem(context, 'open', FontAwesomeIcons.squareArrowUpRight, context.t.openInBrowser, context.colours.primaryPositive),
                  _menuItem(context, 'copy', FontAwesomeIcons.solidCopy, context.t.copyUrl, context.colours.secondaryLight),
                  if (canRemove) ...[
                    PopupMenuDivider(),
                    _menuItem(context, 'remove', FontAwesomeIcons.trashCan, context.t.remove, context.colours.tertiaryNegative),
                  ],
                ],
                icon: Padding(
                  padding: EdgeInsets.symmetric(horizontal: spaceXXS),
                  child: FaIcon(FontAwesomeIcons.ellipsisVertical, size: textMD, color: context.colours.secondaryLight),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addRemoteButton(BuildContext context, WidgetRef ref, List<RemoteEntry> remotes) => UiDashedBorder(
    color: context.colours.tertiaryLight.withValues(alpha: 0.6),
    radius: cornerRadiusMD.x,
    child: TextButton(
      onPressed: () => _addRemote(context, ref, remotes),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceMD)),
        alignment: Alignment.centerLeft,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
      ),
      child: Row(
        children: [
          FaIcon(FontAwesomeIcons.plus, size: textMD, color: context.colours.primaryLight),
          SizedBox(width: spaceSM),
          Expanded(
            child: Text(
              context.t.addRemote.toUpperCase(),
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w900),
            ),
          ),
          FaIcon(FontAwesomeIcons.chevronRight, size: textXS, color: context.colours.tertiaryLight),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remotesAsync = ref.watch(remotesProvider);
    final remotes = remotesAsync.valueOrNull ?? const <RemoteEntry>[];
    final activeName = ref.watch(remoteNameProvider).valueOrNull;
    final provider = ref.watch(gitProviderProvider).valueOrNull;
    final loading = remotesAsync.isLoading && !remotesAsync.hasValue;
    final realCount = remotes.where((entry) => !entry.pending).length;
    final count = remotes.length;
    return UiSheetFrame(
      title: context.t.remotes,
      titleTrailing: UiPill(sprintf(count == 1 ? context.t.remoteCountOne : context.t.remoteCountMany, [count])),
      subtitle: context.t.remoteSheetSubtitle,
      child: loading
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: spaceXL),
              child: Center(child: CircularProgressIndicator(color: context.colours.primaryLight)),
            )
          : Column(
              children: [
                for (var index = 0; index < remotes.length; index++)
                  if (remotes[index].pending)
                    _RemoteSkeletonCard(key: ValueKey('pending-remote-$index-${remotes[index].name}'))
                  else
                    _remoteCard(
                      context,
                      ref,
                      remotes[index],
                      activeName: activeName,
                      provider: provider,
                      canRemove: realCount > 1,
                    ),
              ],
            ),
      footer: _addRemoteButton(context, ref, remotes),
    );
  }
}

class _RemoteSkeletonCard extends StatefulWidget {
  const _RemoteSkeletonCard({super.key});

  @override
  State<_RemoteSkeletonCard> createState() => _RemoteSkeletonCardState();
}

class _RemoteSkeletonCardState extends State<_RemoteSkeletonCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: animSlow)..repeat(reverse: true);
  late final Animation<double> _opacity = Tween(begin: 0.45, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bone = context.colours.tertiaryDark;
    Widget bar({double? width, required double height}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: bone, borderRadius: BorderRadius.all(cornerRadiusMax)),
    );

    return FadeTransition(
      opacity: _opacity,
      child: Padding(
        padding: EdgeInsets.only(bottom: spaceXS),
        child: Container(
          decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
          child: Padding(
            padding: EdgeInsets.only(left: spaceSM, top: spaceSM, bottom: spaceSM, right: spaceXXS),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: spaceXXXXS),
                  child: Container(
                    width: textLG,
                    height: textLG,
                    decoration: BoxDecoration(color: bone, borderRadius: BorderRadius.all(cornerRadiusSM)),
                  ),
                ),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(width: 112, height: 14),
                      SizedBox(height: spaceXS),
                      Row(
                        children: [
                          Expanded(child: bar(height: 10)),
                          SizedBox(width: spaceXS),
                          bar(width: 44, height: 16),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: spaceXS),
                Container(
                  width: textLG,
                  height: textLG,
                  margin: EdgeInsets.only(right: spaceXXS),
                  decoration: BoxDecoration(color: bone, borderRadius: BorderRadius.all(cornerRadiusMax)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
