import '../../domain/entities/dashboard_summary.dart';

class AcademicStatusModel {
  const AcademicStatusModel({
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

  factory AcademicStatusModel.fromJson(Map<String, dynamic> json) {
    final provenance =
        json['dataProvenance'] as Map<String, dynamic>? ?? const {};
    final faculties =
        provenance['faculties'] as Map<String, dynamic>? ?? const {};
    final courses = provenance['courses'] as Map<String, dynamic>? ?? const {};
    final offerings =
        provenance['offerings'] as Map<String, dynamic>? ?? const {};
    final enrollments =
        provenance['enrollments'] as Map<String, dynamic>? ?? const {};
    final audits = json['recentAudits'] as List<dynamic>? ?? const [];

    return AcademicStatusModel(
      status: (json['status'] as String? ?? 'OPERATIONAL').trim(),
      officialFaculties: (faculties['official'] as num?)?.toInt() ?? 0,
      provisionalFaculties: (faculties['provisional'] as num?)?.toInt() ?? 0,
      officialCourses: (courses['official'] as num?)?.toInt() ?? 0,
      provisionalCourses: (courses['provisional'] as num?)?.toInt() ?? 0,
      officialOfferings: (offerings['official'] as num?)?.toInt() ?? 0,
      provisionalOfferings: (offerings['provisional'] as num?)?.toInt() ?? 0,
      officialEnrollments: (enrollments['official'] as num?)?.toInt() ?? 0,
      recentAuditsCount: audits.length,
    );
  }

  final String status;
  final int officialFaculties;
  final int provisionalFaculties;
  final int officialCourses;
  final int provisionalCourses;
  final int officialOfferings;
  final int provisionalOfferings;
  final int officialEnrollments;
  final int recentAuditsCount;

  AcademicStatusSummary toEntity() => AcademicStatusSummary(
        status: status,
        officialFaculties: officialFaculties,
        provisionalFaculties: provisionalFaculties,
        officialCourses: officialCourses,
        provisionalCourses: provisionalCourses,
        officialOfferings: officialOfferings,
        provisionalOfferings: provisionalOfferings,
        officialEnrollments: officialEnrollments,
        recentAuditsCount: recentAuditsCount,
      );
}
