import 'dart:async';

import 'package:GitSync/api/logger.dart';
import 'package:GitSync/api/manager/git_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

Map<List<String>, (String?, Future<void> Function([int? repomanRepoindex])?)> _autoFixMessageCallbacks(BuildContext context) => {
  [invalidIndexHeaderError]: (null, ([_]) async => await runGitOperation(LogType.DiscardGitIndex, (event) => event)),
  [invalidDataInIndexInvalidEntry]: (null, ([_]) async => await runGitOperation(LogType.DiscardGitIndex, (event) => event)),
  [invalidDataInIndexExtensionIsTruncated]: (null, ([_]) async => await runGitOperation(LogType.DiscardGitIndex, (event) => event)),
  [corruptedLooseFetchHead]: (null, ([_]) async => await runGitOperation(LogType.DiscardFetchHead, (event) => event)),
  [corruptedLooseObjectError]: (null, ([_]) async => await runGitOperation(LogType.PruneCorruptedObjects, (event) => event)),
  [failedToReadIndexError]: (null, ([_]) async => await runGitOperation(LogType.RecreateGitIndex, (event) => event)),
  [theIndexIsLockedError]: (null, ([_]) async => await runGitOperation(LogType.DiscardGitIndex, (event) => event)),
  [androidInvalidCharacterInFilenamePrefix, androidInvalidCharacterInFilenameSuffix]: (
    context.t.androidLimitedFilepathCharacters,
    ([int? repomanRepoindex]) async {
      launchUrl(Uri.parse(androidLimitedFilepathCharactersLink));
    },
  ),
  [emptyNameOrEmail]: (context.t.emptyNameOrEmail, null),
  [failedToResolveAddress]: (context.t.failedToResolveAddressMessage, null),
  [errorReadingZlibStream]: (
    context.t.errorReadingZlibStream,
    ([int? repomanRepoindex]) async {
      launchUrl(Uri.parse(release1708Link));
    },
  ),
};

late final GlobalKey errorSheetKey = GlobalKey();

Future<void> showErrorSheet(BuildContext context, String error, FutureOr<void> Function()? callback) => showUiSheet<void>(
  context,
  builder: (_) => ErrorSheet(key: errorSheetKey, error: error, callback: callback),
);

class ErrorSheet extends StatefulWidget {
  const ErrorSheet({super.key, required this.error, required this.callback});

  final String error;
  final FutureOr<void> Function()? callback;

  @override
  State<ErrorSheet> createState() => _ErrorSheetState();
}

class _ErrorSheetState extends State<ErrorSheet> {
  bool _autoFixing = false;
  bool _reporting = false;
  bool _detailsExpanded = false;
  bool _copied = false;
  String? _versionLabel;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    _loadVersionLabel();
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

  Future<void> _runAutoFix(Future<void> Function([int? repomanRepoindex])? autoFix) async {
    if (_autoFixing) return;
    setState(() => _autoFixing = true);
    await (autoFix ?? () async {})();
    if (!mounted) return;
    setState(() => _autoFixing = false);
    _close();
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

  Widget _actionCard(BuildContext context, Future<void> Function([int? repomanRepoindex]) autoFix) => _card(
    context,
    label: context.t.errorSuggestedFix,
    labelColour: context.colours.primaryPositive,
    borderColour: context.colours.primaryPositive.withAlpha(90),
    child: _actionButton(
      context,
      context.t.attemptAutoFix,
      icon: FontAwesomeIcons.hammer,
      loading: _autoFixing,
      background: context.colours.primaryPositive,
      foreground: context.colours.primaryDark,
      onPressed: _autoFixing ? null : () => _runAutoFix(autoFix),
    ),
  );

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

  Widget _footer(BuildContext context) {
    final action = widget.callback == null
        ? _actionButton(
            context,
            context.t.ok,
            background: context.colours.primaryPositive,
            foreground: context.colours.primaryDark,
            onPressed: _close,
          )
        : _actionButton(
            context,
            context.t.reportABug,
            icon: FontAwesomeIcons.bug,
            loading: _reporting,
            background: context.colours.tertiaryDark,
            foreground: context.colours.tertiaryNegative,
            onPressed: _reporting ? null : _report,
          );
    return Row(
      children: [
        uiSheetActionButton(context, context.t.dismiss, onPressed: _close),
        Spacer(),
        SizedBox(width: spaceXS),
        action,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final autoFixMessageCallbackMap = _autoFixMessageCallbacks(context);
    final autoFixKey = autoFixMessageCallbackMap.keys.firstWhereOrNull((textArray) => textArray.every((text) => widget.error.contains(text)));
    final autoFixMessage = autoFixMessageCallbackMap[autoFixKey]?.$1;
    final autoFix = autoFixMessageCallbackMap[autoFixKey]?.$2;

    return UiSheetFrame(
      title: widget.callback == null ? context.t.cloneFailed : context.t.errorOccurredTitle,
      titleLeading: Container(
        width: spaceLG + spaceXS,
        height: spaceLG + spaceXS,
        decoration: BoxDecoration(color: context.colours.tertiaryNegative.withAlpha(40), shape: BoxShape.circle),
        child: Center(
          child: FaIcon(FontAwesomeIcons.triangleExclamation, size: textLG, color: context.colours.tertiaryNegative),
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
          if (autoFixMessage != null) ...[
            _card(
              context,
              label: context.t.errorWhatHappened,
              child: Text(
                autoFixMessage,
                style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.w500, height: 1.35),
              ),
            ),
            SizedBox(height: spaceSM),
          ],
          if (autoFix != null) ...[_actionCard(context, autoFix), SizedBox(height: spaceSM)],
          _technicalDetails(context),
        ],
      ),
      footer: _footer(context),
    );
  }
}
