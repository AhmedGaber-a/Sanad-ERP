/// Application-wide constants and API endpoint paths.
abstract final class AppConstants {
  static const String appName = 'سند — نظام إدارة الشركة';
  static const String instituteName =
      'معهد المستقبل العالي للدراسات التكنولوجيا المتخصصة';
  static const String appVersion = '1.0.0+1';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  static const int defaultPageSize = 20;
  static const int maxSubmissionsFetchLimit = 200;
  static const int defaultAuditLimit = 20;

  static const String inDevelopmentMessage = 'الميزة قيد التطوير';
  static const String inDevelopmentShort = 'قيد التطوير';

  // Existing v1 / operational endpoints
  static const String loginPath = '/api/erp/auth/login';
  static const String studentsPath = '/api/erp/students';
  static String studentDetailsPath(String id) => '/api/erp/students/$id';
  static const String submissionsPath = '/api/erp/submissions';
  static String reviewSubmissionPath(String type, String id) =>
      '/api/erp/submissions/$type/$id/review';
  static const String communityPath = '/api/erp/community';
  static String communityActionPath(String id) => '/api/erp/community/$id';
  static const String peersPath = '/api/erp/peers';
  static const String academicStatusPath = '/api/erp/v1/academic/status';

  // Part B v2 endpoints
  static const String projectsV2Path = '/api/erp/v2/projects';
  static const String companiesV2Path = '/api/erp/v2/companies';
  static const String casesV2Path = '/api/erp/v2/cases';
  static String caseTransitionV2Path(String id) =>
      '/api/erp/v2/cases/$id/transition';
  static const String professionalEvaluationsV2Path =
      '/api/erp/v2/evaluations/professional';
  static const String moderationV2Path = '/api/erp/v2/moderation';
  static const String securityReviewsV2Path = '/api/erp/v2/security-reviews';
  static const String ticketsV2Path = '/api/erp/v2/tickets';
  static String ticketByIdV2Path(String id) => '/api/erp/v2/tickets/$id';
  static const String permissionsV2Path = '/api/erp/v2/permissions';
  static const String auditV2Path = '/api/erp/v2/audit';
}
