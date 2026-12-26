import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/git_provider.dart';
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
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showRemotesSheet(BuildContext context, {required String dirPath, required Future<void> Function() onReload}) =>
    showUiSheet<void>(context, builder: (_) => RemotesSheet(dirPath: dirPath, onReload: onReload));

class RemotesSheet extends StatefulWidget {
  const RemotesSheet({super.key, required this.dirPath, required this.onReload});

  final String dirPath;
  final Future<void> Function() onReload;

  @override
  State<RemotesSheet> createState() => _RemotesSheetState();
}

class _RemotesSheetState extends State<RemotesSheet> {
  List<(String, String, String)> _remotes = [];
  String? _activeName;
  GitProvider? _provider;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final active = await uiSettingsManager.getRemote();
    final provider = await uiSettingsManager.getGitProvider();
    final entries = await GitManager.getRemoteEntries(widget.dirPath);
    if (!mounted) return;
    setState(() {
      _remotes = entries;
      _activeName = active;
      _provider = provider;
      _loading = false;
    });
  }

  Future<void> _reload() async {
    await widget.onReload();
    await _load();
  }

  Future<void> _select(String name) async {
    await uiSettingsManager.setStringNullable(StorageKey.setman_remote, name);
    await widget.onReload();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _addRemote() async {
    String? oauthProviderName;
    if (_remotes.isEmpty) {
      final provider = await uiSettingsManager.getGitProvider();
      if (provider.isOAuthProvider) oauthProviderName = provider.name;
    }
    if (!mounted) return;

    final result = await AddRemoteDialog.showDialog(
      context,
      oauthProviderName: oauthProviderName,
      onCreateRemote: oauthProviderName == null
          ? null
          : () async {
              if (!mounted) return;
              await offerCreateRemoteForExistingRepo(context, widget.dirPath);
              if (!mounted) return;
              await _reload();
            },
    );
    if (result == null || !mounted) return;

    final (name, url) = result;
    await runGitOperation(LogType.AddRemote, (event) => event, {"name": name, "url": url});
    await uiSettingsManager.setStringNullable(StorageKey.setman_remote, name);
    await _reload();
    if (!mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.addedAndSelectedRemote, [name]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _editUrl(String name, String url) async {
    final result = await SetRemoteUrlDialog.showDialog(context, remoteName: name, initialUrl: url);
    if (result == null || !mounted) return;
    await runGitOperation(LogType.SetRemoteUrl, (event) => event, {"newRemoteUrl": result, "remoteName": name});
    await _reload();
    if (!mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.updatedRemoteUrl, [name]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _rename(String name) async {
    final result = await RenameRemoteDialog.showDialog(
      context,
      currentName: name,
      existingNames: [
        for (final remote in _remotes)
          if (remote.$1 != name) remote.$1,
      ],
    );
    if (result == null || !mounted) return;
    await runGitOperation(LogType.RenameRemote, (event) => event, {"oldName": name, "newName": result});
    if (_activeName == name) {
      await uiSettingsManager.setStringNullable(StorageKey.setman_remote, result);
    }
    await _reload();
    if (!mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.renamedTo, [result]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _remove(String name) async {
    if (_remotes.length <= 1) return;
    final confirmed = await ConfirmDeleteRemoteDialog.showDialog(context, remoteName: name);
    if (confirmed != true || !mounted) return;
    await runGitOperation(LogType.DeleteRemote, (event) => event, {"name": name});
    final remaining = await GitManager.getRemoteEntries(widget.dirPath);
    if (_activeName == name && remaining.isNotEmpty) {
      await uiSettingsManager.setStringNullable(StorageKey.setman_remote, remaining.first.$1);
    }
    await _reload();
    if (!mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.removedRemote, [name]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _copyUrl(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    Fluttertoast.showToast(msg: context.t.urlCopied, toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _openBrowser(String url) async {
    if (!mounted) return;
    Fluttertoast.showToast(msg: context.t.openingInBrowser, toastLength: Toast.LENGTH_SHORT, gravity: null);
    await launchUrl(Uri.parse(url));
  }

  void _handleAction(String action, String name, String url, String webUrl) {
    switch (action) {
      case 'edit':
        _editUrl(name, url);
      case 'rename':
        _rename(name);
      case 'open':
        _openBrowser(webUrl);
      case 'copy':
        _copyUrl(url);
      case 'remove':
        _remove(name);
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

  Widget _remoteCard(BuildContext context, String name, String url, String webUrl) {
    final active = name == _activeName;
    final canRemove = _remotes.length > 1;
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
                onTap: () => _select(name),
                child: Padding(
                  padding: EdgeInsets.only(left: spaceSM, top: spaceSM, bottom: spaceSM, right: spaceXS),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: spaceXXXXS),
                        child: remoteIcon(
                          context,
                          url,
                          fallbackProvider: _provider,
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
                                    name,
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
                                  child: Text(
                                    url,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                                  ),
                                ),
                                SizedBox(width: spaceXS),
                                UiPill(_protocol(url)),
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
                onSelected: (action) => _handleAction(action, name, url, webUrl),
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

  Widget _addRemoteButton(BuildContext context) => UiDashedBorder(
    color: context.colours.tertiaryLight.withValues(alpha: 0.6),
    radius: cornerRadiusMD.x,
    child: TextButton(
      onPressed: _addRemote,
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
  Widget build(BuildContext context) {
    final count = _remotes.length;
    return UiSheetFrame(
      title: context.t.remotes,
      titleTrailing: UiPill(sprintf(count == 1 ? context.t.remoteCountOne : context.t.remoteCountMany, [count])),
      subtitle: context.t.remoteSheetSubtitle,
      child: _loading
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: spaceXL),
              child: Center(child: CircularProgressIndicator(color: context.colours.primaryLight)),
            )
          : Column(
              children: [
                for (final (name, url, webUrl) in _remotes) _remoteCard(context, name, url, webUrl),
              ],
            ),
      footer: _addRemoteButton(context),
    );
  }
}
