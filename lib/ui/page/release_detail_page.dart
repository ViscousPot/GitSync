import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/type/release.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/ui/component/oauth_feature_list_controller.dart';
import 'package:GitSync/ui/component/oauth_features_sidebar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/page/create_release_page.dart';
import 'package:GitSync/ui/page/releases_page.dart';

class ReleaseDetailPage extends ConsumerStatefulWidget {
  const ReleaseDetailPage({
    super.key,
    required this.gitProvider,
    required this.remoteWebUrl,
    required this.accessToken,
    required this.githubAppOauth,
    required this.release,
  });

  final GitProvider gitProvider;
  final String remoteWebUrl;
  final String accessToken;
  final bool githubAppOauth;
  final Release release;

  @override
  ConsumerState<ReleaseDetailPage> createState() => _ReleaseDetailPageState();
}

class _ReleaseDetailPageState extends ConsumerState<ReleaseDetailPage> {
  late Release _release = widget.release;
  bool _busy = false;

  GitProviderManager? get _manager => GitProviderManager.getGitProviderManager(widget.gitProvider, widget.githubAppOauth);

  String get _title => _release.name.isNotEmpty ? _release.name : _release.tagName;

  String? get _releaseUrl {
    final base = widget.remoteWebUrl.endsWith('.git') ? widget.remoteWebUrl.substring(0, widget.remoteWebUrl.length - 4) : widget.remoteWebUrl;
    return '$base/releases/tag/${Uri.encodeComponent(_release.tagName)}';
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _refresh() async {
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) return;
    await manager.getReleases(widget.accessToken, owner, repo, (list) {
      OAuthFeatureListCache.replaceDefaultItems<Release>(ShowcaseFeature.releases, widget.remoteWebUrl, list);
      if (!mounted) return;
      final found = list.where((r) => (_release.id != 0 && r.id == _release.id) || r.tagName == _release.tagName).toList();
      if (found.isNotEmpty) setState(() => _release = found.first);
    }, (_) {});
  }

