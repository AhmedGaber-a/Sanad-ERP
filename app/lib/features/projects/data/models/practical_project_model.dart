import '../../domain/entities/practical_project.dart';

class PracticalProjectModel {
  const PracticalProjectModel(this.entity);

  factory PracticalProjectModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'];
    return PracticalProjectModel(
      PracticalProject(
        id: (json['id'] as String? ?? '').trim(),
        title: (json['title'] as String? ?? '').trim(),
        description: (json['description'] as String? ?? '').trim(),
        type: (json['type'] as String? ?? 'SOLO').trim(),
        domain: (json['domain'] as String? ?? '').trim(),
        isPublished: json['isPublished'] as bool? ?? false,
        visibility: (json['visibility'] as String? ?? 'PUBLIC').trim(),
        academicOfferingId: (json['academicOfferingId'] as String?)?.trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final PracticalProject entity;
}
