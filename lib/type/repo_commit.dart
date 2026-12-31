class RepoCommit {
  const RepoCommit({required this.sha, required this.message, required this.authorUsername, this.authoredAt});

  final String sha;
  final String message;
  final String authorUsername;
  final DateTime? authoredAt;

  String get shortSha => sha.length >= 7 ? sha.substring(0, 7) : sha;
}
