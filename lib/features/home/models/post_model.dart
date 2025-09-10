import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String userId;
  final String userName;
  final String userProfileImage;
  final String imageUrl;
  final String caption;
  final List<String> hashtags;
  final String? location;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final bool isLikedByCurrentUser;
  final Map<String, dynamic>? aiAnalysis;

  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userProfileImage,
    required this.imageUrl,
    required this.caption,
    required this.hashtags,
    this.location,
    required this.createdAt,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLikedByCurrentUser = false,
    this.aiAnalysis,
  });

  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return PostModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userProfileImage: data['userProfileImage'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      caption: data['caption'] ?? '',
      hashtags: List<String>.from(data['hashtags'] ?? []),
      location: data['location'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      likesCount: data['likesCount'] ?? 0,
      commentsCount: data['commentsCount'] ?? 0,
      isLikedByCurrentUser: data['isLikedByCurrentUser'] ?? false,
      aiAnalysis: data['aiAnalysis'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userProfileImage': userProfileImage,
      'imageUrl': imageUrl,
      'caption': caption,
      'hashtags': hashtags,
      'location': location,
      'createdAt': Timestamp.fromDate(createdAt),
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'aiAnalysis': aiAnalysis,
    };
  }

  PostModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userProfileImage,
    String? imageUrl,
    String? caption,
    List<String>? hashtags,
    String? location,
    DateTime? createdAt,
    int? likesCount,
    int? commentsCount,
    bool? isLikedByCurrentUser,
    Map<String, dynamic>? aiAnalysis,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      imageUrl: imageUrl ?? this.imageUrl,
      caption: caption ?? this.caption,
      hashtags: hashtags ?? this.hashtags,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLikedByCurrentUser: isLikedByCurrentUser ?? this.isLikedByCurrentUser,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
    );
  }
}
