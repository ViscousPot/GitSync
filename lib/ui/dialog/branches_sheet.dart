import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:GitSync/ui/dialog/confirm_branch_checkout.dart' as ConfirmBranchCheckoutDialog;
import 'package:GitSync/ui/dialog/confirm_delete_branch.dart' as ConfirmDeleteBranchDialog;
import 'package:GitSync/ui/dialog/create_branch.dart' as CreateBranchDialog;
import 'package:GitSync/ui/dialog/rename_branch.dart' as RenameBranchDialog;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

Future<void> showBranchesSheet(
  BuildContext context, {
  required String? currentBranch,
  required Map<String, String> branchNames,
  required bool canSwitch,
  required Future<void> Function(String branchName) onCheckoutBranch,
  required Future<void> Function(String oldName, String newName) onRenameBranch,
  required Future<void> Function(String branchName) onDeleteBranch,
  required Future<void> Function(String branchName, String basedOn)? onCreateBranch,
}) => showUiSheet<void>(
  context,
  builder: (_) => BranchesSheet(
    currentBranch: currentBranch,
    branchNames: branchNames,
    canSwitch: canSwitch,
    onCheckoutBranch: onCheckoutBranch,
    onRenameBranch: onRenameBranch,
    onDeleteBranch: onDeleteBranch,
    onCreateBranch: onCreateBranch,
  ),
);

class BranchesSheet extends StatefulWidget {
  const BranchesSheet({
    super.key,
    required this.currentBranch,
    required this.branchNames,
    required this.canSwitch,
    required this.onCheckoutBranch,
    required this.onRenameBranch,
    required this.onDeleteBranch,
    required this.onCreateBranch,
  });

  final String? currentBranch;
  final Map<String, String> branchNames;
  final bool canSwitch;
  final Future<void> Function(String branchName) onCheckoutBranch;
  final Future<void> Function(String oldName, String newName) onRenameBranch;
  final Future<void> Function(String branchName) onDeleteBranch;
  final Future<void> Function(String branchName, String basedOn)? onCreateBranch;

  @override
  State<BranchesSheet> createState() => _BranchesSheetState();
}

class _BranchesSheetState extends State<BranchesSheet> {
  late final List<String> _branches = widget.branchNames.keys.toList();
  late String _current = widget.currentBranch ?? '';

  List<String> get _orderedBranches => [
    if (_current.isNotEmpty && _branches.contains(_current)) _current,
    ..._branches.where((branch) => branch != _current),
  ];

  void _toast(String message) => Fluttertoast.showToast(msg: message, toastLength: Toast.LENGTH_SHORT, gravity: null);

  Future<void> _copy(String branch) async {
    await Clipboard.setData(ClipboardData(text: branch));
    _toast(sprintf(context.t.branchCopied, [branch]));
  }

  Future<void> _switchBranch(BuildContext context, String branch) async {
    if (!widget.canSwitch) return;
    var confirmed = false;
    await ConfirmBranchCheckoutDialog.showDialog(context, branch, () async {
      confirmed = true;
    });
    if (!confirmed) return;
    if (mounted) Navigator.of(context).pop();
    await widget.onCheckoutBranch(branch);
  }

  Future<void> _rename(BuildContext context, String branch) async {
    await RenameBranchDialog.showDialog(context, branch, (newName) async {
      await widget.onRenameBranch(branch, newName);
      if (!mounted) return;
      setState(() {
        final index = _branches.indexOf(branch);
        if (index >= 0) _branches[index] = newName;
        if (_current == branch) _current = newName;
      });
      _toast(sprintf(context.t.renamedTo, [newName]));
    }, existingNames: _branches);
  }

  Future<void> _delete(BuildContext context, String branch) async {
    await ConfirmDeleteBranchDialog.showDialog(context, branch, () async {
      await widget.onDeleteBranch(branch);
      if (!mounted) return;
      setState(() => _branches.remove(branch));
      _toast(sprintf(context.t.branchDeleted, [branch]));
    });
  }

  Future<void> _create(BuildContext context) async {
    final onCreate = widget.onCreateBranch;
    if (onCreate == null) return;
    await CreateBranchDialog.showDialog(context, _current.isEmpty ? null : _current, _orderedBranches, (branchName, basedOn) async {
      await onCreate(branchName, basedOn);
      if (!mounted) return;
      setState(() => _branches.add(branchName));
      _toast(sprintf(context.t.branchCreated, [branchName]));
    });
  }

  Widget _actionButton(BuildContext context, FaIconData icon, Color colour, String tooltip, VoidCallback onPressed, {bool enabled = true}) => Tooltip(
    message: tooltip,
    child: SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        onPressed: enabled ? onPressed : null,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(enabled ? context.colours.tertiaryDark : context.colours.tertiaryDark.withAlpha(90)),
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
        ),
        constraints: BoxConstraints(),
        icon: FaIcon(icon, size: textMD, color: enabled ? colour : context.colours.tertiaryLight),
      ),
    ),
  );

  Widget _branchRow(BuildContext context, String branch) {
    final selected = branch == _current;
    final location = widget.branchNames[branch];
    final branchColor = location == 'local'
        ? context.colours.tertiaryInfo
        : location == 'remote'
        ? context.colours.tertiaryWarning
        : context.colours.primaryLight;
    return Container(
      height: 44,
      margin: EdgeInsets.only(bottom: spaceXS),
      padding: EdgeInsets.only(left: spaceSM),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: context.colours.secondaryDark, borderRadius: BorderRadius.all(cornerRadiusMD)),
      child: Row(
        children: [
          FaIcon(
            selected ? FontAwesomeIcons.check : FontAwesomeIcons.codeBranch,
            size: textSM,
            color: selected ? context.colours.tertiaryPositive : context.colours.secondaryLight,
          ),
          SizedBox(width: spaceSM),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: selected || !widget.canSwitch ? null : () => _switchBranch(context, branch),
              child: Text(
                branch,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: branchColor, fontSize: textSM, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (selected) ...[
            UiPill(context.t.current, color: context.colours.secondaryInfo.withAlpha(60), textColor: context.colours.tertiaryInfo),
            SizedBox(width: spaceXXS),
          ],
          _actionButton(context, FontAwesomeIcons.copy, context.colours.secondaryLight, context.t.copyBranchName, () => _copy(branch)),
          _actionButton(context, FontAwesomeIcons.pen, context.colours.primaryLight, context.t.renameBranchAction, () => _rename(context, branch)),
          _actionButton(
            context,
            FontAwesomeIcons.solidTrashCan,
            context.colours.tertiaryNegative,
            context.t.deleteBranchAction,
            () => _delete(context, branch),
            enabled: !selected,
          ),
        ],
      ),
    );
  }

  Widget _newBranchButton(BuildContext context) {
    final enabled = widget.onCreateBranch != null;
    final fg = enabled ? context.colours.primaryDark : context.colours.tertiaryLight;
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: enabled ? () => _create(context) : null,
        style: ButtonStyle(
          alignment: Alignment.center,
          backgroundColor: WidgetStatePropertyAll(enabled ? context.colours.primaryPositive : context.colours.tertiaryDark),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        icon: FaIcon(FontAwesomeIcons.plus, size: textMD, color: fg),
        label: Text(
          context.t.newBranch.toUpperCase(),
          style: TextStyle(color: fg, fontSize: textSM, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => UiSheetFrame(
    title: context.t.branchesSheetTitle,
    subtitle: context.t.branchesSheetSubtitle,
    footer: _newBranchButton(context),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final branch in _orderedBranches) _branchRow(context, branch)]),
  );
}
