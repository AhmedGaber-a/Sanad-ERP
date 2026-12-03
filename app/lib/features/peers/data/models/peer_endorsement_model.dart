import '../../domain/entities/peer_endorsement.dart';

class PeerEndorsementModel {
  const PeerEndorsementModel(this.entity);

  factory PeerEndorsementModel.fromJson(Map<String, dynamic> json) {
    final teacher = json['teacher'] as Map<String, dynamic>? ?? const {};
    final learner = json['learner'] as Map<String, dynamic>? ?? const {};
    final rawCreated = json['createdAt'];

    return PeerEndorsementModel(
      PeerEndorsement(
        id: (json['id'] as String? ?? '').trim(),
        skill: (json['skill'] as String? ?? '').trim(),
        status: (json['status'] as String? ?? 'EXAM_PENDING').trim(),
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
        score: (json['score'] as num?)?.toInt(),
        teacherName: (teacher['name'] as String? ?? '').trim(),
        teacherCollege: (teacher['college'] as String? ?? '').trim(),
        learnerName: (learner['name'] as String? ?? '').trim(),
        learnerCollege: (learner['college'] as String? ?? '').trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final PeerEndorsement entity;
}
