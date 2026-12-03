import '../../../../core/error/failure.dart';
import '../entities/company_models.dart';

abstract interface class CompaniesRepository {
  Future<Result<List<PartnerCompany>>> getCompanies();

  Future<Result<PartnerCompany>> createCompany({
    required String name,
    required String contactEmail,
  });

  Future<Result<List<CompanyCase>>> getCases();

  Future<Result<CompanyCase>> createCase({
    required String companyId,
    required String title,
    required String type,
  });

  Future<Result<CompanyCase>> transitionCase({
    required String caseId,
    required String toState,
    String? note,
  });

  Future<Result<List<ProfessionalEvaluation>>> getProfessionalEvaluations({
    required String caseId,
  });

  Future<Result<ProfessionalEvaluation>> createProfessionalEvaluation({
    required String caseId,
    required String studentId,
    required int scorePercent,
    String? notes,
    bool published = false,
  });
}
