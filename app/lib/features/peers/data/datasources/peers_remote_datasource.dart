import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/peer_endorsement.dart';
import '../models/peer_endorsement_model.dart';

abstract interface class PeersRemoteDatasource {
  Future<List<PeerEndorsement>> fetchEndorsements({String? status});
}

class PeersRemoteDatasourceImpl implements PeersRemoteDatasource {
  const PeersRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<PeerEndorsement>> fetchEndorsements({String? status}) async {
    final json = await _client.getMap(
      AppConstants.peersPath,
      queryParameters: <String, dynamic>{
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((item) => PeerEndorsementModel.fromJson(item).entity)
        .toList();
  }
}
