import 'package:flutter/foundation.dart';

import '../../domain/entities/community_comment.dart';
import '../../domain/entities/community_message.dart';
import '../../domain/entities/community_post.dart';
import '../../domain/usecases/add_comment.dart';
import '../../domain/usecases/add_community_message.dart';
import '../../domain/usecases/get_community_comments.dart';
import '../../domain/usecases/get_group_messages.dart';
import '../../domain/usecases/is_post_liked.dart';
import '../../domain/usecases/toggle_post_like.dart';

class CommunityViewModel extends ChangeNotifier {
  CommunityViewModel({
    required this.getGroupMessages,
    required this.getCommunityComments,
    required this.isPostLiked,
    required this.addMessage,
    required this.addComment,
    required this.toggleLike,
  });

  final GetGroupMessages getGroupMessages;
  final GetCommunityComments getCommunityComments;
  final IsPostLiked isPostLiked;
  final AddCommunityMessage addMessage;
  final AddComment addComment;
  final TogglePostLike toggleLike;
  final List<CommunityPost> _posts = [];

  List<CommunityPost> get posts => List.unmodifiable(_posts);

  void createPost({
    required String author,
    required String category,
    required String content,
    String? photoAsset,
  }) {
    _posts.insert(
      0,
      CommunityPost(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        author: author,
        category: category,
        content: content,
        photoAsset: photoAsset,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  List<CommunityMessage> groupMessages(String group) =>
      getGroupMessages.execute(group);
  List<CommunityComment> get comments => getCommunityComments.execute();
  bool isLiked(String postId) => isPostLiked.execute(postId);

  void sendGroupMessage(String group, String message) {
    addMessage.execute(group, message);
    notifyListeners();
  }

  void sendComment(String comment) {
    addComment.execute(comment);
    notifyListeners();
  }

  void togglePostLike(String postId) {
    toggleLike.execute(postId);
    notifyListeners();
  }
}
