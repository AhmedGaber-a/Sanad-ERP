class PeerEndorsement {
  const PeerEndorsement({
    required this.id,
    required this.skill,
    required this.status,
    required this.attempts,
    required this.teacherName,
    required this.teacherCollege,
    required this.learnerName,
    required this.learnerCollege,
    this.score,
    this.createdAt,
  });

  final String id;
  final String skill;
  final String status;
  final int attempts;
  final String teacherName;
  final String teacherCollege;
  final String learnerName;
  final String learnerCollege;
  final int? score;
  final DateTime? createdAt;
}
