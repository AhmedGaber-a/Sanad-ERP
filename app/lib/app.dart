import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_constants.dart';
import 'core/network/auth_interceptor.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/secure_token_store.dart';
import 'core/theme/app_theme.dart';
import 'features/audit/data/datasources/audit_remote_datasource.dart';
import 'features/audit/data/repositories/audit_repository_impl.dart';
import 'features/audit/presentation/providers/audit_providers.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/community/data/datasources/community_remote_datasource.dart';
import 'features/community/data/repositories/community_repository_impl.dart';
import 'features/community/presentation/providers/community_providers.dart';
import 'features/companies/data/datasources/companies_remote_datasource.dart';
import 'features/companies/data/repositories/companies_repository_impl.dart';
import 'features/companies/presentation/providers/companies_providers.dart';
import 'features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/presentation/providers/dashboard_providers.dart';
import 'features/peers/data/datasources/peers_remote_datasource.dart';
import 'features/peers/data/repositories/peers_repository_impl.dart';
import 'features/peers/presentation/providers/peers_providers.dart';
import 'features/permissions/data/datasources/permissions_remote_datasource.dart';
import 'features/permissions/data/repositories/permissions_repository_impl.dart';
import 'features/permissions/presentation/providers/permissions_providers.dart';
import 'features/projects/data/datasources/projects_remote_datasource.dart';
import 'features/projects/data/repositories/projects_repository_impl.dart';
import 'features/projects/presentation/providers/projects_providers.dart';
import 'features/security_review/data/datasources/security_review_remote_datasource.dart';
import 'features/security_review/data/repositories/security_review_repository_impl.dart';
import 'features/security_review/presentation/providers/security_review_providers.dart';
import 'features/students/data/datasources/students_remote_datasource.dart';
import 'features/students/data/repositories/students_repository_impl.dart';
import 'features/students/presentation/providers/students_providers.dart';
import 'features/submissions/data/datasources/submissions_remote_datasource.dart';
import 'features/submissions/data/repositories/submissions_repository_impl.dart';
import 'features/submissions/presentation/providers/submissions_providers.dart';
import 'features/tickets/data/datasources/tickets_remote_datasource.dart';
import 'features/tickets/data/repositories/tickets_repository_impl.dart';
import 'features/tickets/presentation/providers/tickets_providers.dart';

/// Builds the root [ProviderScope] wiring `data` implementations into `domain`
/// repository providers so `presentation` never imports `data`.
Widget buildSanadErpRoot({
  SecureTokenStore? tokenStore,
  DioClient? dioClient,
}) {
  final resolvedStore = tokenStore ?? SecureTokenStore();
  final invalidator = SessionInvalidator();
  final resolvedClient = dioClient ??
      DioClient(
        tokenStore: resolvedStore,
        onUnauthorized: invalidator.notifyExpired,
      );

  return ProviderScope(
    overrides: [
      sessionInvalidatorProvider.overrideWithValue(invalidator),
      authRepositoryProvider.overrideWithValue(
        AuthRepositoryImpl(
          remoteDatasource: AuthRemoteDatasourceImpl(resolvedClient),
          tokenStore: resolvedStore,
        ),
      ),
      dashboardRepositoryProvider.overrideWithValue(
        DashboardRepositoryImpl(
          DashboardRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      studentsRepositoryProvider.overrideWithValue(
        StudentsRepositoryImpl(
          StudentsRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      submissionsRepositoryProvider.overrideWithValue(
        SubmissionsRepositoryImpl(
          SubmissionsRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      projectsRepositoryProvider.overrideWithValue(
        ProjectsRepositoryImpl(
          ProjectsRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      companiesRepositoryProvider.overrideWithValue(
        CompaniesRepositoryImpl(
          CompaniesRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      communityRepositoryProvider.overrideWithValue(
        CommunityRepositoryImpl(
          CommunityRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      peersRepositoryProvider.overrideWithValue(
        PeersRepositoryImpl(
          PeersRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      ticketsRepositoryProvider.overrideWithValue(
        TicketsRepositoryImpl(
          TicketsRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      permissionsRepositoryProvider.overrideWithValue(
        PermissionsRepositoryImpl(
          PermissionsRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      securityReviewRepositoryProvider.overrideWithValue(
        SecurityReviewRepositoryImpl(
          SecurityReviewRemoteDatasourceImpl(resolvedClient),
        ),
      ),
      auditRepositoryProvider.overrideWithValue(
        AuditRepositoryImpl(
          AuditRemoteDatasourceImpl(resolvedClient),
        ),
      ),
    ],
    child: const SanadErpApp(),
  );
}

class SanadErpApp extends ConsumerWidget {
  const SanadErpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
