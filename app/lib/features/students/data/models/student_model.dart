import '../../domain/entities/student.dart';

class StudentSummaryModel {
  const StudentSummaryModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.college,
    this.academicYear,
  });

  factory StudentSummaryModel.fromJson(Map<String, dynamic> json) {
    return StudentSummaryModel(
      id: (json['id'] as String? ?? '').trim(),
      fullName: (json['fullName'] as String? ?? json['name'] as String? ?? '')
          .trim(),
      email: (json['email'] as String? ?? '').trim(),
      college: (json['college'] as String? ?? '').trim(),
      academicYear: (json['academicYear'] as num?)?.toInt(),
    );
  }

  final String id;
  final String fullName;
  final String email;
  final String college;
  final int? academicYear;

  StudentSummary toEntity() => StudentSummary(
        id: id,
        fullName: fullName,
        email: email,
        college: college,
        academicYear: academicYear,
      );
}

class StudentDetailModel {
  const StudentDetailModel(this.detail);

  factory StudentDetailModel.fromJson(Map<String, dynamic> json) {
    final s = json['student'] is Map<String, dynamic>
        ? json['student'] as Map<String, dynamic>
        : json;

    final rawProjects = s['platformProjects'] as List<dynamic>? ?? const [];
    final rawSubmissions = s['soloSubmissions'] as List<dynamic>? ?? const [];
    final rawGiven = s['endorsementsGiven'] as List<dynamic>? ?? const [];
    final rawReceived =
        s['endorsementsReceived'] as List<dynamic>? ?? const [];

    return StudentDetailModel(
      StudentDetail(
        id: (s['id'] as String? ?? '').trim(),
        name: (s['name'] as String? ?? '').trim(),
        fullName: (s['fullName'] as String? ?? '').trim(),
        email: (s['email'] as String? ?? '').trim(),
        college: (s['college'] as String? ?? '').trim(),
        specialty: (s['specialty'] as String? ?? '').trim(),
        points: (s['points'] as num?)?.toInt() ?? 0,
        skills: _stringList(s['skills']),
        extraSkills: _stringList(s['extraSkills']),
        isVerified: s['isVerified'] as bool? ?? false,
        createdAt: _parseDate(s['createdAt']),
        platformProjects: rawProjects
            .whereType<Map<String, dynamic>>()
            .map(
              (p) => StudentProjectRecord(
                id: (p['id'] as String? ?? '').trim(),
                title: (p['title'] as String? ?? '').trim(),
                domain: (p['domain'] as String? ?? '').trim(),
                status: (p['status'] as String? ?? '').trim(),
                completedDate: p['completedDate'] as String?,
              ),
            )
            .toList(),
        soloSubmissions: rawSubmissions
            .whereType<Map<String, dynamic>>()
            .map((sub) {
          final proj = sub['project'] as Map<String, dynamic>? ?? const {};
          return StudentSubmissionRecord(
            id: (sub['id'] as String? ?? '').trim(),
            name: (sub['name'] as String? ?? '').trim(),
            projectTitle: (proj['title'] as String? ?? '').trim(),
            status: (sub['status'] as String? ?? '').trim(),
            grade: (sub['grade'] as num?)?.toInt(),
            createdAt: _parseDate(sub['createdAt']),
          );
        }).toList(),
        endorsementsGiven: rawGiven
            .whereType<Map<String, dynamic>>()
            .map((e) {
          final learner = e['learner'] as Map<String, dynamic>? ?? const {};
          return StudentEndorsementRecord(
            id: (e['id'] as String? ?? '').trim(),
            skill: (e['skill'] as String? ?? '').trim(),
            status: (e['status'] as String? ?? '').trim(),
            partnerName: (learner['name'] as String? ?? '').trim(),
            score: (e['score'] as num?)?.toInt(),
          );
        }).toList(),
        endorsementsReceived: rawReceived
            .whereType<Map<String, dynamic>>()
            .map((e) {
          final teacher = e['teacher'] as Map<String, dynamic>? ?? const {};
          return StudentEndorsementRecord(
            id: (e['id'] as String? ?? '').trim(),
            skill: (e['skill'] as String? ?? '').trim(),
            status: (e['status'] as String? ?? '').trim(),
            partnerName: (teacher['name'] as String? ?? '').trim(),
            score: (e['score'] as num?)?.toInt(),
          );
        }).toList(),
      ),
    );
  }

  final StudentDetail detail;

  static List<String> _stringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw.trim());
    }
    return null;
  }
}
