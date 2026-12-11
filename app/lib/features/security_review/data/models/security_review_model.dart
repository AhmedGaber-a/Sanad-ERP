import '../../domain/entities/security_review.dart';

class SecurityReviewModel {
  const SecurityReviewModel(this.entity);

  factory SecurityReviewModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'];
    return SecurityReviewModel(
      SecurityReview(
        id: (json['id'] as String? ?? '').trim(),
        submissionId: (json['submissionId'] as String? ?? '').trim(),
        result: (json['result'] as String? ?? 'PASSED').trim(),
        notes: json['notes'] as String?,
        reviewedBy:
            (json['byStaff'] as String? ?? json['reviewedBy'] as String?)
                ?.trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final SecurityReview entity;
}
