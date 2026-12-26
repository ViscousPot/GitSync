import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/providers/riverpod_providers.dart';
import 'package:GitSync/type/auth_profile.dart';
import 'package:GitSync/ui/component/auth_method_icon.dart';
import 'package:GitSync/ui/component/ui_dashed_border.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/auth_profile_dialogs.dart';
import 'package:GitSync/ui/dialog/auth_sheet.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<AuthProfile?> showAuthProfilePicker(BuildContext context, {String? selectedProfileId}) =>
    showUiSheet<AuthProfile>(context, builder: (_) => AuthProfilesSheet(selectedProfileId: selectedProfileId));

Future<void> showAuthProfilesManager(BuildContext context) =>
    showUiSheet<void>(context, builder: (_) => const AuthProfilesSheet(manage: true));

class AuthProfilesSheet extends ConsumerWidget {
  const AuthProfilesSheet({super.key, this.selectedProfileId, this.manage = false});

  final String? selectedProfileId;
  final bool manage;

  String _usageLabel(BuildContext context, AuthProfile profile, Map<String, List<String>> usage) {
    final used = usage[profile.id] ?? const <String>[];
    final usedLabel = used.isEmpty
        ? context.t.notUsed
        : used.length <= 2
        ? used.join(', ')
        : '${used.take(2).join(', ')} +${used.length - 2}';
    return '${authProfileDetail(context, profile)} · $usedLabel';
  }

