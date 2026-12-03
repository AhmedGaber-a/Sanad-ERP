class PracticalProject {
  const PracticalProject({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.domain,
    required this.isPublished,
    required this.visibility,
    this.academicOfferingId,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  /// 'SOLO' or 'TEAM'
  final String type;
  final String domain;
  final bool isPublished;
  /// 'COURSE_ENROLLED' or 'PUBLIC'
  final String visibility;
  final String? academicOfferingId;
  final DateTime? createdAt;
}
