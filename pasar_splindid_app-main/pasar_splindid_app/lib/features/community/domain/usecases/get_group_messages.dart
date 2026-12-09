import '../entities/community_message.dart';
import '../repositories/community_repository.dart';

class GetGroupMessages {
  const GetGroupMessages(this.repository);
  final CommunityRepository repository;

  List<CommunityMessage> execute(String group) =>
      repository.getGroupMessages(group);
}
