import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/type/git_provider.dart';
import 'package:GitSync/ui/component/button_setting.dart';
import 'package:GitSync/ui/component/sync_client_mode_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:showcaseview/showcaseview.dart';
import '../../../api/helper.dart';
import '../../../api/manager/git_manager.dart';
import '../../../constant/dimens.dart';
import '../../../constant/strings.dart';
import '../../../global.dart';
import '../../../ui/component/item_setting.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/dialog/settings_sheets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsMain extends ConsumerStatefulWidget {
  const SettingsMain({super.key, this.showcaseAuthorDetails = false, this.openGlobalSettings});

  final bool showcaseAuthorDetails;
  final VoidCallback? openGlobalSettings;

  @override
  ConsumerState<SettingsMain> createState() => _SettingsMain();
}

class _SettingsMain extends ConsumerState<SettingsMain> with WidgetsBindingObserver, TickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _borderVisible = false;
  final _controller = ScrollController();
  late final _authorDetailsKey = GlobalKey();
  bool atTop = true;
  bool unstaging = false;
  bool ignoreChanged = false;
  final _landscapeScrollControllerLeft = ScrollController();
  final _landscapeScrollControllerRight = ScrollController();
  late Future<String?> _commitSigningKeyFuture;

  Future<String> readGitignore = runGitOperation<String>(LogType.ReadGitIgnore, (event) => event?["result"] ?? "");
  Future<String> readGitInfoExclude = runGitOperation<String>(LogType.ReadGitInfoExclude, (event) => event?["result"] ?? "");
  Future<bool> getDisableSsl = runGitOperation<bool>(LogType.GetDisableSsl, (event) => event?["result"] ?? false);

  static const duration = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      atTop = _controller.offset <= 0;
      if (mounted) setState(() {});
    });

    _landscapeScrollControllerLeft.addListener(() {
      if (_landscapeScrollControllerLeft.offset != _landscapeScrollControllerRight.offset &&
          _landscapeScrollControllerLeft.offset <= _landscapeScrollControllerRight.position.maxScrollExtent) {
        _landscapeScrollControllerRight.jumpTo(_landscapeScrollControllerLeft.offset);
      }
    });
    _landscapeScrollControllerRight.addListener(() {
      if (_landscapeScrollControllerLeft.offset != _landscapeScrollControllerRight.offset &&
          _landscapeScrollControllerRight.offset <= _landscapeScrollControllerLeft.position.maxScrollExtent) {
        _landscapeScrollControllerLeft.jumpTo(_landscapeScrollControllerRight.offset);
      }
    });

    _pulseController = AnimationController(duration: duration, vsync: this);
    _pulseController.stop();

    _pulseController.addListener(() {
      _borderVisible = _pulseController.value > 0.5;
      if (mounted) setState(() {});
    });

    _commitSigningKeyFuture = uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);

    if (widget.showcaseAuthorDetails) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        ShowCaseWidget.of(context).startShowCase([_authorDetailsKey]);
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void writeGitignore(String gitignoreString) async {
    if (!ignoreChanged) {
      ignoreChanged = true;
      _pulseController.repeat(reverse: true);
      if (mounted) setState(() {});
    }

    await runGitOperation(LogType.WriteGitIgnore, (event) => event, {"gitignoreString": gitignoreString});
    readGitignore = runGitOperation<String>(LogType.ReadGitIgnore, (event) => event?["result"] ?? "");
  }

  void writeGitInfoExclude(String gitInfoExcludeString) async {
    if (!ignoreChanged) {
      ignoreChanged = true;
      _pulseController.repeat(reverse: true);
      if (mounted) setState(() {});
    }
    await runGitOperation(LogType.WriteGitInfoExclude, (event) => event, {"gitInfoExcludeString": gitInfoExcludeString});
    readGitInfoExclude = runGitOperation<String>(LogType.ReadGitInfoExclude, (event) => event?["result"] ?? "");
  }

  Future<void> _openAuthorSheet() async {
    final name = await ref.read(authorNameProvider.future).catchError((_) => "");
    final email = await ref.read(authorEmailProvider.future).catchError((_) => "");
    if (!mounted) return;
    final result = await showAuthorSettingsSheet(
      context,
      title: context.t.authorTitle,
      subtitle: context.t.authorSheetSubtitle,
      initialName: name,
      initialEmail: email,
      nameLabel: context.t.authorNameLabel,
      emailLabel: context.t.authorEmailLabel,
    );
    if (result == null || !mounted) return;
    await ref.read(authorNameProvider.notifier).set(result.$1);
    await ref.read(authorEmailProvider.notifier).set(result.$2);
    if (mounted) setState(() {});
  }

  Future<void> _openSyncMessageSheet() async {
    final message = await ref.read(syncMessageProvider.future).catchError((_) => "");
    final timeFormat = await uiSettingsManager.getSyncMessageTimeFormat();
    if (!mounted) return;
    final result = await showSyncMessageSettingsSheet(
      context,
      title: context.t.syncMessageTitle,
      subtitle: context.t.syncMessageSheetSubtitle,
      initialMessage: message,
      initialTimeFormat: timeFormat,
      messageLabel: context.t.syncMessageLabel,
      timeFormatLabel: context.t.syncMessageTimeFormatLabel,
    );
    if (result == null || !mounted) return;
    await ref.read(syncMessageProvider.notifier).set(result.$1);
    await uiSettingsManager.setStringNullable(StorageKey.setman_syncMessageTimeFormat, result.$2);
    if (mounted) setState(() {});
  }

  Future<void> _openCommitSigningSheet() async {
    await showCommitSigningSheet(
      context,
      onChanged: () {
        if (!mounted) return;
        setState(() {
          _commitSigningKeyFuture = uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);
        });
      },
    );
    if (!mounted) return;
    setState(() {
      _commitSigningKeyFuture = uiSettingsManager.getStringNullable(StorageKey.setman_gitCommitSigningKey);
    });
  }

  Future<void> _openPostFooterSheet() async {
    final current = await ref.read(postFooterProvider.future).catchError((_) => "");
    if (!mounted) return;
    final result = await showPostFooterSettingsSheet(context, initial: current);
    if (result == null || !mounted) return;
    await ref.read(postFooterProvider.notifier).set(result);
    if (mounted) setState(() {});
  }

  Widget _authorRow(BuildContext context, String name, String email) {
    final summary = [name.trim(), email.trim()].where((value) => value.isNotEmpty).join(" · ");
    return Showcase(
      key: _authorDetailsKey,
      description: context.t.authorDetailsShowcasePrompt,
      tooltipBackgroundColor: context.colours.tertiaryInfo,
      textColor: context.colours.secondaryDark,
      targetBorderRadius: BorderRadius.all(cornerRadiusMD),
      descTextStyle: TextStyle(fontSize: textMD, fontWeight: FontWeight.w500, color: context.colours.primaryDark),
      targetPadding: EdgeInsets.all(spaceSM),
      child: UiSettingsRow(
        icon: FontAwesomeIcons.solidUser,
        title: context.t.authorTitle,
        subtitle: summary.isEmpty ? context.t.authorSheetSubtitle : summary,
        onTap: _openAuthorSheet,
      ),
    );
  }

  Widget _syncMessageRow(BuildContext context, String message) => UiSettingsRow(
    icon: FontAwesomeIcons.solidMessage,
    title: context.t.syncMessageLabel,
    subtitle: message.trim().isEmpty ? context.t.syncMessageSheetSubtitle : message,
    onTap: _openSyncMessageSheet,
  );

  Widget _commitSigningRow(BuildContext context) => FutureBuilder<String?>(
    future: _commitSigningKeyFuture,
    builder: (context, snapshot) {
      final key = snapshot.data;
      final provider = ref.watch(gitProviderProvider).valueOrNull;
      final usingAuthKey = provider == GitProvider.SSH && key == "";
      final imported = (key != null && key.isNotEmpty) || usingAuthKey;
      return UiSettingsRow(
        icon: FontAwesomeIcons.key,
        title: context.t.commitSigningTitle,
        subtitle: imported ? (usingAuthKey ? context.t.authKeyInUse : context.t.commitKeyImported) : context.t.noKeyImported,
        status: imported ? context.t.statusOn : context.t.statusOff,
        iconColour: imported ? context.colours.tertiaryPositive : null,
        onTap: _openCommitSigningSheet,
      );
    },
  );

  Widget _postFooterRow(BuildContext context, String postFooter) {
    final status = postFooter == defaultPostFooter ? null : (postFooter.trim().isEmpty ? context.t.statusOff : context.t.custom);
    return UiSettingsRow(
      icon: FontAwesomeIcons.solidComment,
      title: context.t.postFooterTitle,
      subtitle: context.t.postFooterSheetSubtitle,
      status: status,
      onTap: _openPostFooterSheet,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authorName = ref.watch(authorNameProvider).valueOrNull ?? "";
    final authorEmail = ref.watch(authorEmailProvider).valueOrNull ?? "";
    final syncMessage = ref.watch(syncMessageProvider).valueOrNull ?? "";
    final gitDirPath = ref.watch(gitDirPathProvider).valueOrNull;
    final provider = ref.watch(gitProviderProvider).valueOrNull;
    final isOAuth = provider?.isOAuthProvider ?? false;
    final postFooter = ref.watch(postFooterProvider).valueOrNull ?? "";
    return Scaffold(
      backgroundColor: context.colours.primaryDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: context.colours.secondaryDark,
          systemNavigationBarColor: context.colours.secondaryDark,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        leading: getBackButton(context, () => Navigator.of(context).canPop() ? Navigator.pop(context) : null),
        centerTitle: true,
        title: Text(
          context.t.settings.toUpperCase(),
          style: TextStyle(color: context.colours.primaryLight, fontWeight: FontWeight.bold),
        ),
      ),
      body: BetterOrientationBuilder(
        builder: (context, orientation) => ShaderMask(
          shaderCallback: (Rect rect) {
            return LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [atTop ? Colors.transparent : Colors.black, Colors.transparent, Colors.transparent, Colors.transparent],
              stops: [0.0, 0.1, 0.9, 1.0],
            ).createShader(rect);
          },
          blendMode: BlendMode.dstOut,
          child: SingleChildScrollView(
            key: Key('settings'),
            scrollDirection: orientation == Orientation.portrait ? Axis.vertical : Axis.horizontal,
            controller: _controller,
            child: Container(
              width: orientation == Orientation.portrait
                  ? null
                  : MediaQuery.of(context).size.width -
                        (MediaQuery.of(context).systemGestureInsets.right == 48 || MediaQuery.of(context).systemGestureInsets.left == 48
                            ? MediaQuery.of(context).systemGestureInsets.right + MediaQuery.of(context).systemGestureInsets.left
                            : 0),
              padding: EdgeInsets.only(left: spaceMD + spaceSM, right: spaceMD + spaceSM),
              child: Flex(
                direction: orientation == Orientation.portrait ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  (orientation == Orientation.portrait
                      ? (List<Widget> children) =>
                            Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.start, children: children)
                      : (List<Widget> children) => Expanded(
                          child: ShaderMask(
                            shaderCallback: (Rect rect) {
                              return LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.transparent, Colors.transparent, Colors.black],
                                stops: [0, 0.05, 0.95, 1.0],
                              ).createShader(rect);
                            },
                            blendMode: BlendMode.dstOut,
                            child: SingleChildScrollView(
                              controller: _landscapeScrollControllerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: children,
                              ),
                            ),
                          ),
                        ))([
                    SizedBox(height: spaceXXS),
                    SyncClientModeToggle(),
                    if (gitDirPath != null) ...[
                      SizedBox(height: spaceSM),
                      FutureBuilder(
                        future: getDisableSsl,
                        builder: (context, snapshot) => TextButton.icon(
                          onPressed: () async {
                            await runGitOperation(LogType.SetDisableSsl, (event) => event, {"disable": !(snapshot.data ?? false)});
                            getDisableSsl = runGitOperation<bool>(LogType.GetDisableSsl, (event) => event?["result"] ?? false);
                            if (mounted) setState(() {});
                          },
                          style: ButtonStyle(shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD)))),
                          label: SizedBox(
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.t.disableSsl.toUpperCase(),
                                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  context.t.disableSslDescription,
                                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: FaIcon(
                            snapshot.data == true ? FontAwesomeIcons.solidSquareCheck : FontAwesomeIcons.squareCheck,
                            color: context.colours.primaryPositive,
                            size: textLG,
                          ),
                        ),
                      ),
                      SizedBox(height: spaceSM),
                      FutureBuilder(
                        future: uiSettingsManager.getBool(StorageKey.setman_optimisedSyncExperimental),
                        builder: (context, optimisedSyncSnapshot) => TextButton.icon(
                          onPressed: () async {
                            await uiSettingsManager.setBool(StorageKey.setman_optimisedSyncExperimental, !(optimisedSyncSnapshot.data ?? false));
                            if (mounted) setState(() {});
                          },
                          style: ButtonStyle(shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD)))),
                          label: SizedBox(
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${context.t.optimisedSync.toUpperCase()} (${context.t.experimental.toLowerCase()})".toUpperCase(),
                                  style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  context.t.optimisedSyncDescription,
                                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: FaIcon(
                            optimisedSyncSnapshot.data == true ? FontAwesomeIcons.solidSquareCheck : FontAwesomeIcons.squareCheck,
                            color: context.colours.primaryPositive,
                            size: textLG,
                          ),
                        ),
                      ),
                    ],
                    UiSectionLabel(context.t.commitSectionTitle),
                    _authorRow(context, authorName, authorEmail),
                    _syncMessageRow(context, syncMessage),
                    _commitSigningRow(context),
                    if (isOAuth) ...[UiSectionLabel(context.t.oauthFeaturesSection), _postFooterRow(context, postFooter)],
                    if (orientation == Orientation.landscape) SizedBox(height: spaceLG),
                  ]),

                  if (orientation == Orientation.landscape) SizedBox(width: spaceLG),

                  (orientation == Orientation.portrait
                      ? (List<Widget> children) =>
                            Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.start, children: children)
                      : (List<Widget> children) => Expanded(
                          child: ShaderMask(
                            shaderCallback: (Rect rect) {
                              return LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.transparent, Colors.transparent, Colors.black],
                                stops: [0, 0.05, 0.95, 1.0],
                              ).createShader(rect);
                            },
                            blendMode: BlendMode.dstOut,
                            child: SingleChildScrollView(
                              controller: _landscapeScrollControllerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: children,
                              ),
                            ),
                          ),
                        ))([
                    ...ref.watch(gitDirPathProvider).valueOrNull == null
                        ? []
                        : [
                            TextButton(
                              onPressed: () async {
                                unstaging = true;
                                if (mounted) setState(() {});
                                await runGitOperation(LogType.UntrackAll, (event) => event);
                                unstaging = false;
                                ignoreChanged = false;
                                _pulseController.stop();
                                if (mounted) setState(() {});
                              },
                              style: ButtonStyle(
                                alignment: Alignment.center,
                                backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceMD)),
                                animationDuration: duration,
                                shape: WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(cornerRadiusMD),
                                    side: ignoreChanged || unstaging
                                        ? (_borderVisible
                                              ? BorderSide(color: context.colours.secondaryLight, width: spaceXXXS)
                                              : BorderSide(color: context.colours.secondaryLight.withAlpha(150), width: spaceXXXS - 2))
                                        : BorderSide.none,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: textMD,
                                    width: textMD,
                                    child: CircularProgressIndicator(color: !unstaging ? Colors.transparent : context.colours.primaryLight),
                                  ),
                                  SizedBox(width: spaceSM),
                                  Padding(
                                    padding: EdgeInsets.only(left: spaceXS),
                                    child: Text(
                                      context.t.untrackAll.toUpperCase(),
                                      style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(width: textMD + spaceSM),
                                ],
                              ),
                            ),
                            SizedBox(height: spaceMD),
                            ItemSetting(
                              setFn: writeGitignore,
                              getFn: demo ? () async => "" : () => readGitignore,
                              title: context.t.gitIgnore,
                              description: context.t.gitIgnoreDescription,
                              hint: context.t.gitIgnoreHint,
                              maxLines: -1,
                              minLines: -1,
                              isTextArea: true,
                            ),
                            SizedBox(height: spaceMD),
                            ItemSetting(
                              setFn: writeGitInfoExclude,
                              getFn: demo ? () async => "" : () => readGitInfoExclude,
                              title: context.t.gitInfoExclude,
                              description: context.t.gitInfoExcludeDescription,
                              hint: context.t.gitInfoExcludeHint,
                              maxLines: -1,
                              minLines: -1,
                              isTextArea: true,
                            ),
                          ],
                    SizedBox(height: spaceMD),
                    ButtonSetting(
                      text: context.t.moreOptions,
                      icon: FontAwesomeIcons.ellipsisVertical,
                      onPressed: () async {
                        widget.openGlobalSettings?.call();
                      },
                    ),
                    SizedBox(height: spaceLG),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@pragma('vm:entry-point')
Route<String?> createSettingsMainRoute(BuildContext context, Object? args) {
  final argsMap = (args as Map).cast<String, dynamic>();

  return PageRouteBuilder(
    settings: const RouteSettings(name: settings_main),
    pageBuilder: (context, animation, secondaryAnimation) => ShowCaseWidget(
      builder: (context) => SettingsMain(
        showcaseAuthorDetails: argsMap["showcaseAuthorDetails"] == true,
        openGlobalSettings: argsMap["openGlobalSettings"] as VoidCallback?,
      ),
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
