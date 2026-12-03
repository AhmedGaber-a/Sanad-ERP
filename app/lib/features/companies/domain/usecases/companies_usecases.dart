import '../../../../core/error/failure.dart';
import '../entities/company_models.dart';
import '../repositories/companies_repository.dart';

class GetCompaniesUseCase {
  const GetCompaniesUseCase(this._repository);

  final CompaniesRepository _repository;

  Future<Result<List<PartnerCompany>>> call() => _repository.getCompanies();
}

class CreateCompanyUseCase {
  const CreateCompanyUseCase(this._repository);

  final CompaniesRepository _repository;

  Future<Result<PartnerCompany>> call({
    required String name,
    required String contactEmail,
  }) {
    if (name.trim().isEmpty || contactEmail.trim().isEmpty) {
      return Future.value(
        const Err(ValidationFailure('أدخل اسم الشركة والبريد الإلكتروني')),
      );
    }
    return _repository.createCompany(
      name: name.trim(),
      contactEmail: contactEmail.trim().toLowerCase(),
    );
  }
}

class GetCompanyCasesUseCase {
  const GetCompanyCasesUseCase(this._repository);

  final CompaniesRepository _repository;

  Future<Result<List<CompanyCase>>> call() => _repository.getCases();
}

class CreateCompanyCaseUseCase {
  const CreateCompanyCaseUseCase(this._repository);

  final CompaniesRepository _repository;

  Future<Result<CompanyCase>> call({
    required String companyId,
    required String title,
    required String type,
  }) {
    if (companyId.trim().isEmpty || title.trim().isEmpty) {
      return Future.value(
        const Err(ValidationFailure('يرجى اختيار الشركة وإدخال عنوان الحالة')),
      );
    }
    return _repository.createCase(
      companyId: companyId.trim(),
      title: title.trim(),
      type: type,
    );
  }
}

class TransitionCompanyCaseUseCase {
  const TransitionCompanyCaseUseCase(this._repository);

  final CompaniesRepository _repository;

  Future<Result<CompanyCase>> call({
    required String caseId,
    required String toState,
    String? note,
  }) {
    if (!CompanyCase.workflowOrder.contains(toState)) {
      return Future.value(
        const Err(ValidationFailure('حالة الانتقال غير صالحة')),
      );
    }
    return _repository.transitionCase(
      caseId: caseId,
      toState: toState,
      note: note?.trim(),
    );
  }
}

class GetProfessionalEvaluationsUseCase {
  const GetProfessionalEvaluationsUseCase(this._repository);

  final CompaniesRepository _repository;

  Future<Result<List<ProfessionalEvaluation>>> call({required String caseId}) =>
      _repository.getProfessionalEvaluations(caseId: caseId.trim());
}

class CreateProfessionalEvaluationUseCase {
  const CreateProfessionalEvaluationUseCase(this._repository);

  final CompaniesRepository _repository;

  Future<Result<ProfessionalEvaluation>> call({
    required String caseId,
    required String studentId,
    required int scorePercent,
    String? notes,
    bool published = false,
  }) {
    if (caseId.trim().isEmpty || studentId.trim().isEmpty) {
      return Future.value(
        const Err(ValidationFailure('يرجى إدخال معرّف الحالة ومعرّف الطالب')),
      );
    }
    if (scorePercent < 0 || scorePercent > 100) {
      return Future.value(
        const Err(ValidationFailure('النسبة المئوية يجب أن تكون بين ٠ و ١٠٠')),
      );
    }
    return _repository.createProfessionalEvaluation(
      caseId: caseId.trim(),
      studentId: studentId.trim(),
      scorePercent: scorePercent,
      notes: notes?.trim(),
      published: published,
    );
  }
}
