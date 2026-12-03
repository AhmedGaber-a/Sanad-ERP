import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/peer_endorsement.dart';
import '../../domain/repositories/peers_repository.dart';
import '../../domain/usecases/get_peers_usecase.dart';

final peersRepositoryProvider = Provider<PeersRepository>(
  (ref) => throw UnimplementedError('peersRepositoryProvider must be overridden'),
);

final getPeersUseCaseProvider = Provider<GetPeersUseCase>(
  (ref) => GetPeersUseCase(ref.watch(peersRepositoryProvider)),
);

final peersStatusFilterProvider = StateProvider<String?>((ref) => null);

final peersListProvider =
    FutureProvider.autoDispose<List<PeerEndorsement>>((ref) async {
  final status = ref.watch(peersStatusFilterProvider);
  final result = await ref.watch(getPeersUseCaseProvider)(status: status);
  return result.when(
    success: (items) => items,
    failure: (failure) => throw failure,
  );
});
