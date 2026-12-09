class ForumComment {
  final int id;
  final String author;
  final String content;
  final DateTime datePosted;
  final int? parentId;
  final bool isAuthor;
  final List<ForumComment> replies;

  ForumComment({
    required this.id,
    required this.author,
    required this.content,
    required this.datePosted,
    this.parentId,
    required this.isAuthor,
    required this.replies,
  });

  factory ForumComment.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['replies'] as List<dynamic>? ?? [];
    return ForumComment(
      id: json['id'] as int,
      author: json['author'] as String? ?? 'Anonim',
      content: json['content'] as String? ?? '',
      datePosted:
          DateTime.tryParse(json['date_posted'] as String? ?? '') ??
          DateTime.now(),
      parentId: json['parent'] as int?,
      isAuthor: json['is_author'] as bool? ?? false,
      replies: rawReplies
          .map((e) => ForumComment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ForumThread {
  final int id;
  final String slug;
  final String title;
  final String author;
  final String? description;
  final String content;
  final DateTime publishedDateTime;
  final int upvotesCount;
  final int commentsCount;
  final bool isUpvoted;
  final bool isAuthor;
  final List<ForumComment> comments;

  ForumThread({
    required this.id,
    required this.slug,
    required this.title,
    required this.author,
    this.description,
    required this.content,
    required this.publishedDateTime,
    required this.upvotesCount,
    required this.commentsCount,
    required this.isUpvoted,
    required this.isAuthor,
    this.comments = const [],
  });

  factory ForumThread.fromJson(Map<String, dynamic> json) {
    final rawComments = json['comments'] as List<dynamic>? ?? [];
    return ForumThread(
      id: json['id'] as int,
      slug: json['slug'] as String,
      title: json['title'] as String,
      author: json['author'] as String? ?? 'Anonim',
      description: json['description'] as String?,
      content: json['content'] as String? ?? '',
      publishedDateTime:
          DateTime.tryParse(json['published_date_time'] as String? ?? '') ??
          DateTime.now(),
      upvotesCount: json['upvotes_count'] as int? ?? 0,
      commentsCount: json['comments_count'] as int? ?? 0,
      isUpvoted: json['is_upvoted'] as bool? ?? false,
      isAuthor: json['is_author'] as bool? ?? false,
      comments: rawComments
          .map((e) => ForumComment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  ForumThread copyWith({
    String? slug,
    String? title,
    String? description,
    String? content,
    int? upvotesCount,
    int? commentsCount,
    bool? isUpvoted,
    List<ForumComment>? comments,
  }) {
    return ForumThread(
      id: id,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      author: author,
      description: description ?? this.description,
      content: content ?? this.content,
      publishedDateTime: publishedDateTime,
      upvotesCount: upvotesCount ?? this.upvotesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isUpvoted: isUpvoted ?? this.isUpvoted,
      isAuthor: isAuthor,
      comments: comments ?? this.comments,
    );
  }
}

class GadgetReview {
  final int id;
  final String deviceName;
  final String author;
  final int rating;
  final bool isDurable;
  final String reviewText;
  final DateTime createdAt;
  final bool isAuthor;

  GadgetReview({
    required this.id,
    required this.deviceName,
    required this.author,
    required this.rating,
    required this.isDurable,
    required this.reviewText,
    required this.createdAt,
    required this.isAuthor,
  });

  factory GadgetReview.fromJson(Map<String, dynamic> json) {
    return GadgetReview(
      id: json['id'] as int,
      deviceName: json['device_name'] as String? ?? '',
      author: json['author'] as String? ?? 'Anonim',
      rating: json['rating'] as int? ?? 5,
      isDurable: json['is_durable'] as bool? ?? true,
      reviewText: json['review_text'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      isAuthor: json['is_author'] as bool? ?? false,
    );
  }
}
