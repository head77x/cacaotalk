enum PostType { text, image, video, live }

class Post {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorProfileUrl;
  final PostType type;
  final String? content;
  final List<String> mediaUrls;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final DateTime createdAt;
  final List<PostComment> comments;
  final String? musicTitle;
  final String? musicArtist;

  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorProfileUrl,
    required this.type,
    this.content,
    this.mediaUrls = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    required this.createdAt,
    this.comments = const [],
    this.musicTitle,
    this.musicArtist,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorProfileUrl: json['authorProfileUrl'] as String?,
      type: PostType.values.firstWhere(
        (e) => e.name == (json['type'] as String? ?? 'text'),
      ),
      content: json['content'] as String?,
      mediaUrls:
          (json['mediaUrls'] as List<dynamic>? ?? []).cast<String>(),
      likeCount: json['likeCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      musicTitle: json['musicTitle'] as String?,
      musicArtist: json['musicArtist'] as String?,
    );
  }
}

class PostComment {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorProfileUrl;
  final String content;
  final int likeCount;
  final DateTime createdAt;

  const PostComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorProfileUrl,
    required this.content,
    this.likeCount = 0,
    required this.createdAt,
  });
}
