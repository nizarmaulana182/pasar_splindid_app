import '../repositories/community_repository.dart';

class TogglePostLike {
  const TogglePostLike(this.repository);
  final CommunityRepository repository;

  int execute(String postId) => repository.toggleLike(postId);
}
