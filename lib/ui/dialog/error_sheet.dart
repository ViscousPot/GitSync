import 'dart:async';

import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/repo_auth_flow.dart';
import 'package:GitSync/ui/page/settings_main.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

enum _ErrorOperation {
  sync('SYNC'),
  push('PUSH'),
  pull('PULL'),
  fetch('FETCH'),
  commit('COMMIT'),
  clone('CLONE');

  const _ErrorOperation(this.tag);

  final String tag;

  String title(BuildContext context) => switch (this) {
    sync => context.t.errorOpSyncTitle,
    push => context.t.errorOpPushTitle,
    pull => context.t.errorOpPullTitle,
    fetch => context.t.errorOpFetchTitle,
    commit => context.t.errorOpCommitTitle,
    clone => context.t.errorOpCloneTitle,
  };

  String verb(BuildContext context) => switch (this) {
    sync => context.t.errorOpSyncVerb,
    push => context.t.errorOpPushVerb,
    pull => context.t.errorOpPullVerb,
    fetch => context.t.errorOpFetchVerb,
    commit => context.t.errorOpCommitVerb,
    clone => context.t.errorOpCloneVerb,
  };
}

_ErrorOperation? _operationForLogType(LogType? type) => switch (type) {
  LogType.Sync || LogType.SyncException => _ErrorOperation.sync,
  LogType.PushToRepo || LogType.ForcePush || LogType.UploadAndOverwrite || LogType.UploadChanges => _ErrorOperation.push,
  LogType.PullFromRepo || LogType.ForcePull || LogType.DownloadAndOverwrite || LogType.DownloadChanges => _ErrorOperation.pull,
  LogType.FetchRemote => _ErrorOperation.fetch,
  LogType.Commit || LogType.AmendCommit => _ErrorOperation.commit,
  LogType.Clone => _ErrorOperation.clone,
  _ => null,
};

enum _ErrorActionKind { repair, reauth, settings, guide }

class _ErrorAction {
  const _ErrorAction({required this.kind, required this.label, required this.icon, required this.description, this.confirm, required this.onPressed});

  final _ErrorActionKind kind;
  final String label;
  final FaIconData icon;
  final String description;
  final String? confirm;
  final Future<void> Function([int? repomanRepoindex])? onPressed;
}

class _ErrorInfo {
  const _ErrorInfo(this.message, {this.action});

  final String message;
  final _ErrorAction? action;
}

Future<void> _openAndroidFilenameGuide([int? _]) async => await launchUrl(Uri.parse(androidLimitedFilepathCharactersLink));

