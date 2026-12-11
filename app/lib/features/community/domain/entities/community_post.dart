class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.content,
    required this.authorName,
    required this.authorCollege,
    required this.status,
    this.mediaType,
    this.moderationNote,
    this.createdAt,
  });

  final String id;
  final String content;
  final String authorName;
  final String authorCollege;
  final String status;
  final String? mediaType;
  final String? moderationNote;
  final DateTime? createdAt;
}

class ModerationDecisionRecord {
  const ModerationDecisionRecord({
    required this.id,
    required this.communityItemId,
    required this.decision,
    required this.byStaff,
    this.createdAt,
  });

  final String id;
  final String communityItemId;
  final String decision;
  final String byStaff;
  final DateTime? createdAt;
}
