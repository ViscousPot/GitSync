class RepoSummary {
  const RepoSummary({
    required this.name,
    required this.cloneUrl,
    this.owner = '',
    this.description,
    this.isPrivate = false,
    this.defaultBranch,
    this.sizeKb,
    this.updatedAt,
  });

  final String name;
  final String cloneUrl;
  final String owner;
  final String? description;
  final bool isPrivate;
  final String? defaultBranch;
  final int? sizeKb;
  final DateTime? updatedAt;
}