Map<List<String>, _ErrorInfo> _errorInfos(BuildContext context, int? repoIndex) {
  Future<void> runWithRepo(LogType type, [int? _]) async =>
      await runGitOperation(type, (event) => event, repoIndex == null ? null : {'repoman_repoIndex': repoIndex});
  Future<void> discardGitIndex([int? index]) async => await runWithRepo(LogType.DiscardGitIndex, index);
  Future<void> recreateGitIndex([int? index]) async => await runWithRepo(LogType.RecreateGitIndex, index);
  Future<void> discardFetchHead([int? index]) async => await runWithRepo(LogType.DiscardFetchHead, index);
  Future<void> pruneCorruptedObjects([int? index]) async => await runWithRepo(LogType.PruneCorruptedObjects, index);
  Future<void> toggleMmap([int? _]) async {
    final disabled = await repoManager.getBool(StorageKey.repoman_disableMmap);
    await GitManager.setDisableMmap(!disabled);
  }

  _ErrorInfo indexInfo(Future<void> Function([int?]) onPressed) => _ErrorInfo(
    context.t.errorIndexDamagedMessage,
    action: _ErrorAction(
      kind: _ErrorActionKind.repair,
      label: context.t.errorRepairIndexLabel,
      icon: FontAwesomeIcons.hammer,
      description: context.t.errorRepairIndexDescription,
      confirm: context.t.errorRepairIndexConfirm,
      onPressed: onPressed,
    ),
  );

  final lockInfo = _ErrorInfo(
    context.t.errorIndexLockedMessage,
    action: _ErrorAction(
      kind: _ErrorActionKind.repair,
      label: context.t.errorRemoveLockLabel,
      icon: FontAwesomeIcons.unlock,
      description: context.t.errorRemoveLockDescription,
      confirm: context.t.errorRemoveLockConfirm,
      onPressed: discardGitIndex,
    ),
  );

  final reauthAction = _ErrorAction(
    kind: _ErrorActionKind.reauth,
    label: context.t.errorReauthLabel,
    icon: FontAwesomeIcons.key,
    description: context.t.errorReauthDescription,
    onPressed: null,
  );

  return {
    [invalidIndexHeaderError]: indexInfo(discardGitIndex),
    [invalidDataInIndexInvalidEntry]: indexInfo(discardGitIndex),
    [invalidDataInIndexExtensionIsTruncated]: indexInfo(discardGitIndex),
    [failedToReadIndexError]: indexInfo(recreateGitIndex),
    [theIndexIsLockedError]: lockInfo,
    [theIndexIsLocked]: lockInfo,
    [corruptedLooseFetchHead]: _ErrorInfo(
      context.t.errorFetchRecordDamagedMessage,
      action: _ErrorAction(
        kind: _ErrorActionKind.repair,
        label: context.t.errorClearFetchLabel,
        icon: FontAwesomeIcons.broom,
        description: context.t.errorClearFetchDescription,
        confirm: context.t.errorClearFetchConfirm,
        onPressed: discardFetchHead,
      ),
    ),
    [corruptedLooseObjectError]: _ErrorInfo(
      context.t.errorDataDamagedMessage,
      action: _ErrorAction(
        kind: _ErrorActionKind.repair,
        label: context.t.errorRemoveDamagedLabel,
        icon: FontAwesomeIcons.hammer,
        description: context.t.errorRemoveDamagedDescription,
        confirm: context.t.errorRemoveDamagedConfirm,
        onPressed: pruneCorruptedObjects,
      ),
    ),
    [androidInvalidCharacterInFilenamePrefix, androidInvalidCharacterInFilenameSuffix]: _ErrorInfo(
      context.t.errorAndroidFilenameMessage,
      action: _ErrorAction(
        kind: _ErrorActionKind.guide,
        label: context.t.errorOpenGuideLabel,
        icon: FontAwesomeIcons.solidFileLines,
        description: context.t.errorOpenGuideDescription,
        onPressed: _openAndroidFilenameGuide,
      ),
    ),
    [emptyNameOrEmail]: _ErrorInfo(
      context.t.errorAuthorMissingMessage,
      action: _ErrorAction(
        kind: _ErrorActionKind.settings,
        label: context.t.errorSetAuthorLabel,
        icon: FontAwesomeIcons.userPen,
        description: context.t.errorSetAuthorDescription,
        onPressed: null,
      ),
    ),
    [errorReadingZlibStream]: _ErrorInfo(
      context.t.errorMmapMessage,
      action: _ErrorAction(
        kind: _ErrorActionKind.repair,
        label: context.t.errorToggleMmapLabel,
        icon: FontAwesomeIcons.solidHardDrive,
        description: context.t.errorToggleMmapDescription,
        onPressed: toggleMmap,
      ),
    ),
    [failedToResolveAddress]: _ErrorInfo(context.t.errorNetworkResolveMessage),
    [failedHostLookup]: _ErrorInfo(context.t.errorNetworkResolveMessage),
    [networkUnavailable]: _ErrorInfo(context.t.errorOfflineMessage),
    ['authentication required']: _ErrorInfo(context.t.errorAuthRejectedMessage, action: reauthAction),
    ['Authentication method mismatch']: _ErrorInfo(context.t.errorAuthMismatchMessage, action: reauthAction),
  };
}

