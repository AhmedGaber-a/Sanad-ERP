class SecurityReview {
  const SecurityReview({
    required this.id,
    required this.submissionId,
    required this.result,
    this.notes,
    this.reviewedBy,
    this.createdAt,
  });

  final String id;
  final String submissionId;
  /// 'PASSED' or 'ISSUE'
  final String result;
  final String? notes;
  final String? reviewedBy;
  final DateTime? createdAt;
}
