import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/home/models/post_model.dart';
import '../../features/profile/models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Posts Collection
  Stream<List<PostModel>> getPostsStream({int limit = 20}) {
    return _db
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromFirestore(doc))
            .toList());
  }

  Future<void> createPost(Map<String, dynamic> postData) async {
    try {
      await _db.collection('posts').add(postData);
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  Future<void> toggleLike(String postId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final postRef = _db.collection('posts').doc(postId);
    final likeRef = postRef.collection('likes').doc(currentUser.uid);

    try {
      await _db.runTransaction((transaction) async {
        final likeDoc = await transaction.get(likeRef);
        final postDoc = await transaction.get(postRef);

        if (!postDoc.exists) return;

        final currentLikes = postDoc.data()?['likesCount'] ?? 0;

        if (likeDoc.exists) {
          // Unlike
          transaction.delete(likeRef);
          transaction.update(postRef, {
            'likesCount': currentLikes - 1,
          });
        } else {
          // Like
          transaction.set(likeRef, {
            'userId': currentUser.uid,
            'userName': currentUser.displayName ?? 'Anonymous',
            'createdAt': DateTime.now(),
          });
          transaction.update(postRef, {
            'likesCount': currentLikes + 1,
          });
        }
      });
    } catch (e) {
      throw Exception('Failed to toggle like: $e');
    }
  }

  Stream<List<PostModel>> getUserPosts(String userId) {
    return _db
        .collection('posts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromFirestore(doc))
            .toList());
  }

  Future<List<PostModel>> searchPosts(String query) async {
    try {
      // Search by hashtags
      final hashtagResults = await _db
          .collection('posts')
          .where('hashtags', arrayContains: query)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      // Search by location
      final locationResults = await _db
          .collection('posts')
          .where('location', isGreaterThanOrEqualTo: query)
          .where('location', isLessThanOrEqualTo: query + '\uf8ff')
          .orderBy('location')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      final Set<String> addedIds = {};
      final List<PostModel> allResults = [];

      // Add hashtag results
      for (final doc in hashtagResults.docs) {
        if (!addedIds.contains(doc.id)) {
          allResults.add(PostModel.fromFirestore(doc));
          addedIds.add(doc.id);
        }
      }

      // Add location results
      for (final doc in locationResults.docs) {
        if (!addedIds.contains(doc.id)) {
          allResults.add(PostModel.fromFirestore(doc));
          addedIds.add(doc.id);
        }
      }

      // Sort by creation date
      allResults.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return allResults;
    } catch (e) {
      throw Exception('Failed to search posts: $e');
    }
  }

  // User Management
  Future<void> createOrUpdateUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).set(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to create/update user: $e');
    }
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  // Comments
  Future<void> addComment(String postId, String comment) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final batch = _db.batch();
    final postRef = _db.collection('posts').doc(postId);
    final commentRef = postRef.collection('comments').doc();

    try {
      batch.set(commentRef, {
        'userId': currentUser.uid,
        'userName': currentUser.displayName ?? 'Anonymous',
        'userProfileImage': currentUser.photoURL ?? '',
        'comment': comment,
        'createdAt': DateTime.now(),
      });

      batch.update(postRef, {
        'commentsCount': FieldValue.increment(1),
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  Stream<QuerySnapshot> getComments(String postId) {
    return _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Stories
  Future<void> createStory(Map<String, dynamic> storyData) async {
    try {
      await _db.collection('stories').add(storyData);
    } catch (e) {
      throw Exception('Failed to create story: $e');
    }
  }

  Stream<QuerySnapshot> getStoriesStream() {
    final twentyFourHoursAgo = DateTime.now().subtract(const Duration(hours: 24));
    
    return _db
        .collection('stories')
        .where('createdAt', isGreaterThan: Timestamp.fromDate(twentyFourHoursAgo))
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
