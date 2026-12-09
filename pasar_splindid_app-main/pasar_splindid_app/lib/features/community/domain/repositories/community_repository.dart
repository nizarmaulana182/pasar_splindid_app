import '../entities/community_comment.dart';
import '../entities/community_message.dart';

abstract interface class CommunityRepository {
  List<CommunityMessage> getGroupMessages(String group);
  void addGroupMessage(String group, CommunityMessage message);
  List<CommunityComment> getComments();
  void addComment(CommunityComment comment);
  int toggleLike(String postId);
  bool isLiked(String postId);
}
