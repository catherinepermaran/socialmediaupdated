class Comment {
  final String id;
  final String userName;
  final String userHandle;
  final String avatarUrl;
  final String content;
  final DateTime timestamp;
  int likes; // Changed to non-final
  final List<Comment> replies;
  bool isLiked; // Changed to non-final

  Comment({
    required this.id,
    required this.userName,
    required this.userHandle,
    required this.avatarUrl,
    required this.content,
    required this.timestamp,
    this.likes = 0,
    this.replies = const [],
    this.isLiked = false,
  });
}