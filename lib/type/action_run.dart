enum ActionRunStatus { success, failure, pending, cancelled, skipped, inProgress }

class ActionRun {
  final int id;
  final String name;
  final int number;
  final ActionRunStatus status;
  final String event;
  final int? prNumber;
  final String authorUsername;
  final DateTime createdAt;
  final Duration? duration;
  final String? branch;
  final String? headSha;
  final String? workflowPath;
  final String? url;

  const ActionRun({
    this.id = 0,
    required this.name,
    required this.number,
    required this.status,
    required this.event,
    this.prNumber,
    required this.authorUsername,
    required this.createdAt,
    this.duration,
    this.branch,
    this.headSha,
    this.workflowPath,
    this.url,
  });
}

class ActionJobStep {
  final String name;
  final String status;
  final String? conclusion;
  final int number;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const ActionJobStep({
    required this.name,
    required this.status,
    this.conclusion,
    this.number = 0,
    this.startedAt,
    this.completedAt,
  });
}

class ActionJob {
  final int id;
  final String name;
  final String status;
  final String? conclusion;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final List<ActionJobStep> steps;

  const ActionJob({
    required this.id,
    required this.name,
    required this.status,
    this.conclusion,
    this.startedAt,
    this.completedAt,
    this.steps = const [],
  });
}

class ActionRunDetail {
  final ActionRun run;
  final List<ActionJob> jobs;

  const ActionRunDetail({required this.run, required this.jobs});
}
