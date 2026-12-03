import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/company_models.dart';
import '../../domain/repositories/companies_repository.dart';
import '../../domain/usecases/companies_usecases.dart';

final companiesRepositoryProvider = Provider<CompaniesRepository>(
  (ref) => throw UnimplementedError(
    'companiesRepositoryProvider must be overridden',
  ),
);

final getCompaniesUseCaseProvider = Provider<GetCompaniesUseCase>(
  (ref) => GetCompaniesUseCase(ref.watch(companiesRepositoryProvider)),
);

final createCompanyUseCaseProvider = Provider<CreateCompanyUseCase>(
  (ref) => CreateCompanyUseCase(ref.watch(companiesRepositoryProvider)),
);

final getCompanyCasesUseCaseProvider = Provider<GetCompanyCasesUseCase>(
  (ref) => GetCompanyCasesUseCase(ref.watch(companiesRepositoryProvider)),
);

final createCompanyCaseUseCaseProvider = Provider<CreateCompanyCaseUseCase>(
  (ref) => CreateCompanyCaseUseCase(ref.watch(companiesRepositoryProvider)),
);

final transitionCompanyCaseUseCaseProvider =
    Provider<TransitionCompanyCaseUseCase>(
  (ref) =>
      TransitionCompanyCaseUseCase(ref.watch(companiesRepositoryProvider)),
);

final getProfessionalEvaluationsUseCaseProvider =
    Provider<GetProfessionalEvaluationsUseCase>(
  (ref) => GetProfessionalEvaluationsUseCase(
    ref.watch(companiesRepositoryProvider),
  ),
);

final createProfessionalEvaluationUseCaseProvider =
    Provider<CreateProfessionalEvaluationUseCase>(
  (ref) => CreateProfessionalEvaluationUseCase(
    ref.watch(companiesRepositoryProvider),
  ),
);

final companiesListProvider =
    FutureProvider.autoDispose<List<PartnerCompany>>((ref) async {
  final res = await ref.watch(getCompaniesUseCaseProvider)();
  return res.when(success: (d) => d, failure: (f) => throw f);
});

final companyCasesListProvider =
    FutureProvider.autoDispose<List<CompanyCase>>((ref) async {
  final res = await ref.watch(getCompanyCasesUseCaseProvider)();
  return res.when(success: (d) => d, failure: (f) => throw f);
});

final selectedEvalCaseIdProvider = StateProvider<String>((ref) => '');

final professionalEvaluationsProvider =
    FutureProvider.autoDispose<List<ProfessionalEvaluation>>((ref) async {
  final caseId = ref.watch(selectedEvalCaseIdProvider);
  final res =
      await ref.watch(getProfessionalEvaluationsUseCaseProvider)(caseId: caseId);
  return res.when(success: (d) => d, failure: (f) => throw f);
});

final companiesActionBusyProvider = StateProvider<bool>((ref) => false);

final companiesActionsProvider = Provider<CompaniesActionsController>(
  (ref) => CompaniesActionsController(ref),
);

class CompaniesActionsController {
  const CompaniesActionsController(this._ref);

  final Ref _ref;

  Future<(bool, String)> createCompany({
    required String name,
    required String contactEmail,
  }) async {
    _ref.read(companiesActionBusyProvider.notifier).state = true;
    try {
      final res = await _ref.read(createCompanyUseCaseProvider)(
        name: name,
        contactEmail: contactEmail,
      );
      final outcome = res.when(
        success: (_) {
          _ref.invalidate(companiesListProvider);
          return (true, 'تمت إضافة الشركة الشريكة بنجاح');
        },
        failure: (f) => (false, f.message),
      );
      return outcome;
    } finally {
      _ref.read(companiesActionBusyProvider.notifier).state = false;
    }
  }

  Future<(bool, String)> createCase({
    required String companyId,
    required String title,
    required String type,
  }) async {
    _ref.read(companiesActionBusyProvider.notifier).state = true;
    try {
      final res = await _ref.read(createCompanyCaseUseCaseProvider)(
        companyId: companyId,
        title: title,
        type: type,
      );
      final outcome = res.when(
        success: (_) {
          _ref.invalidate(companyCasesListProvider);
          return (true, 'تم إنشاء حالة الشركة بنجاح');
        },
        failure: (f) => (false, f.message),
      );
      return outcome;
    } finally {
      _ref.read(companiesActionBusyProvider.notifier).state = false;
    }
  }

  Future<(bool, String)> transitionCase({
    required String caseId,
    required String toState,
    String? note,
  }) async {
    _ref.read(companiesActionBusyProvider.notifier).state = true;
    try {
      final res = await _ref.read(transitionCompanyCaseUseCaseProvider)(
        caseId: caseId,
        toState: toState,
        note: note,
      );
      final outcome = res.when(
        success: (_) {
          _ref.invalidate(companyCasesListProvider);
          return (true, 'تم تحديث مرحلة الحالة بنجاح');
        },
        failure: (f) => (false, f.message),
      );
      return outcome;
    } finally {
      _ref.read(companiesActionBusyProvider.notifier).state = false;
    }
  }

  Future<(bool, String)> createEvaluation({
    required String caseId,
    required String studentId,
    required int scorePercent,
    String? notes,
    bool published = false,
  }) async {
    _ref.read(companiesActionBusyProvider.notifier).state = true;
    try {
      final res = await _ref.read(createProfessionalEvaluationUseCaseProvider)(
        caseId: caseId,
        studentId: studentId,
        scorePercent: scorePercent,
        notes: notes,
        published: published,
      );
      final outcome = res.when(
        success: (_) {
          _ref.invalidate(professionalEvaluationsProvider);
          return (true, 'تم حفظ التقييم المهني بنجاح');
        },
        failure: (f) => (false, f.message),
      );
      return outcome;
    } finally {
      _ref.read(companiesActionBusyProvider.notifier).state = false;
    }
  }
}
