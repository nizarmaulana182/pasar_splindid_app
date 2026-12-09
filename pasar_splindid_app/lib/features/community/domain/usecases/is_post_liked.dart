import '../repositories/community_repository.dart';

class IsPostLiked {
  const IsPostLiked(this.repository);
  final CommunityRepository repository;

  bool execute(String postId) => repository.isLiked(postId);
}
