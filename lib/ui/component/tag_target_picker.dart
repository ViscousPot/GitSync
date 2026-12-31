import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/git_provider_manager.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/type/repo_commit.dart';
import 'package:GitSync/type/tag_target.dart';
import 'package:GitSync/ui/component/branch_picker.dart';
import 'package:GitSync/ui/component/oauth_search_bar.dart';
import 'package:GitSync/ui/component/pull_request_ui.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';

Future<TagTarget?> showTagTargetSheet(
  BuildContext context, {
  required List<String> branches,
  required String? defaultBranch,
  required TagTarget? selected,
  required Future<List<RepoCommit>> Function() loadCommits,
}) {
  return showUiSheet<TagTarget>(
    context,
    builder: (sheetContext) => _TagTargetSheet(branches: branches, defaultBranch: defaultBranch, selected: selected, loadCommits: loadCommits),
  );
}

Future<List<RepoCommit>> loadTagTargetCommits({
  required GitProviderManager? manager,
  required String accessToken,
  required String remoteWebUrl,
  required TagTarget? target,
  required String? defaultBranch,
}) async {
  if (manager == null) return [];
  final (owner, repo) = parseOwnerRepo(remoteWebUrl);
  return manager.getRepoCommits(
    accessToken,
    owner,
    repo,
    branch: target != null && target.isBranch ? target.branch : defaultBranch,
  );
}

Future<TagTarget?> pickTagTarget(
  BuildContext context, {
  required GitProviderManager? manager,
  required String accessToken,
  required String remoteWebUrl,
  required List<String> branches,
  required String? defaultBranch,
  required TagTarget? selected,
}) => showTagTargetSheet(
  context,
  branches: branches,
  defaultBranch: defaultBranch,
  selected: selected,
  loadCommits: () => loadTagTargetCommits(
    manager: manager,
    accessToken: accessToken,
    remoteWebUrl: remoteWebUrl,
    target: selected,
    defaultBranch: defaultBranch,
  ),
);

class TagTargetField extends StatelessWidget {
  const TagTargetField({super.key, required this.target, required this.defaultBranch, required this.onTap});

  final TagTarget? target;
  final String? defaultBranch;
  final VoidCallback onTap;

  String get _label {
    final current = target;
    if (current == null) return '';
    if (current.isBranch) return current.branch!;
    final commit = current.commit!;
    return '${commit.shortSha}${commit.message.isEmpty ? '' : ' ${commit.message}'}';
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceSM)),
      minimumSize: WidgetStatePropertyAll(Size.fromHeight(44)),
      alignment: Alignment.centerLeft,
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
    ),
    child: Row(
      children: [
        FaIcon(
          target?.kind == TagTargetKind.commit ? FontAwesomeIcons.codeCommit : FontAwesomeIcons.codeBranch,
          size: textSM,
          color: context.colours.secondaryLight,
        ),
        SizedBox(width: spaceXS),
        Expanded(
          child: Text(
            target == null ? context.t.createPrSelectBranch : _label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
          ),
        ),
        if (target?.isBranch == true && target?.branch == defaultBranch) ...[UiPill(context.t.defaultBranch), SizedBox(width: spaceXS)],
        FaIcon(FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.tertiaryLight),
      ],
    ),
  );
}

class _TagTargetSheet extends StatefulWidget {
  const _TagTargetSheet({required this.branches, required this.defaultBranch, required this.selected, required this.loadCommits});

  final List<String> branches;
  final String? defaultBranch;
  final TagTarget? selected;
  final Future<List<RepoCommit>> Function() loadCommits;

  @override
  State<_TagTargetSheet> createState() => _TagTargetSheetState();
}

