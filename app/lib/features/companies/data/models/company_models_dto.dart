import '../../domain/entities/company_models.dart';

class PartnerCompanyModel {
  const PartnerCompanyModel(this.entity);

  factory PartnerCompanyModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'];
    return PartnerCompanyModel(
      PartnerCompany(
        id: (json['id'] as String? ?? '').trim(),
        name: (json['name'] as String? ?? '').trim(),
        contactEmail: (json['contactEmail'] as String? ?? '').trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final PartnerCompany entity;
}

class CompanyCaseModel {
  const CompanyCaseModel(this.entity);

  factory CompanyCaseModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'];
    final company = json['company'] as Map<String, dynamic>?;
    return CompanyCaseModel(
      CompanyCase(
        id: (json['id'] as String? ?? '').trim(),
        companyId: (json['companyId'] as String? ?? '').trim(),
        title: (json['title'] as String? ?? '').trim(),
        type: (json['type'] as String? ?? 'SOLO').trim(),
        state: (json['state'] as String? ??
                json['status'] as String? ??
                'RECEIVED')
            .trim(),
        companyName: (company?['name'] as String?)?.trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final CompanyCase entity;
}

class ProfessionalEvaluationModel {
  const ProfessionalEvaluationModel(this.entity);

  factory ProfessionalEvaluationModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'];
    return ProfessionalEvaluationModel(
      ProfessionalEvaluation(
        id: (json['id'] as String? ?? '').trim(),
        caseId: (json['caseId'] as String? ?? '').trim(),
        studentId: (json['studentId'] as String? ?? '').trim(),
        scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
        published: json['published'] as bool? ?? false,
        notes: json['notes'] as String?,
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final ProfessionalEvaluation entity;
}
