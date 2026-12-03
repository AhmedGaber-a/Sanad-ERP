class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.actor,
    required this.action,
    this.target,
    this.createdAt,
  });

  final String id;
  final String actor;
  final String action;
  final String? target;
  final DateTime? createdAt;
}
