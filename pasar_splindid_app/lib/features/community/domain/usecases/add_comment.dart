import '../entities/community_comment.dart';
import '../repositories/community_repository.dart';

class AddComment {
  const AddComment(this.repository);
  final CommunityRepository repository;

  void execute(String comment) {
    final clean = comment.trim();
    if (clean.isNotEmpty) repository.addComment(CommunityComment(clean));
  }
}
