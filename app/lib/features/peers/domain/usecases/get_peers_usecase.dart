import '../../../../core/error/failure.dart';
import '../entities/peer_endorsement.dart';
import '../repositories/peers_repository.dart';

class GetPeersUseCase {
  const GetPeersUseCase(this._repository);

  final PeersRepository _repository;

  Future<Result<List<PeerEndorsement>>> call({String? status}) =>
      _repository.getEndorsements(status: status);
}
