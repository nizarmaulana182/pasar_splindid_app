import '../entities/community_message.dart';
import '../repositories/community_repository.dart';

class AddCommunityMessage {
  const AddCommunityMessage(this.repository);
  final CommunityRepository repository;

  void execute(String group, String message) {
    final clean = message.trim();
    if (clean.isEmpty) return;
    repository.addGroupMessage(group, CommunityMessage(clean));
  }
}
