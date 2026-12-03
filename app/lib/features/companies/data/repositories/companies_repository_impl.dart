import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/company_models.dart';
import '../../domain/repositories/companies_repository.dart';
import '../datasources/companies_remote_datasource.dart';

class CompaniesRepositoryImpl implements CompaniesRepository {
  const CompaniesRepositoryImpl(this._remoteDatasource);

  final CompaniesRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<PartnerCompany>>> getCompanies() async {
    try {
      return Success(await _remoteDatasource.fetchCompanies());
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<PartnerCompany>> createCompany({
    required String name,
    required String contactEmail,
  }) async {
    try {
      return Success(
        await _remoteDatasource.createCompany(
          name: name,
          contactEmail: contactEmail,
        ),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<List<CompanyCase>>> getCases() async {
    try {
      return Success(await _remoteDatasource.fetchCases());
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<CompanyCase>> createCase({
    required String companyId,
    required String title,
    required String type,
  }) async {
    try {
      return Success(
        await _remoteDatasource.createCase(
          companyId: companyId,
          title: title,
          type: type,
        ),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<CompanyCase>> transitionCase({
    required String caseId,
    required String toState,
    String? note,
  }) async {
    try {
      return Success(
        await _remoteDatasource.transitionCase(
          caseId: caseId,
          toState: toState,
          note: note,
        ),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<List<ProfessionalEvaluation>>> getProfessionalEvaluations({
    required String caseId,
  }) async {
    try {
      return Success(
        await _remoteDatasource.fetchProfessionalEvaluations(caseId: caseId),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<ProfessionalEvaluation>> createProfessionalEvaluation({
    required String caseId,
    required String studentId,
    required int scorePercent,
    String? notes,
    bool published = false,
  }) async {
    try {
      return Success(
        await _remoteDatasource.createProfessionalEvaluation(
          caseId: caseId,
          studentId: studentId,
          scorePercent: scorePercent,
          notes: notes,
          published: published,
        ),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
