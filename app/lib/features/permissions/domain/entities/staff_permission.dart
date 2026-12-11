class StaffPermissionItem {
  const StaffPermissionItem({
    required this.staffEmail,
    required this.role,
    required this.permissions,
    this.grantedBy,
    this.createdAt,
  });

  final String staffEmail;
  final String role;
  final List<String> permissions;
  final String? grantedBy;
  final DateTime? createdAt;
}
