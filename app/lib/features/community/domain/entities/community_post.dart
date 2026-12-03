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
