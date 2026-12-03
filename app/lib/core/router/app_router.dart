import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audit/presentation/pages/audit_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/community/presentation/pages/community_page.dart';
import '../../features/companies/presentation/pages/companies_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/peers/presentation/pages/peers_page.dart';
import '../../features/permissions/presentation/pages/permissions_page.dart';
import '../../features/projects/presentation/pages/projects_page.dart';
import '../../features/security_review/presentation/pages/security_review_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/students/presentation/pages/student_detail_page.dart';
import '../../features/students/presentation/pages/students_page.dart';
import '../../features/submissions/presentation/pages/submissions_page.dart';
import '../../features/tickets/presentation/pages/tickets_page.dart';
import 'routes.dart';

class _RouterAuthNotifier extends ChangeNotifier {
  _RouterAuthNotifier(this._ref) {
    _sub = _ref.listen<AuthState>(
      authControllerProvider,
      (_, __) => notifyListeners(),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterAuthNotifier(ref);
  ref.onDispose(notifier.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final isLoginRoute = state.matchedLocation == AppRoutes.login;

      if (authState.status == AuthStatus.initial) {
        return isLoginRoute ? null : AppRoutes.login;
      }

      if (!authState.isAuthenticated) {
        return isLoginRoute ? null : AppRoutes.login;
      }

      if (isLoginRoute) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.students,
        builder: (context, state) => const StudentsPage(),
      ),
      GoRoute(
        path: '${AppRoutes.students}/:id',
        builder: (context, state) => StudentDetailPage(
          studentId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.submissions,
        builder: (context, state) => SubmissionsPage(
          initialStatus: state.uri.queryParameters['status'],
        ),
      ),
      GoRoute(
        path: AppRoutes.projects,
        builder: (context, state) => const ProjectsPage(),
      ),
      GoRoute(
        path: AppRoutes.companies,
        builder: (context, state) => const CompaniesPage(),
      ),
      GoRoute(
        path: AppRoutes.community,
        builder: (context, state) => const CommunityPage(),
      ),
      GoRoute(
        path: AppRoutes.peers,
        builder: (context, state) => const PeersPage(),
      ),
      GoRoute(
        path: AppRoutes.tickets,
        builder: (context, state) => const TicketsPage(),
      ),
      GoRoute(
        path: AppRoutes.permissions,
        builder: (context, state) => const PermissionsPage(),
      ),
      GoRoute(
        path: AppRoutes.securityReview,
        builder: (context, state) => SecurityReviewPage(
          initialSubmissionId: state.uri.queryParameters['submissionId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.audit,
        builder: (context, state) => const AuditPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
