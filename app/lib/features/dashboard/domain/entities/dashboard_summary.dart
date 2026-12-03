class AcademicStatusSummary {
  const AcademicStatusSummary({
    required this.status,
    required this.officialFaculties,
    required this.provisionalFaculties,
    required this.officialCourses,
    required this.provisionalCourses,
    required this.officialOfferings,
    required this.provisionalOfferings,
    required this.officialEnrollments,
    required this.recentAuditsCount,
  });

  final String status;
  final int officialFaculties;
  final int provisionalFaculties;
  final int officialCourses;
  final int provisionalCourses;
  final int officialOfferings;
  final int provisionalOfferings;
  final int officialEnrollments;
  final int recentAuditsCount;
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalStudents,
    required this.studentsInDevelopment,
    required this.totalSubmissions,
    required this.pendingSubmissions,
    this.academicStatus,
  });

  final int? totalStudents;
  final bool studentsInDevelopment;
  final int totalSubmissions;
  final int pendingSubmissions;
  final AcademicStatusSummary? academicStatus;
}
