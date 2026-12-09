import '../../domain/entities/community_comment.dart';
import '../../domain/entities/community_message.dart';
import '../../domain/repositories/community_repository.dart';

class InMemoryCommunityRepository implements CommunityRepository {
  final Map<String, List<CommunityMessage>> _groupMessages = {};
  final List<CommunityComment> _comments = [
    CommunityComment(
      'Gunakan filter biologis dan jangan terlalu sering memberi pakan.',
    ),
    CommunityComment(
      'Tanamannya bagus! Bisa coba ganti air 20% setiap minggu.',
    ),
  ];
  final Map<String, int> _likes = {};
  final Set<String> _likedPosts = {};

  @override
  List<CommunityMessage> getGroupMessages(String group) => List.unmodifiable(
    _groupMessages[group] ??
        const [
          CommunityMessage(
            'Selamat datang! Kenalan dulu, ceritakan hobi dan pengalamanmu.',
          ),
          CommunityMessage(
            'Ada rekomendasi toko pakan dan perlengkapan yang bagus di sekitar Malang?',
          ),
        ],
  );

  @override
  void addGroupMessage(String group, CommunityMessage message) => _groupMessages
      .putIfAbsent(group, () => [...getGroupMessages(group)])
      .add(message);

  @override
  List<CommunityComment> getComments() => List.unmodifiable(_comments);

  @override
  void addComment(CommunityComment comment) => _comments.add(comment);

  @override
  int toggleLike(String postId) {
    if (_likedPosts.remove(postId)) {
      return _likes.update(postId, (count) => count - 1, ifAbsent: () => 0);
    }
    _likedPosts.add(postId);
    return _likes.update(postId, (count) => count + 1, ifAbsent: () => 1);
  }

  @override
  bool isLiked(String postId) => _likedPosts.contains(postId);
}
