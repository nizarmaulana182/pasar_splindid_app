class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.author,
    required this.category,
    required this.content,
    required this.createdAt,
    this.photoAsset,
  });

  final String id;
  final String author;
  final String category;
  final String content;
  final DateTime createdAt;
  final String? photoAsset;
}