Map<String, _ErrorInfo> _classFallbacks(BuildContext context) {
  final reauthAction = _ErrorAction(
    kind: _ErrorActionKind.reauth,
    label: context.t.errorReauthLabel,
    icon: FontAwesomeIcons.key,
    description: context.t.errorReauthDescription,
    onPressed: null,
  );
  return {
    'Net': _ErrorInfo(context.t.errorClassNetMessage),
    'Http': _ErrorInfo(context.t.errorClassHttpMessage),
    'Ssl': _ErrorInfo(context.t.errorClassSslMessage),
    'Ssh': _ErrorInfo(context.t.errorClassSshMessage, action: reauthAction),
    'Index': _ErrorInfo(context.t.errorClassCorruptedMessage),
    'Odb': _ErrorInfo(context.t.errorClassCorruptedMessage),
    'Reference': _ErrorInfo(context.t.errorClassCorruptedMessage),
    'Os': _ErrorInfo(context.t.errorClassFileMessage),
    'Filesystem': _ErrorInfo(context.t.errorClassFileMessage),
    'Merge': _ErrorInfo(context.t.errorClassLocalChangesMessage),
    'Checkout': _ErrorInfo(context.t.errorClassLocalChangesMessage),
  };
}

_ErrorInfo _resolveErrorInfo(BuildContext context, String error, _ErrorOperation? operation, int? repoIndex) {
  for (final entry in _errorInfos(context, repoIndex).entries) {
    if (entry.key.every(error.contains)) return entry.value;
  }
  final errorClass = RegExp(r'class=(\w+)').firstMatch(error)?.group(1);
  final fallback = _classFallbacks(context)[errorClass];
  if (fallback != null) return fallback;
  final verb = operation?.verb(context) ?? context.t.errorUnknownVerb;
  return _ErrorInfo(sprintf(context.t.errorUnknownMessage, [verb]));
}

late final GlobalKey errorSheetKey = GlobalKey();

Future<void> showErrorSheet(
  BuildContext context,
  String error,
  FutureOr<void> Function()? callback, {
  LogType? type,
  DateTime? time,
  int? repoIndex,
  FutureOr<void> Function()? onRetry,
}) => showUiSheet<void>(
  context,
  builder: (_) => ErrorSheet(key: errorSheetKey, error: error, callback: callback, type: type, time: time, repoIndex: repoIndex, onRetry: onRetry),
);

class ErrorSheet extends ConsumerStatefulWidget {
  const ErrorSheet({super.key, required this.error, required this.callback, this.type, this.time, this.repoIndex, this.onRetry});

  final String error;
  final FutureOr<void> Function()? callback;
  final LogType? type;
  final DateTime? time;
  final int? repoIndex;
  final FutureOr<void> Function()? onRetry;

  @override
  ConsumerState<ErrorSheet> createState() => _ErrorSheetState();
}

enum _ErrorPhase { idle, confirming, running, fixed }

class _ErrorSheetState extends ConsumerState<ErrorSheet> {
  _ErrorPhase _phase = _ErrorPhase.idle;
  bool _reporting = false;
  bool _detailsExpanded = false;
  bool _copied = false;
  String? _versionLabel;
  int? _currentRepoIndex;
  int? _repoCount;
  Timer? _copiedTimer;

  bool get _hasErrorRepo => widget.repoIndex == null || _repoCount == null || (widget.repoIndex! >= 0 && widget.repoIndex! < _repoCount!);

  bool get _isForeignRepo => widget.repoIndex != null && _currentRepoIndex != null && widget.repoIndex != _currentRepoIndex;

  bool _requiresRepo(_ErrorAction? action) =>
      action != null &&
      (action.kind == _ErrorActionKind.repair || action.kind == _ErrorActionKind.reauth || action.kind == _ErrorActionKind.settings);

  @override
  void initState() {
    super.initState();
    _loadVersionLabel();
    _loadRepoState();
  }

