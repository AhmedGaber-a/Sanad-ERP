class StaffPermissionItem {
  const StaffPermissionItem({
    required this.staffEmail,
    required this.role,
    required this.permissions,
  });

  final String staffEmail;
  final String role;
  final List<String> permissions;
}
