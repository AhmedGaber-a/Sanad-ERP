import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/repositories/tickets_repository.dart';
import '../datasources/tickets_remote_datasource.dart';

class TicketsRepositoryImpl implements TicketsRepository {
  const TicketsRepositoryImpl(this._remoteDatasource);

  final TicketsRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<SupportTicket>>> getTickets() async {
    try {
      return Success(await _remoteDatasource.fetchTickets());
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<SupportTicket>> updateTicketStatus({
    required String id,
    required String status,
  }) async {
    try {
      return Success(
        await _remoteDatasource.updateStatus(id: id, status: status),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
