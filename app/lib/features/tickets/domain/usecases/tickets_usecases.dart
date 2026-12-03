import '../../../../core/error/failure.dart';
import '../entities/ticket.dart';
import '../repositories/tickets_repository.dart';

class GetTicketsUseCase {
  const GetTicketsUseCase(this._repository);

  final TicketsRepository _repository;

  Future<Result<List<SupportTicket>>> call() => _repository.getTickets();
}

class UpdateTicketStatusUseCase {
  const UpdateTicketStatusUseCase(this._repository);

  final TicketsRepository _repository;

  Future<Result<SupportTicket>> call({
    required String id,
    required String status,
  }) {
    if (!SupportTicket.allowedStatuses.contains(status)) {
      return Future.value(
        const Err(ValidationFailure('حالة التذكرة غير صالحة')),
      );
    }
    return _repository.updateTicketStatus(id: id, status: status);
  }
}
