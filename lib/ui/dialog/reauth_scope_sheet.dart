import 'package:GitSync/api/manager/auth/oauth_scope_exception.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/component/ui_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

Future<AuthProfile?> showReauthScopeSheet(
  BuildContext context, {
  required AuthProfile profile,
  List<String> requiredScopes = const [],
  String? description,
}) => showUiSheet<AuthProfile>(
  context,
  builder: (_) => ReauthScopeSheet(profile: profile, requiredScopes: requiredScopes, description: description),
);

class OAuthScopeCancelledException implements Exception {
  const OAuthScopeCancelledException();
}

Future<T> runWithOAuthScopes<T>(BuildContext context, {required AuthProfile profile, required Future<T> Function(String accessToken) action}) async {
  final token = (await uiSettingsManager.getGitHttpAuthCredentials()).$2;
  if (token.isEmpty) throw const OAuthScopeException();
  try {
    return await action(token);
  } on OAuthScopeException catch (e) {
    if (!context.mounted) rethrow;
    final updated = await showReauthScopeSheet(context, profile: profile, requiredScopes: e.requiredScopes ?? const []);
    if (updated == null) throw const OAuthScopeCancelledException();
    final refreshed = (await uiSettingsManager.getGitHttpAuthCredentials()).$2;
    if (refreshed.isEmpty) throw const OAuthScopeCancelledException();
    return await action(refreshed);
  }
}

class ReauthScopeSheet extends ConsumerStatefulWidget {
  const ReauthScopeSheet({super.key, required this.profile, this.requiredScopes = const [], this.description});

  final AuthProfile profile;
  final List<String> requiredScopes;
  final String? description;

  @override
  ConsumerState<ReauthScopeSheet> createState() => _ReauthScopeSheetState();
}

class _ReauthScopeSheetState extends ConsumerState<ReauthScopeSheet> {
  bool _busy = false;

  Future<void> _reauthorize() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final updated = await ref.read(authProfilesProvider.notifier).reauthorizeProfile(widget.profile, requiredScopes: widget.requiredScopes);
      if (updated == null) return;
      if (mounted) Navigator.of(context).pop(updated);
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(msg: e.toString(), toastLength: Toast.LENGTH_LONG, gravity: null);
        setState(() => _busy = false);
      }
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => UiSheetFrame(
    title: context.t.permissionsRequiredTitle,
    subtitle: widget.profile.label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.description ?? context.t.permissionsRequiredDescription,
          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
        ),
        if (widget.requiredScopes.isNotEmpty) ...[
          SizedBox(height: spaceMD),
          Text(context.t.requiredPermissionsLabel.toUpperCase(), style: uiTinyLabelStyle(context)),
          SizedBox(height: spaceXS),
          Container(
            padding: EdgeInsets.all(spaceSM),
            decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
            child: Text(
              widget.requiredScopes.join("\n"),
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontFamily: 'monospace', height: 1.4),
            ),
          ),
        ],
        SizedBox(height: spaceMD),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            uiSheetActionButton(context, context.t.cancel, onPressed: _busy ? null : () => Navigator.of(context).pop()),
            SizedBox(width: spaceXS),
            uiSheetActionButton(context, context.t.reauthorize, primary: true, enabled: !_busy, onPressed: _reauthorize),
          ],
        ),
        if (_busy) ...[SizedBox(height: spaceSM), Center(child: CircularProgressIndicator(color: context.colours.primaryLight))],
      ],
    ),
  );
}