  PopupMenuItem<String> _menuItem(BuildContext context, String value, FaIconData icon, String label, {Color? colour}) => PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        FaIcon(icon, size: textSM, color: colour ?? context.colours.primaryLight),
        SizedBox(width: spaceSM),
        Text(label, style: TextStyle(color: colour ?? context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final draft = await showAuthSheet(context);
    if (draft == null || !context.mounted) return;
    final profile = await ref.read(authProfilesProvider.notifier).addOrReuse(draft);
    if (!context.mounted) return;
    if (manage) {
      Fluttertoast.showToast(msg: sprintf(context.t.addedSignIn, [profile.label]), toastLength: Toast.LENGTH_SHORT, gravity: null);
      return;
    }
    Navigator.of(context).pop(profile);
  }

  Future<void> _signInAgain(BuildContext context, WidgetRef ref, AuthProfile profile) async {
    final draft = await showAuthSheet(
      context,
      initialProvider: profile.provider,
      initialScopedOauth: profile.scopedOauth,
      title: context.t.signInAgain,
      subtitle: profile.label,
    );
    if (draft == null || !context.mounted) return;
    final updated = profile.copyWith(
      provider: draft.provider,
      account: draft.account,
      username: draft.username,
      email: draft.email,
      token: draft.token,
      scopedOauth: draft.scopedOauth,
      sshPrivateKey: draft.sshPrivateKey,
      sshPassphrase: draft.sshPassphrase,
      host: draft.host,
    );
    await ref.read(authProfilesProvider.notifier).updateProfile(updated);
    if (!context.mounted) return;
    final count = (ref.read(authProfileUsageProvider).valueOrNull?[profile.id] ?? const <String>[]).length;
    Fluttertoast.showToast(
      msg: count == 0 ? context.t.signedInAgain : sprintf(context.t.signedInAgainUpdated, [count]),
      toastLength: Toast.LENGTH_SHORT,
      gravity: null,
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, AuthProfile profile) async {
    final result = await showAuthRenameDialog(context, profile);
    if (result == null || !context.mounted) return;
    final updated = profile.copyWith(name: result == profile.defaultName ? null : result);
    await ref.read(authProfilesProvider.notifier).updateProfile(updated);
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.renamedSignIn, [updated.label]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AuthProfile profile) async {
    final usedBy = ref.read(authProfileUsageProvider).valueOrNull?[profile.id] ?? const <String>[];
    final confirmed = await showAuthDeleteDialog(context, profile, usedBy);
    if (confirmed != true || !context.mounted) return;
    await ref.read(authProfilesProvider.notifier).deleteProfile(profile.id);
    if (!context.mounted) return;
    Fluttertoast.showToast(msg: sprintf(context.t.deletedSignIn, [profile.label]), toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  Widget _addSignInButton(BuildContext context, WidgetRef ref) => UiDashedBorder(
    color: context.colours.tertiaryLight.withValues(alpha: 0.6),
    radius: cornerRadiusMD.x,
    child: TextButton(
      onPressed: () => _add(context, ref),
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
              context.t.addSignIn.toUpperCase(),
              style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.w900),
            ),
          ),
          FaIcon(FontAwesomeIcons.chevronRight, size: textXS, color: context.colours.tertiaryLight),
        ],
      ),
    ),
  );

  Widget _profileRow(BuildContext context, WidgetRef ref, AuthProfile profile, Map<String, List<String>> usage) {
    final selected = !manage && profile.id == selectedProfileId;
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXS),
      child: Material(
        color: context.colours.secondaryDark,
        borderRadius: BorderRadius.all(cornerRadiusMD),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: manage ? null : () => Navigator.of(context).pop(profile),
          child: Padding(
            padding: EdgeInsets.only(left: spaceSM, top: spaceXS, bottom: spaceXS),
            child: Row(
              children: [
                SizedBox(
                  width: textLG * 1.5,
                  child: Center(
                    child: authMethodIcon(
                      context,
                      provider: profile.provider,
                      scopedOauth: profile.scopedOauth,
                      badgeColour: context.colours.secondaryDark,
                    ),
                  ),
                ),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: spaceXXXXS),
                      Text(
                        _usageLabel(context, profile, usage),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                if (selected) ...[SizedBox(width: spaceXS), FaIcon(FontAwesomeIcons.check, size: textMD, color: context.colours.tertiaryPositive)],
                PopupMenuButton<String>(
                  color: context.colours.secondaryDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
                  position: PopupMenuPosition.under,
                  icon: FaIcon(FontAwesomeIcons.ellipsisVertical, size: textMD, color: context.colours.secondaryLight),
                  onSelected: (value) {
                    if (value == 'reauth') _signInAgain(context, ref, profile);
                    if (value == 'rename') _rename(context, ref, profile);
                    if (value == 'delete') _delete(context, ref, profile);
                  },
                  itemBuilder: (context) => [
                    _menuItem(context, 'reauth', FontAwesomeIcons.arrowRotateRight, context.t.signInAgain),
                    _menuItem(context, 'rename', FontAwesomeIcons.penToSquare, context.t.rename),
                    _menuItem(context, 'delete', FontAwesomeIcons.trashCan, context.t.delete, colour: context.colours.tertiaryNegative),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilesAsync = ref.watch(authProfilesProvider);
    final profiles = profilesAsync.valueOrNull ?? const <AuthProfile>[];
    final usage = ref.watch(authProfileUsageProvider).valueOrNull ?? const <String, List<String>>{};
    final loading = profilesAsync.isLoading && !profilesAsync.hasValue;
    return SafeArea(
      top: false,
      bottom: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: Padding(
          padding: EdgeInsets.only(left: spaceMD, right: spaceMD, top: spaceSM, bottom: spaceMD),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: context.colours.tertiaryDark, borderRadius: BorderRadius.all(cornerRadiusMax)),
                ),
              ),
              SizedBox(height: spaceMD),
              Text(manage ? context.t.signIns : context.t.authScreenTitle, textAlign: TextAlign.center, style: uiDialogTitleStyle(context)),
              SizedBox(height: spaceXXS),
              Text(
                manage ? context.t.savedSignInsShared : context.t.chooseSignInForRepo,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colours.secondaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
              ),
              SizedBox(height: spaceMD),
              if (loading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: spaceXL),
                  child: Center(child: CircularProgressIndicator(color: context.colours.primaryLight)),
                )
              else if (profiles.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: spaceLG),
                  child: Text(
                    context.t.noSavedSignIns,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colours.tertiaryLight, fontWeight: FontWeight.bold, fontSize: textSM),
                  ),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [for (final profile in profiles) _profileRow(context, ref, profile, usage)],
                    ),
                  ),
                ),
              SizedBox(height: spaceSM),
              _addSignInButton(context, ref),
            ],
          ),
        ),
      ),
    );
  }
}
