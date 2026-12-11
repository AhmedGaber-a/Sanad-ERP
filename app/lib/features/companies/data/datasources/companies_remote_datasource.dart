import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/company_models.dart';
import '../models/company_models_dto.dart';

abstract interface class CompaniesRemoteDatasource {
  Future<List<PartnerCompany>> fetchCompanies();

  Future<PartnerCompany> createCompany({
    required String name,
    required String contactEmail,
  });

  Future<List<CompanyCase>> fetchCases();

  Future<CompanyCase> createCase({
    required String companyId,
    required String title,
    required String type,
  });

  Future<CompanyCase> transitionCase({
    required String caseId,
    required String toState,
    String? note,
  });

  Future<List<ProfessionalEvaluation>> fetchProfessionalEvaluations({
    required String caseId,
  });

  Future<ProfessionalEvaluation> createProfessionalEvaluation({
    required String caseId,
    required String studentId,
    required int scorePercent,
    String? notes,
    required bool published,
  });
}

class CompaniesRemoteDatasourceImpl implements CompaniesRemoteDatasource {
  const CompaniesRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<PartnerCompany>> fetchCompanies() async {
    final json = await _client.getMap(AppConstants.companiesV2Path);
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => PartnerCompanyModel.fromJson(e).entity)
        .toList();
  }

  @override
  Future<PartnerCompany> createCompany({
    required String name,
    required String contactEmail,
  }) async {
    final json = await _client.postMap(
      AppConstants.companiesV2Path,
      data: <String, dynamic>{
        'name': name,
        'contactEmail': contactEmail,
      },
    );
    return PartnerCompanyModel.fromJson(_client.unwrapItem(json)).entity;
  }

  @override
  Future<List<CompanyCase>> fetchCases() async {
    final json = await _client.getMap(AppConstants.casesV2Path);
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => CompanyCaseModel.fromJson(e).entity)
        .toList();
  }

  @override
  Future<CompanyCase> createCase({
    required String companyId,
    required String title,
    required String type,
  }) async {
    final json = await _client.postMap(
      AppConstants.casesV2Path,
      data: <String, dynamic>{
        'companyId': companyId,
        'title': title,
        'type': type,
      },
    );
    return CompanyCaseModel.fromJson(_client.unwrapItem(json)).entity;
  }

  @override
  Future<CompanyCase> transitionCase({
    required String caseId,
    required String toState,
    String? note,
  }) async {
    final json = await _client.postMap(
      AppConstants.caseTransitionV2Path(caseId),
      data: <String, dynamic>{
        'toState': toState,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
    return CompanyCaseModel.fromJson(_client.unwrapItem(json)).entity;
  }

  @override
  Future<List<ProfessionalEvaluation>> fetchProfessionalEvaluations({
    required String caseId,
  }) async {
    final json = await _client.getMap(
      AppConstants.professionalEvaluationsV2Path,
      queryParameters: <String, dynamic>{
        if (caseId.isNotEmpty) 'caseId': caseId,
      },
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final all = rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => ProfessionalEvaluationModel.fromJson(e).entity)
        .toList();
    if (caseId.isEmpty) {
      return all;
    }
    return all.where((e) => e.caseId == caseId).toList();
  }

  @override
  Future<ProfessionalEvaluation> createProfessionalEvaluation({
    required String caseId,
    required String studentId,
    required int scorePercent,
    String? notes,
    required bool published,
  }) async {
    final json = await _client.postMap(
      AppConstants.professionalEvaluationsV2Path,
      data: <String, dynamic>{
        'caseId': caseId,
        'studentId': studentId,
        'scorePercent': scorePercent,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        'published': published,
      },
    );
    return ProfessionalEvaluationModel.fromJson(_client.unwrapItem(json))
        .entity;
  }
}
