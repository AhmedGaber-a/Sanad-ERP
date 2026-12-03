import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/peer_endorsement.dart';
import '../../domain/repositories/peers_repository.dart';
import '../datasources/peers_remote_datasource.dart';

class PeersRepositoryImpl implements PeersRepository {
  const PeersRepositoryImpl(this._remoteDatasource);

  final PeersRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<PeerEndorsement>>> getEndorsements({
    String? status,
  }) async {
    try {
      final items = await _remoteDatasource.fetchEndorsements(status: status);
      return Success(items);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
