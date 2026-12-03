class SubmissionItem {
  const SubmissionItem({
    required this.id,
    required this.type,
    required this.projectTitle,
    required this.projectDomain,
    required this.submitterName,
    required this.submitterEmail,
    required this.status,
    required this.createdAt,
    this.studentId,
    this.teamName,
    this.teamMembers = const [],
    this.url,
    this.notes,
    this.grade,
    this.feedback,
    this.reviewedBy,
    this.reviewedAt,
  });

  final String id;
  /// 'solo' or 'team'
  final String type;
  final String projectTitle;
  final String projectDomain;
  final String submitterName;
  final String submitterEmail;
  final String? studentId;
  final String? teamName;
  final List<String> teamMembers;
  final String status;
  final DateTime? createdAt;
  final String? url;
  final String? notes;
  final int? grade;
  final String? feedback;
  final String? reviewedBy;
  final DateTime? reviewedAt;

  bool get isPending => status.toUpperCase() == 'PENDING';
}
