import 'package:flutter/foundation.dart';

import 'dart:async';

import '../../../../core/data/firestore_public_data.dart';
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
    required FirestorePublicData publicData,
    required this.getGroupMessages,
    required this.getCommunityComments,
    required this.isPostLiked,
    required this.addMessage,
    required this.addComment,
    required this.toggleLike,
  }) {
    _adminPostsSubscription = publicData
        .watchCollection('community_posts')
        .listen(
          (records) {
            _adminPosts = records
                .where((record) => isPubliclyActive(record.data))
                .map((record) {
                  final dateValue = record.data['createdAt'];
                  final parsedDate = dateValue is String
                      ? DateTime.tryParse(dateValue)
                      : null;
                  return CommunityPost(
                    id: record.id,
                    title: _text(record.data['title'], fallback: ''),
                    author: _text(
                      record.data['author'],
                      fallback: 'Admin Pasar Splendid',
                    ),
                    category: _text(
                      record.data['category'],
                      fallback: 'Komunitas',
                    ),
                    content: _text(record.data['content'], fallback: ''),
                    createdAt: parsedDate ?? DateTime.now(),
                    photoAsset:
                        _text(record.data['imageUrl'], fallback: '').isEmpty
                        ? null
                        : _text(record.data['imageUrl'], fallback: ''),
                  );
                })
                .toList();
            notifyListeners();
          },
          onError: (Object error) {
            streamError = error.toString();
            notifyListeners();
          },
        );
  }

  final GetGroupMessages getGroupMessages;
  final GetCommunityComments getCommunityComments;
  final IsPostLiked isPostLiked;
  final AddCommunityMessage addMessage;
  final AddComment addComment;
  final TogglePostLike toggleLike;
  final List<CommunityPost> _localPosts = [];
  List<CommunityPost> _adminPosts = [];
  late final StreamSubscription<List<FirestorePublicRecord>>
  _adminPostsSubscription;
  String? streamError;

  List<CommunityPost> get posts {
    final combined = [..._localPosts, ..._adminPosts]
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
    return List.unmodifiable(combined);
  }

  void createPost({
    required String author,
    required String category,
    required String content,
    String? photoAsset,
  }) {
    _localPosts.insert(
      0,
      CommunityPost(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        author: author,
        category: category,
        content: content,
        title: '',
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

  String _text(Object? value, {required String fallback}) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;

  @override
  void dispose() {
    unawaited(_adminPostsSubscription.cancel());
    super.dispose();
  }
}