class _TagTargetSheetState extends State<_TagTargetSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<RepoCommit>? _commits;
  bool _loadingCommits = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadCommits();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCommits() async {
    final commits = await widget.loadCommits();
    if (!mounted) return;
    setState(() {
      _commits = commits;
      _loadingCommits = false;
    });
  }

  Widget _commitRow(BuildContext context, RepoCommit commit) {
    final selected = widget.selected?.commit?.sha == commit.sha;
    final meta = [
      if (commit.authorUsername.isNotEmpty) commit.authorUsername,
      if (commit.authoredAt != null) prRelativeTime(commit.authoredAt!),
    ].join(', ');
    return Padding(
      padding: EdgeInsets.only(bottom: spaceXXXS),
      child: TextButton(
        onPressed: () => Navigator.of(context).pop(TagTarget.commit(commit)),
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(selected ? context.colours.tertiaryDark : context.colours.secondaryDark),
          alignment: Alignment.centerLeft,
          padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: spaceXXXXS),
              child: FaIcon(
                FontAwesomeIcons.codeCommit,
                size: textMD,
                color: selected ? context.colours.primaryLight : context.colours.secondaryLight,
              ),
            ),
            SizedBox(width: spaceSM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    commit.message.isEmpty ? commit.shortSha : commit.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                  ),
                  if (meta.isNotEmpty) ...[
                    SizedBox(height: spaceXXXXS),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: spaceXS),
            UiPill(commit.shortSha, icon: FontAwesomeIcons.codeCommit),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _query;
    final branches = widget.branches.where((branch) => query.isEmpty || branch.toLowerCase().contains(query)).toList();
    final commits = _commits ?? const <RepoCommit>[];
    final filteredCommits = commits
        .where(
          (commit) =>
              query.isEmpty ||
              commit.sha.toLowerCase().contains(query) ||
              commit.message.toLowerCase().contains(query) ||
              commit.authorUsername.toLowerCase().contains(query),
        )
        .toList();
    final shaCandidate = RegExp(r'^[0-9a-fA-F]{7,40}$').hasMatch(query) ? query : null;
    final exactCommit = shaCandidate != null && commits.any((commit) => commit.sha.toLowerCase().startsWith(shaCandidate));
    return UiSheetFrame(
      title: context.t.tagTarget,
      titleLeading: FaIcon(FontAwesomeIcons.codeBranch, size: textLG, color: context.colours.secondaryLight),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OAuthSearchBar(
            controller: _searchController,
            hintText: context.t.searchTagTarget,
            onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
          ),
          SizedBox(height: spaceSM),
          if (branches.isNotEmpty) ...[
            Text(
              context.t.branchesSheetTitle.toUpperCase(),
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: spaceXS),
            for (final branch in branches)
              OAuthBranchRow(
                branch: branch,
                selected: widget.selected?.isBranch == true && widget.selected?.branch == branch,
                isDefault: branch == widget.defaultBranch,
                onTap: () => Navigator.of(context).pop(TagTarget.branch(branch)),
              ),
          ],
          if (_loadingCommits)
            Padding(
              padding: EdgeInsets.all(spaceMD),
              child: Center(
                child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
              ),
            )
          else if (filteredCommits.isNotEmpty) ...[
            SizedBox(height: spaceXS),
            Text(
              context.t.commitsTitle.toUpperCase(),
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: spaceXS),
            for (final commit in filteredCommits) _commitRow(context, commit),
          ],
          if (shaCandidate != null && !exactCommit) ...[
            SizedBox(height: spaceXS),
            Text(
              context.t.commitsTitle.toUpperCase(),
              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: spaceXS),
            Padding(
              padding: EdgeInsets.only(bottom: spaceXXXS),
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(TagTarget.commit(RepoCommit(sha: shaCandidate, message: '', authorUsername: ''))),
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                  alignment: Alignment.centerLeft,
                  padding: WidgetStatePropertyAll(EdgeInsets.all(spaceMD)),
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD))),
                ),
                child: Row(
                  children: [
                    FaIcon(FontAwesomeIcons.codeCommit, size: textMD, color: context.colours.secondaryLight),
                    SizedBox(width: spaceSM),
                    Expanded(
                      child: Text(
                        sprintf(context.t.useCommitSha, [shaCandidate]),
                        style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (!_loadingCommits && branches.isEmpty && filteredCommits.isEmpty && shaCandidate == null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: spaceLG),
              child: Center(
                child: Text(
                  context.t.commitsNotFound.toUpperCase(),
                  style: TextStyle(color: context.colours.secondaryLight, fontSize: textMD, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
