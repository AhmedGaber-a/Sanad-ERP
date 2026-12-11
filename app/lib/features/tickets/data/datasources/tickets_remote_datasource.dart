import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/ticket.dart';
import '../models/ticket_model.dart';

abstract interface class TicketsRemoteDatasource {
  Future<List<SupportTicket>> fetchTickets();

  Future<SupportTicket> updateStatus({
    required String id,
    required String status,
  });
}

class TicketsRemoteDatasourceImpl implements TicketsRemoteDatasource {
  const TicketsRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<SupportTicket>> fetchTickets() async {
    final json = await _client.getMap(AppConstants.ticketsV2Path);
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => TicketModel.fromJson(e).entity)
        .toList();
  }

  @override
  Future<SupportTicket> updateStatus({
    required String id,
    required String status,
  }) async {
    final json = await _client.patchMap(
      AppConstants.ticketByIdV2Path(id),
      data: <String, dynamic>{'status': status},
    );
    return TicketModel.fromJson(_client.unwrapItem(json)).entity;
  }
}
