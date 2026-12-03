import '../../domain/entities/community_post.dart';

class CommunityPostModel {
  const CommunityPostModel(this.entity);

  factory CommunityPostModel.fromJson(
    Map<String, dynamic> json, {
    required String status,
  }) {
    final author = json['author'] as Map<String, dynamic>? ?? const {};
    final rawCreated = json['createdAt'];

    return CommunityPostModel(
      CommunityPost(
        id: (json['id'] as String? ?? '').trim(),
        content: (json['content'] as String? ?? '').trim(),
        authorName: (author['name'] as String? ?? '').trim(),
        authorCollege: (author['college'] as String? ?? '').trim(),
        status: status,
        mediaType: json['mediaType'] as String?,
        moderationNote: json['moderationNote'] as String?,
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final CommunityPost entity;
}
