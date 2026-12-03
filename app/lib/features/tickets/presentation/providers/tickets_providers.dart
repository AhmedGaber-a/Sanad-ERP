import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/ticket.dart';
import '../../domain/repositories/tickets_repository.dart';
import '../../domain/usecases/tickets_usecases.dart';

final ticketsRepositoryProvider = Provider<TicketsRepository>(
  (ref) =>
      throw UnimplementedError('ticketsRepositoryProvider must be overridden'),
);

final getTicketsUseCaseProvider = Provider<GetTicketsUseCase>(
  (ref) => GetTicketsUseCase(ref.watch(ticketsRepositoryProvider)),
);

final updateTicketStatusUseCaseProvider = Provider<UpdateTicketStatusUseCase>(
  (ref) => UpdateTicketStatusUseCase(ref.watch(ticketsRepositoryProvider)),
);

final ticketsListProvider =
    FutureProvider.autoDispose<List<SupportTicket>>((ref) async {
  final res = await ref.watch(getTicketsUseCaseProvider)();
  return res.when(success: (d) => d, failure: (f) => throw f);
});

final ticketUpdatingProvider = StateProvider<bool>((ref) => false);

final ticketActionsProvider = Provider<TicketActionsController>(
  (ref) => TicketActionsController(ref),
);

class TicketActionsController {
  const TicketActionsController(this._ref);

  final Ref _ref;

  Future<(bool, String)> updateStatus({
    required String id,
    required String status,
  }) async {
    _ref.read(ticketUpdatingProvider.notifier).state = true;
    try {
      final res = await _ref.read(updateTicketStatusUseCaseProvider)(
        id: id,
        status: status,
      );
      final outcome = res.when(
        success: (_) {
          _ref.invalidate(ticketsListProvider);
          return (true, 'تم تحديث حالة التذكرة بنجاح');
        },
        failure: (f) => (false, f.message),
      );
      return outcome;
    } finally {
      _ref.read(ticketUpdatingProvider.notifier).state = false;
    }
  }
}