  Future<void> _loadRepoState() async {
    final current = await repoManager.getInt(StorageKey.repoman_repoIndex);
    final names = await repoManager.getStringList(StorageKey.repoman_repoNames);
    if (!mounted) return;
    setState(() {
      _currentRepoIndex = current;
      _repoCount = names.length;
    });
  }

  Future<void> _loadVersionLabel() async {
    try {
      final entries = await Logger.generateDeviceInfoEntries();
      String? value(String key) => entries.firstWhereOrNull((entry) => entry.$1 == key)?.$2;
      final appVersion = value('App Version')?.split('+').first;
      final platform = value('Platform');
      final osVersion = value('OS Version');
      if (appVersion == null || platform == null || osVersion == null) return;
      if (!mounted) return;
      setState(() => _versionLabel = 'v$appVersion · $platform $osVersion');
    } catch (_) {}
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  void _close() {
    Navigator.of(context).canPop() ? Navigator.pop(context) : null;
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.error));
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _runAction(_ErrorAction action) async {
    if (_phase == _ErrorPhase.running) return;
    switch (action.kind) {
      case _ErrorActionKind.guide:
        await action.onPressed!();
        if (mounted) _close();
      case _ErrorActionKind.repair:
        setState(() => _phase = _ErrorPhase.running);
        await action.onPressed!();
        if (!mounted) return;
        setState(() => _phase = _ErrorPhase.fixed);
      case _ErrorActionKind.reauth:
        final authenticated = await pickRepoAuth(context, ref, repoIndex: widget.repoIndex);
        if (mounted && authenticated) _close();
      case _ErrorActionKind.settings:
        final navigator = Navigator.of(context, rootNavigator: true);
        final route = createSettingsMainRoute(context, {});
        final pusher = workspaceRoutePusher;
        _close();
        if (pusher != null) {
          await pusher(route);
        } else {
          await navigator.push(route);
        }
    }
  }

  Future<void> _retry() async {
    final retry = widget.onRetry;
    if (retry == null || _phase == _ErrorPhase.running) return;
    setState(() => _phase = _ErrorPhase.running);
    _close();
    await retry();
  }

  void _onActionPressed(_ErrorAction action) {
    if (_phase == _ErrorPhase.confirming) {
      _runAction(action);
      return;
    }
    if (action.confirm != null) {
      setState(() => _phase = _ErrorPhase.confirming);
      return;
    }
    _runAction(action);
  }

  Future<void> _report() async {
    if (_reporting || widget.callback == null) return;
    setState(() => _reporting = true);
    try {
      await widget.callback!();
    } finally {
      if (mounted) {
        setState(() => _reporting = false);
        _close();
      }
    }
  }

