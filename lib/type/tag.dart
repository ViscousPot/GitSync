class Tag {
  final String name;
  final String sha;
  final DateTime createdAt;
  final String? message;
  final String authorUsername;

  const Tag({required this.name, required this.sha, required this.createdAt, this.message, this.authorUsername = ''});
}