  Future<void> _download(String url, String filename) async {
    Fluttertoast.showToast(msg: context.t.downloading, toastLength: Toast.LENGTH_SHORT, gravity: null);
    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: widget.gitProvider == GitProvider.GITLAB
                ? {'Authorization': 'Bearer ${widget.accessToken}'}
                : {'Authorization': 'token ${widget.accessToken}'},
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        if (mounted) Fluttertoast.showToast(msg: context.t.downloadFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
        return;
      }
      final result = await FilePicker.platform.saveFile(dialogTitle: context.t.saveAsset, fileName: filename, bytes: response.bodyBytes);
      if (result == null || !mounted) return;
      Fluttertoast.showToast(msg: context.t.savedTo(filename), toastLength: Toast.LENGTH_LONG, gravity: null);
    } catch (_) {
      if (mounted) Fluttertoast.showToast(msg: context.t.downloadFailed, toastLength: Toast.LENGTH_LONG, gravity: null);
    }
  }

  Future<void> _edit() async {
    final result = await Navigator.of(context, rootNavigator: true).push(
      createCreateReleasePageRoute(
        gitProvider: widget.gitProvider,
        remoteWebUrl: widget.remoteWebUrl,
        accessToken: widget.accessToken,
        githubAppOauth: widget.githubAppOauth,
        existingRelease: _release,
      ),
    );
    if (!mounted) return;
    if (result is ShowcaseFeature) {
      Navigator.of(context).pop(result);
      return;
    }
    if (result == true) {
      await _refresh();
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final confirmed = await showUiSheet<bool>(
      context,
      builder: (sheetContext) => UiSheetFrame(
        title: sheetContext.t.releaseDelete,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              sprintf(sheetContext.t.releaseDeleteConfirm, [_title]),
              style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: spaceMD),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(sheetContext.colours.secondaryDark),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Text(
                      sheetContext.t.cancel.toUpperCase(),
                      style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SizedBox(width: spaceXS),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(sheetContext.colours.secondaryNegative),
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: spaceSM)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                    ),
                    child: Text(
                      sheetContext.t.delete.toUpperCase(),
                      style: TextStyle(color: sheetContext.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final (owner, repo) = parseOwnerRepo(widget.remoteWebUrl);
    final manager = _manager;
    if (manager == null) return;
    final (ok, error) = await manager.deleteRelease(widget.accessToken, owner, repo, _release.id);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Fluttertoast.showToast(msg: context.t.releaseDeleted, toastLength: Toast.LENGTH_SHORT, gravity: null);
      ref.read(featureCountsProvider.notifier).bump(ShowcaseFeature.releases, -1);
      OAuthFeatureListCache.invalidateFeature(ShowcaseFeature.releases, widget.remoteWebUrl);
      Navigator.of(context).pop(true);
    } else {
      Fluttertoast.showToast(
        msg: error != null && error.isNotEmpty ? '${context.t.releaseDeleteFailed}: $error' : context.t.releaseDeleteFailed,
        toastLength: Toast.LENGTH_LONG,
        gravity: null,
      );
    }
  }

  PopupMenuItem<String> _menuItem(BuildContext context, String value, FaIconData icon, String label, {Color? colour}) => PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        FaIcon(icon, size: textSM, color: colour ?? context.colours.primaryLight),
        SizedBox(width: spaceSM),
        Text(
          label,
          style: TextStyle(color: colour ?? context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );

  Widget _assetRow(BuildContext context, {required String label, required String name, required FaIconData icon, required VoidCallback onDownload}) =>
      Padding(
        padding: EdgeInsets.only(bottom: spaceXXXS),
        child: Container(
          padding: EdgeInsets.only(left: spaceSM, right: spaceXS, top: spaceXS, bottom: spaceXS),
          decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
          child: Row(
            children: [
              FaIcon(icon, size: textLG, color: context.colours.secondaryLight),
              SizedBox(width: spaceSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: spaceXXXXS),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.colours.primaryLight, fontSize: textMD),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDownload,
                icon: FaIcon(FontAwesomeIcons.download, size: textMD, color: context.colours.tertiaryInfo),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.orientationOf(context) != Orientation.landscape) {
      return Scaffold(backgroundColor: context.colours.primaryDark, appBar: _buildAppBar(context), body: _buildBody(context));
    }
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: _buildAppBar(context),
      body: oauthFeatureSplitBody(
        context: context,
        sidebar: ReleasesList(
          gitProvider: widget.gitProvider,
          remoteWebUrl: widget.remoteWebUrl,
          accessToken: widget.accessToken,
          githubAppOauth: widget.githubAppOauth,
          embedded: true,
          selectedReleaseId: _release.id,
          onSelect: (release) => setState(() => _release = release),
        ),
        body: _buildBody(context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: context.colours.primaryDark,
      surfaceTintColor: Colors.transparent,
      leading: oauthBackButton(context, onPressed: () => Navigator.of(context).maybePop(_busy)),
      title: Text(
        context.t.release,
        style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold, fontSize: textXL),
      ),
      actions: [
        IconButton(
          tooltip: context.t.openInBrowser,
          onPressed: () => _openUrl(_releaseUrl),
          icon: FaIcon(FontAwesomeIcons.arrowUpRightFromSquare, size: textMD, color: context.colours.secondaryLight),
        ),
        PopupMenuButton<String>(
          color: context.colours.secondaryDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
          position: PopupMenuPosition.under,
          icon: FaIcon(FontAwesomeIcons.ellipsisVertical, size: textMD, color: context.colours.secondaryLight),
          onSelected: (value) {
            if (value == 'edit') _edit();
            if (value == 'delete') _delete();
            if (value == 'refresh') _refresh();
            if (value == 'open') _openUrl(_releaseUrl);
          },
          itemBuilder: (context) => [
            _menuItem(context, 'open', FontAwesomeIcons.arrowUpRightFromSquare, context.t.openInBrowser),
            _menuItem(context, 'edit', FontAwesomeIcons.pen, context.t.editRelease),
            _menuItem(context, 'delete', FontAwesomeIcons.trash, context.t.releaseDelete, colour: context.colours.tertiaryNegative),
            _menuItem(context, 'refresh', FontAwesomeIcons.arrowsRotate, context.t.retry),
          ],
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    final base = widget.remoteWebUrl.endsWith('.git') ? widget.remoteWebUrl.substring(0, widget.remoteWebUrl.length - 4) : widget.remoteWebUrl;
    final repoName = parseOwnerRepo(widget.remoteWebUrl).$2;
    final encodedTag = Uri.encodeComponent(_release.tagName);
    return SafeArea(
      top: false,
      child: ListView(
        padding: EdgeInsets.only(left: spaceMD, right: spaceMD, bottom: spaceLG),
        children: [
          Wrap(
            spacing: spaceXXXS,
            runSpacing: spaceXXXS,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_release.isLatest)
                OAuthStatusPill(label: context.t.latest, icon: FontAwesomeIcons.rocket, colour: context.colours.tertiaryPositive),
              if (_release.isDraft) OAuthStatusPill(label: context.t.draft, icon: FontAwesomeIcons.pen, colour: context.colours.secondaryLight),
              if (_release.isPrerelease)
                OAuthStatusPill(label: context.t.preRelease, icon: FontAwesomeIcons.flask, colour: context.colours.tertiaryWarning),
              UiPill(_release.tagName, icon: FontAwesomeIcons.tag),
            ],
          ),
          SizedBox(height: spaceXS),
          Text(
            _title,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textXL, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: spaceXXXS),
          Text(
            sprintf(context.t.releaseMeta, [_release.authorUsername, prRelativeTime(_release.createdAt)]),
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: spaceSM),
          if (_release.description.trim().isEmpty)
            Text(
              context.t.prNoDescription,
              style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontStyle: FontStyle.italic),
            )
          else
            Container(
              padding: EdgeInsets.all(spaceSM),
              decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
              child: prMarkdown(context, _release.description),
            ),
          SizedBox(height: spaceMD),
          Text(
            context.t.releaseAssets.toUpperCase(),
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: spaceXS),
          if (_release.assets.isEmpty)
            Text(
              context.t.noAssets,
              style: TextStyle(color: context.colours.tertiaryLight, fontSize: textSM, fontStyle: FontStyle.italic),
            )
          else
            for (final asset in _release.assets)
              _assetRow(
                context,
                label: asset.size != null
                    ? '${formatBytes(asset.size!)}${asset.downloadCount != null ? ', ${sprintf(context.t.releaseDownloads, [asset.downloadCount])}' : ''}'
                    : (asset.downloadCount != null ? sprintf(context.t.releaseDownloads, [asset.downloadCount]) : context.t.releaseAssets),
                name: asset.name,
                icon: FontAwesomeIcons.fileZipper,
                onDownload: () => _download(asset.downloadUrl, asset.name),
              ),
          _assetRow(
            context,
            label: context.t.sourceCode,
            name: '$repoName-$encodedTag.zip',
            icon: FontAwesomeIcons.fileCode,
            onDownload: () => _download('$base/archive/refs/tags/$encodedTag.zip', '$repoName-${_release.tagName}.zip'),
          ),
        ],
      ),
    );
  }
}

Route createReleaseDetailPageRoute({
  required GitProvider gitProvider,
  required String remoteWebUrl,
  required String accessToken,
  required bool githubAppOauth,
  required Release release,
  bool instant = false,
}) {
  return oauthFeaturePageRoute(
    settings: const RouteSettings(name: "release_detail_page"),
    pageBuilder: (context) => ReleaseDetailPage(
      gitProvider: gitProvider,
      remoteWebUrl: remoteWebUrl,
      accessToken: accessToken,
      githubAppOauth: githubAppOauth,
      release: release,
    ),
    instant: instant,
  );
}
