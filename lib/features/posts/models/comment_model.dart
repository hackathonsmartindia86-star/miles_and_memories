import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String userProfileImage;
  final String comment;
  final DateTime createdAt;
  final int likesCount;
  final bool isLikedByCurrentUser;
  final String? parentCommentId;
  final List<String> replies;

  CommentModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.userProfileImage,
    required this.comment,
    required this.createdAt,
    this.likesCount = 0,
    this.isLikedByCurrentUser = false,
    this.parentCommentId,
    this.replies = const [],
  });

  factory CommentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return CommentModel(
      id: doc.id,
      postId: data['postId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userProfileImage: data['userProfileImage'] ?? '',
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      likesCount: data['likesCount'] ?? 0,
      isLikedByCurrentUser: data['isLikedByCurrentUser'] ?? false,
      parentCommentId: data['parentCommentId'],
      replies: List<String>.from(data['replies'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'postId': postId,
      'userId': userId,
      'userName': userName,
      'userProfileImage': userProfileImage,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'likesCount': likesCount,
      'parentCommentId': parentCommentId,
      'replies': replies,
    };
  }
}
