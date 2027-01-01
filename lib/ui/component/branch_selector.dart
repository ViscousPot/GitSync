import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:GitSync/global.dart';
import '../../../constant/dimens.dart';
import '../../../constant/strings.dart';
import '../dialog/branches_sheet.dart';
import '../dialog/confirm_branch_checkout.dart' as ConfirmBranchCheckoutDialog;

class BranchSelector extends StatefulWidget {
  const BranchSelector({
    super.key,
    required this.branchName,
    required this.branchNames,
    required this.hasConflicts,
    required this.onCheckoutBranch,
    required this.onRenameBranch,
    required this.onDeleteBranch,
    this.onCreateBranch,
    this.dropdownDecoration,
    this.showLabel = true,
  });

  final String? branchName;
  final Map<String, String> branchNames;
  final bool hasConflicts;
  final Future<void> Function(String branchName) onCheckoutBranch;
  final Future<void> Function(String oldName, String newName) onRenameBranch;
  final Future<void> Function(String branchName) onDeleteBranch;
  final Future<void> Function(String branchName, String basedOn)? onCreateBranch;
  final BoxDecoration? dropdownDecoration;
  final bool showLabel;

  @override
  State<BranchSelector> createState() => _BranchSelectorState();
}

class _BranchSelectorState extends State<BranchSelector> {
  final GlobalKey _branchSelectorKey = GlobalKey();

  Future<void> _showBranchDropdown(BuildContext context) async {
    final otherBranches = widget.branchNames.entries
        .where((entry) => entry.key != widget.branchName && entry.value != 'remote')
        .map((entry) => entry.key)
        .toList();
    if (otherBranches.isEmpty) return;
    final renderBox = _branchSelectorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        renderBox.localToGlobal(Offset(0, size.height), ancestor: overlay),
        renderBox.localToGlobal(size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );
    final item = await showMenu<String>(
      context: context,
      position: position,
      color: context.colours.secondaryDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM)),
      constraints: BoxConstraints(maxHeight: 250, minWidth: size.width, maxWidth: size.width),
      items: [
        for (final branch in otherBranches)
          PopupMenuItem<String>(
            value: branch,
            height: 40,
            child: Row(
              children: [
                SizedBox(
                  width: textMD,
                  child: FaIcon(FontAwesomeIcons.codeBranch, size: textSM, color: context.colours.primaryLight),
                ),
                SizedBox(width: spaceSM),
                Expanded(
                  child: Text(
                    branch.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    if (item == null || !context.mounted) return;
    await ConfirmBranchCheckoutDialog.showDialog(context, item, () async {
      await widget.onCheckoutBranch(item);
    });
  }

  Future<void> _openBranchesSheet(BuildContext context, bool hasBranch) => showBranchesSheet(
    context,
    currentBranch: hasBranch ? widget.branchName : null,
    branchNames: widget.branchNames,
    canSwitch: !widget.hasConflicts,
    onCheckoutBranch: widget.onCheckoutBranch,
    onRenameBranch: widget.onRenameBranch,
    onDeleteBranch: widget.onDeleteBranch,
    onCreateBranch: widget.onCreateBranch,
  );

  @override
  Widget build(BuildContext context) {
    final hasBranch = widget.branchNames.containsKey(widget.branchName);
    final showActions = widget.branchNames.length > 1;
    final canManage = hasBranch || widget.onCreateBranch != null || widget.branchNames.isNotEmpty;

    return Hero(
      tag: hero_branch_row,
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: widget.dropdownDecoration,
                child: InkWell(
                  key: _branchSelectorKey,
                  borderRadius: BorderRadius.all(cornerRadiusMD),
                  onTap: widget.hasConflicts || !showActions ? null : () => _showBranchDropdown(context),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: spaceXXXS, vertical: spaceXXXS),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.showLabel)
                                Text(
                                  context.t.currentBranch.toUpperCase(),
                                  style: TextStyle(color: context.colours.tertiaryLight, fontSize: textXXS, fontWeight: FontWeight.w900),
                                ),
                              Text(
                                hasBranch
                                    ? (widget.branchName ?? '').toUpperCase()
                                    : widget.branchNames.isEmpty
                                    ? context.t.unbornBranch.toUpperCase()
                                    : context.t.detachedHead.toUpperCase(),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: textMD,
                                  fontWeight: FontWeight.bold,
                                  color: hasBranch
                                      ? (widget.hasConflicts
                                            ? context.colours.tertiaryLight
                                            : (widget.branchNames[widget.branchName] == 'local'
                                                  ? context.colours.tertiaryInfo
                                                  : widget.branchNames[widget.branchName] == 'remote'
                                                  ? context.colours.tertiaryWarning
                                                  : context.colours.primaryLight))
                                      : context.colours.secondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: spaceXS),
                        FaIcon(
                          FontAwesomeIcons.caretDown,
                          size: textMD,
                          color: !showActions
                              ? Colors.transparent
                              : widget.hasConflicts
                              ? context.colours.tertiaryLight
                              : context.colours.secondaryLight,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Tooltip(
              message: context.t.branchManagement,
              child: IconButton(
                onPressed: canManage ? () => _openBranchesSheet(context, hasBranch) : null,
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                ),
                icon: FaIcon(FontAwesomeIcons.codeBranch, size: textSM, color: context.colours.primaryLight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
