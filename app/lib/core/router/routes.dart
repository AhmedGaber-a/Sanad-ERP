/// Route path constants for the entire ERP application.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String students = '/students';
  static String studentDetails(String id) => '/students/$id';
  static const String submissions = '/submissions';
  static const String projects = '/projects';
  static const String companies = '/companies';
  static const String community = '/community';
  static const String peers = '/peers';
  static const String tickets = '/tickets';
  static const String permissions = '/permissions';
  static const String securityReview = '/security-review';
  static const String audit = '/audit';
  static const String settings = '/settings';
}