  Widget _card(BuildContext context, {required String label, required Widget child, Color? labelColour, Color? borderColour}) => Container(
    padding: EdgeInsets.all(spaceSM),
    decoration: BoxDecoration(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      border: borderColour == null ? null : Border.all(color: borderColour, width: 1.5),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label.toUpperCase(), style: uiTinyLabelStyle(context).copyWith(color: labelColour)),
        SizedBox(height: spaceXXS),
        child,
      ],
    ),
  );

  Widget _actionButton(
    BuildContext context,
    String label, {
    required Color background,
    required Color foreground,
    required VoidCallback? onPressed,
    FaIconData? icon,
    bool loading = false,
  }) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(background),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: textSM,
            height: textSM,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        else if (icon != null)
          FaIcon(icon, size: textSM, color: foreground),
        if (loading || icon != null) SizedBox(width: spaceXS),
        Flexible(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: foreground, fontSize: textSM, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  Widget _iconAction(BuildContext context, FaIconData icon, String label, VoidCallback onTap, {Color? colour}) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.all(cornerRadiusSM),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: spaceXXS, vertical: spaceXXXS),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(icon, size: textSM, color: colour ?? context.colours.secondaryLight),
          SizedBox(width: spaceXXXS),
          Text(
            label.toUpperCase(),
            style: TextStyle(color: colour ?? context.colours.secondaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    ),
  );

  Widget _actionBlock(BuildContext context, _ErrorAction action) {
    final confirming = _phase == _ErrorPhase.confirming;
    final running = _phase == _ErrorPhase.running;
    return Container(
      padding: EdgeInsets.all(spaceSM),
      decoration: BoxDecoration(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        border: Border.all(color: context.colours.primaryPositive.withAlpha(confirming ? 255 : 90), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            (confirming ? context.t.errorAreYouSure : context.t.errorSuggestedFix).toUpperCase(),
            style: uiTinyLabelStyle(context).copyWith(color: context.colours.primaryPositive),
          ),
          SizedBox(height: spaceXXS),
          Text(
            confirming ? action.confirm! : action.description,
            style: TextStyle(color: context.colours.secondaryLight, fontSize: textSM, height: 1.35),
          ),
          SizedBox(height: spaceSM),
          Row(
            children: [
              if (confirming) ...[
                Expanded(
                  child: _actionButton(
                    context,
                    context.t.cancel,
                    background: context.colours.tertiaryDark,
                    foreground: context.colours.primaryLight,
                    onPressed: running ? null : () => setState(() => _phase = _ErrorPhase.idle),
                  ),
                ),
                SizedBox(width: spaceXS),
              ],
              Expanded(
                child: _actionButton(
                  context,
                  action.label,
                  icon: action.icon,
                  loading: running,
                  background: context.colours.primaryPositive,
                  foreground: context.colours.primaryDark,
                  onPressed: running ? null : () => _onActionPressed(action),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _technicalDetails(BuildContext context) {
    final style = TextStyle(
      color: context.colours.tertiaryNegative,
      fontSize: textXS,
      fontFamily: 'RobotoMono',
      fontWeight: FontWeight.w600,
      height: 1.4,
    );
    return _card(
      context,
      label: context.t.errorTechnicalDetails,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final overflows = (TextPainter(
            text: TextSpan(text: widget.error, style: style),
            maxLines: 4,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: constraints.maxWidth - spaceXS * 2)).didExceedMaxLines;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onLongPress: _copy,
                child: Container(
                  padding: EdgeInsets.all(spaceXS),
                  decoration: BoxDecoration(color: context.colours.primaryDark.withAlpha(150), borderRadius: BorderRadius.all(cornerRadiusSM)),
                  constraints: BoxConstraints(maxHeight: _detailsExpanded ? MediaQuery.sizeOf(context).height / 3 : double.infinity),
                  child: SingleChildScrollView(
                    child: Text(
                      widget.error,
                      maxLines: _detailsExpanded ? null : 4,
                      overflow: _detailsExpanded ? null : TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                ),
              ),
              SizedBox(height: spaceXXS),
              Row(
                children: [
                  Expanded(child: Text(_versionLabel ?? '', style: uiTinyLabelStyle(context))),
                  _iconAction(
                    context,
                    _copied ? FontAwesomeIcons.clipboardCheck : FontAwesomeIcons.solidCopy,
                    _copied ? context.t.errorCopied : context.t.copy,
                    _copy,
                    colour: _copied ? context.colours.primaryPositive : null,
                  ),
                  if (overflows) ...[
                    SizedBox(width: spaceXS),
                    _iconAction(
                      context,
                      _detailsExpanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown,
                      _detailsExpanded ? context.t.errorDetailsLess : context.t.errorDetailsMore,
                      () => setState(() => _detailsExpanded = !_detailsExpanded),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _footer(BuildContext context, _ErrorInfo info) {
    if (_phase == _ErrorPhase.fixed) {
      return Row(
        children: [
          uiSheetActionButton(context, context.t.dismiss, onPressed: _close),
          if (widget.onRetry != null) ...[
            SizedBox(width: spaceXS),
            Expanded(
              child: _actionButton(
                context,
                context.t.errorRetryLabel,
                icon: FontAwesomeIcons.arrowRotateRight,
                background: context.colours.primaryPositive,
                foreground: context.colours.primaryDark,
                onPressed: _retry,
              ),
            ),
          ],
        ],
      );
    }
    final running = _phase == _ErrorPhase.running;
    final report = widget.callback == null
        ? _actionButton(
            context,
            context.t.ok,
            background: context.colours.primaryPositive,
            foreground: context.colours.primaryDark,
            onPressed: _close,
          )
        : _actionButton(
            context,
            context.t.errorReportBug,
            icon: FontAwesomeIcons.bug,
            loading: _reporting,
            background: context.colours.tertiaryDark,
            foreground: context.colours.tertiaryNegative,
            onPressed: _reporting ? null : _report,
          );
    final tryAgain = widget.onRetry == null
        ? null
        : _actionButton(
            context,
            context.t.errorRetryLabel,
            icon: FontAwesomeIcons.arrowRotateRight,
            loading: running,
            background: context.colours.tertiaryDark,
            foreground: context.colours.primaryLight,
            onPressed: running ? null : _retry,
          );
    final buttons = <Widget>[if (tryAgain != null) tryAgain, report];
    return Row(
      children: [
        uiSheetActionButton(context, context.t.dismiss, onPressed: _close),
        if (buttons.length < 2) Spacer(),
        for (final button in buttons) ...[SizedBox(width: spaceXS), buttons.length < 2 ? button : Expanded(child: button)],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final operation = _operationForLogType(widget.type);
    var info = _resolveErrorInfo(context, widget.error, operation, widget.repoIndex);
    if ((!_hasErrorRepo && _requiresRepo(info.action)) || (_isForeignRepo && info.action?.kind == _ErrorActionKind.settings)) {
      info = _ErrorInfo(info.message);
    }
    final fixed = _phase == _ErrorPhase.fixed;
    final colour = fixed ? context.colours.primaryPositive : context.colours.tertiaryNegative;
    final title = fixed
        ? context.t.errorFixedTitle
        : (operation?.title(context) ?? (widget.callback == null ? context.t.cloneFailed : context.t.errorOccurredTitle));
    final subtitleParts = [
      operation?.tag ?? widget.type?.name.toUpperCase(),
      if (widget.time != null) DateFormat('HH:mm').format(widget.time!.toLocal()),
    ].whereType<String>().toList();
    final subtitle = subtitleParts.isEmpty ? null : subtitleParts.join(' · ');

    return UiSheetFrame(
      title: title,
      subtitle: subtitle,
      subtitleStyle: uiTinyLabelStyle(context),
      titleLeading: Container(
        width: spaceLG + spaceXS,
        height: spaceLG + spaceXS,
        decoration: BoxDecoration(color: colour.withAlpha(40), shape: BoxShape.circle),
        child: Center(
          child: FaIcon(fixed ? FontAwesomeIcons.check : FontAwesomeIcons.triangleExclamation, size: textLG, color: colour),
        ),
      ),
      titleHelp: IconButton(
        onPressed: () async => await launchUrl(Uri.parse(troubleshootingLink)),
        tooltip: context.t.troubleshooting,
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(spaceXXXS)),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: FaIcon(FontAwesomeIcons.circleQuestion, size: textLG, color: context.colours.secondaryLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fixed)
            _card(
              context,
              label: context.t.errorFixedLabel,
              labelColour: context.colours.primaryPositive,
              child: Text(
                context.t.errorFixedMessage,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500, height: 1.35),
              ),
            )
          else ...[
            _card(
              context,
              label: context.t.errorWhatHappened,
              child: Text(
                info.message,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500, height: 1.35),
              ),
            ),
            if (info.action != null) ...[SizedBox(height: spaceSM), _actionBlock(context, info.action!)],
          ],
          SizedBox(height: spaceSM),
          _technicalDetails(context),
        ],
      ),
      footer: _footer(context, info),
    );
  }
}
