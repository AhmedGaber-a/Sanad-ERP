class StudentSummary {
  const StudentSummary({
    required this.id,
    required this.fullName,
    required this.email,
    required this.college,
    this.academicYear,
  });

  final String id;
  final String fullName;
  final String email;
  final String college;
  final int? academicYear;
}

class PaginatedStudents {
  const PaginatedStudents({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });

  final List<StudentSummary> items;
  final int total;
  final int page;
  final int limit;
}

class StudentProjectRecord {
  const StudentProjectRecord({
    required this.id,
    required this.title,
    required this.domain,
    required this.status,
    this.completedDate,
  });

  final String id;
  final String title;
  final String domain;
  final String status;
  final String? completedDate;
}

class StudentSubmissionRecord {
  const StudentSubmissionRecord({
    required this.id,
    required this.name,
    required this.projectTitle,
    required this.status,
    this.grade,
    this.createdAt,
  });

  final String id;
  final String name;
  final String projectTitle;
  final String status;
  final int? grade;
  final DateTime? createdAt;
}

class StudentEndorsementRecord {
  const StudentEndorsementRecord({
    required this.id,
    required this.skill,
    required this.status,
    required this.partnerName,
    this.score,
  });

  final String id;
  final String skill;
  final String status;
  final String partnerName;
  final int? score;
}

class StudentDetail {
  const StudentDetail({
    required this.id,
    required this.name,
    required this.fullName,
    required this.email,
    required this.college,
    required this.specialty,
    required this.points,
    required this.skills,
    required this.extraSkills,
    required this.isVerified,
    required this.createdAt,
    required this.platformProjects,
    required this.soloSubmissions,
    required this.endorsementsGiven,
    required this.endorsementsReceived,
  });

  final String id;
  final String name;
  final String fullName;
  final String email;
  final String college;
  final String specialty;
  final int points;
  final List<String> skills;
  final List<String> extraSkills;
  final bool isVerified;
  final DateTime? createdAt;
  final List<StudentProjectRecord> platformProjects;
  final List<StudentSubmissionRecord> soloSubmissions;
  final List<StudentEndorsementRecord> endorsementsGiven;
  final List<StudentEndorsementRecord> endorsementsReceived;
}
