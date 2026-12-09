class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.author,
    required this.category,
    required this.content,
    required this.createdAt,
    this.title = '',
    this.photoAsset,
  });

  final String id;
  final String author;
  final String category;
  final String content;
  final DateTime createdAt;
  final String title;
  final String? photoAsset;
}
