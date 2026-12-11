import '../../domain/entities/ticket.dart';

class TicketModel {
  const TicketModel(this.entity);

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'];
    return TicketModel(
      SupportTicket(
        id: (json['id'] as String? ?? '').trim(),
        subject: (json['subject'] as String? ??
                json['title'] as String? ??
                'تذكرة دعم')
            .trim(),
        status: (json['status'] as String? ?? 'OPEN').trim(),
        studentId: (json['studentId'] as String?)?.trim(),
        description: (json['description'] as String? ??
                json['message'] as String?)
            ?.trim(),
        studentEmail: (json['studentEmail'] as String? ??
                json['email'] as String?)
            ?.trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final SupportTicket entity;
}
