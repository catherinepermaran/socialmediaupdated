class VersePost {
  final String id;
  final String userName;
  final String userHandle;
  final String avatarUrl;
  final String verseReference;
  final String verseContent;
  final String? imageUrl;
  final String? videoUrl;  // Make sure this field exists
  final int likes;
  final int comments;

  VersePost({
    required this.id,
    required this.userName,
    required this.userHandle,
    required this.avatarUrl,
    required this.verseReference,
    required this.verseContent,
    this.imageUrl,
    this.videoUrl,  // Make sure this is included
    this.likes = 0,
    this.comments = 0,
  });
}