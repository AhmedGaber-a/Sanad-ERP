import '../../domain/entities/submission.dart';

class SubmissionModel {
  const SubmissionModel(this.entity);

  factory SubmissionModel.fromJson(
    Map<String, dynamic> json, {
    required String type,
  }) {
    if (type == 'team') {
      final team = json['team'] as Map<String, dynamic>? ?? const {};
      final project = team['project'] as Map<String, dynamic>? ?? const {};
      final rawMembers = team['members'] as List<dynamic>? ?? const [];
      final members = <String>[];
      for (final item in rawMembers) {
        if (item is Map<String, dynamic>) {
          final user = item['user'] as Map<String, dynamic>? ?? const {};
          final name = (user['name'] as String? ?? '').trim();
          final role = (item['role'] as String? ?? '').trim();
          if (name.isNotEmpty) {
            members.add(role.isNotEmpty ? '$name ($role)' : name);
          }
        }
      }

      return SubmissionModel(
        SubmissionItem(
          id: (json['id'] as String? ?? '').trim(),
          type: 'team',
          projectTitle: (project['title'] as String? ?? '').trim(),
          projectDomain: (project['domain'] as String? ?? '').trim(),
          submitterName: (team['name'] as String? ?? 'فريق').trim(),
          submitterEmail: '',
          teamName: (team['name'] as String? ?? '').trim(),
          teamMembers: members,
          status: (json['status'] as String? ?? 'PENDING').trim(),
          createdAt: _parseDate(json['createdAt']),
          url: json['url'] as String?,
          notes: json['notes'] as String?,
          grade: (json['grade'] as num?)?.toInt(),
          feedback: json['feedback'] as String?,
          reviewedBy: json['reviewedBy'] as String?,
          reviewedAt: _parseDate(json['reviewedAt']),
        ),
      );
    }

    final project = json['project'] as Map<String, dynamic>? ?? const {};
    final user = json['user'] as Map<String, dynamic>? ?? const {};

    return SubmissionModel(
      SubmissionItem(
        id: (json['id'] as String? ?? '').trim(),
        type: 'solo',
        projectTitle: (project['title'] as String? ??
                json['name'] as String? ??
                '')
            .trim(),
        projectDomain: (project['domain'] as String? ?? '').trim(),
        submitterName: (user['name'] as String? ?? '').trim(),
        submitterEmail: (user['email'] as String? ?? '').trim(),
        studentId: (user['id'] as String?)?.trim(),
        status: (json['status'] as String? ?? 'PENDING').trim(),
        createdAt: _parseDate(json['createdAt']),
        url: json['url'] as String?,
        notes: json['notes'] as String?,
        grade: (json['grade'] as num?)?.toInt(),
        feedback: json['feedback'] as String?,
        reviewedBy: json['reviewedBy'] as String?,
        reviewedAt: _parseDate(json['reviewedAt']),
      ),
    );
  }

  final SubmissionItem entity;

  static DateTime? _parseDate(dynamic raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw.trim());
    }
    return null;
  }
}
