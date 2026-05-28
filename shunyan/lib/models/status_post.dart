class StatusPost {
  final String postId;
  final String authorId;
  final String? text;
  final List<String> imageUrls;
  final DateTime createdAt;
  final List<String> likedBy;
  final int commentCount;

  StatusPost({
    required this.postId,
    required this.authorId,
    this.text,
    this.imageUrls = const [],
    required this.createdAt,
    this.likedBy = const [],
    this.commentCount = 0,
  });

  factory StatusPost.fromMap(Map<String, dynamic> map, String postId) {
    return StatusPost(
      postId: postId,
      authorId: map['author_id'] as String,
      text: map['text'] as String?,
      imageUrls: List<String>.from(map['image_urls'] as List? ?? []),
      createdAt: DateTime.parse(map['created_at'] as String),
      likedBy: List<String>.from(map['liked_by'] as List? ?? []),
      commentCount: map['comment_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'author_id': authorId,
      'text': text,
      'image_urls': imageUrls,
      'created_at': createdAt.toIso8601String(),
      'liked_by': likedBy,
      'comment_count': commentCount,
    };
  }
}

class StatusComment {
  final String commentId;
  final String authorId;
  final String text;
  final DateTime createdAt;

  StatusComment({
    required this.commentId,
    required this.authorId,
    required this.text,
    required this.createdAt,
  });

  factory StatusComment.fromMap(Map<String, dynamic> map, String commentId) {
    return StatusComment(
      commentId: commentId,
      authorId: map['author_id'] as String,
      text: map['text'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'author_id': authorId,
      'text': text,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
