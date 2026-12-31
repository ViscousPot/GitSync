import 'package:GitSync/type/repo_commit.dart';

enum TagTargetKind { branch, commit }

class TagTarget {
  const TagTarget.branch(String this.branch) : kind = TagTargetKind.branch, commit = null;

  const TagTarget.commit(RepoCommit this.commit) : kind = TagTargetKind.commit, branch = null;

  final TagTargetKind kind;
  final String? branch;
  final RepoCommit? commit;

  bool get isBranch => kind == TagTargetKind.branch;

  String get label => isBranch ? branch! : commit!.shortSha;

  String get fullValue => isBranch ? branch! : commit!.sha;
}

TagTarget? defaultTagTarget({required List<String> branches, String? defaultBranch}) {
  if (defaultBranch != null) return TagTarget.branch(defaultBranch);
  if (branches.isNotEmpty) return TagTarget.branch(branches.first);
  return null;
}
