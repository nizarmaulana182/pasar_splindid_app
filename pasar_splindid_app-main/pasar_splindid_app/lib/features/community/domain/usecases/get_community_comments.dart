import '../entities/community_comment.dart';
import '../repositories/community_repository.dart';

class GetCommunityComments {
  const GetCommunityComments(this.repository);
  final CommunityRepository repository;

  List<CommunityComment> execute() => repository.getComments();
}
