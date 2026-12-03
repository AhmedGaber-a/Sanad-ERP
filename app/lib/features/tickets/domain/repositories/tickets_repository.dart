import '../../../../core/error/failure.dart';
import '../entities/ticket.dart';

abstract interface class TicketsRepository {
  Future<Result<List<SupportTicket>>> getTickets();

  Future<Result<SupportTicket>> updateTicketStatus({
    required String id,
    required String status,
  });
}
