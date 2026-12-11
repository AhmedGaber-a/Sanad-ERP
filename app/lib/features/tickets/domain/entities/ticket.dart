class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.subject,
    required this.status,
    this.studentId,
    this.description,
    this.studentEmail,
    this.createdAt,
  });

  static const List<String> allowedStatuses = [
    'OPEN',
    'IN_PROGRESS',
    'CLOSED',
  ];

  final String id;
  final String subject;
  final String status;
  final String? studentId;
  final String? description;
  final String? studentEmail;
  final DateTime? createdAt;
}
