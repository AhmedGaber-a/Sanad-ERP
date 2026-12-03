import '../../../../core/error/failure.dart';
import '../entities/peer_endorsement.dart';

abstract interface class PeersRepository {
  Future<Result<List<PeerEndorsement>>> getEndorsements({String? status});
}
