// services/notification_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:foodtracker_firebase/model/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of notifications for current user
  Stream<List<NotificationModel>> getNotificationsStream() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    try {
      return _firestore
          .collection('notifications')
          .where('targetUserId', isEqualTo: currentUser.uid)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .handleError((error) {
            print('Error in notifications stream: $error');
            // Fallback to simple query without ordering
            return _firestore
                .collection('notifications')
                .where('targetUserId', isEqualTo: currentUser.uid)
                .snapshots();
          })
          .map((snapshot) {
            List<NotificationModel> notifications = snapshot.docs
                .map((doc) => NotificationModel.fromJson(doc.data(), doc.id))
                .toList();

            // Ensure sorting even if orderBy fails
            notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
            return notifications;
          });
    } catch (e) {
      print('Error creating notifications stream: $e');
      return getNotificationsSimpleStream();
    }
  }

  // Simple fallback without ordering
  Stream<List<NotificationModel>> getNotificationsSimpleStream() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('notifications')
        .where('targetUserId', isEqualTo: currentUser.uid)
        .snapshots()
        .map((snapshot) {
          List<NotificationModel> notifications = snapshot.docs
              .map((doc) => NotificationModel.fromJson(doc.data(), doc.id))
              .toList();

          // Manual sorting
          notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return notifications;
        });
  }

  // Get all activities stream (alias for main stream)
  Stream<List<NotificationModel>> getAllActivitiesStream() {
    return getNotificationsStream();
  }

  // Start activity monitoring (call this once in your app)
  void startActivityMonitoring() {
    _startLikesMonitoring();
    _startCommentsMonitoring();
  }

  // Monitor likes
  void _startLikesMonitoring() {
    _firestore.collection('posts').snapshots().listen((snapshot) {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return;

      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          _checkForNewLikes(change.doc, currentUser.uid);
        }
      }
    });
  }

  // Monitor comments
  void _startCommentsMonitoring() {
    _firestore.collection('comments').snapshots().listen((snapshot) {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return;

      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          _handleNewComment(change.doc, currentUser.uid);
        }
      }
    });
  }

  // Check for new likes
  Future<void> _checkForNewLikes(
    DocumentSnapshot postDoc,
    String currentUserId,
  ) async {
    try {
      final newData = postDoc.data() as Map<String, dynamic>;
      final postId = postDoc.id;
      final postOwnerId = newData['userId'];

      final currentLikes = newData['likedBy'] as List<dynamic>? ?? [];

      if (currentLikes.isNotEmpty) {
        final recentLikerId = currentLikes.last.toString();

        if (recentLikerId != postOwnerId && recentLikerId != currentUserId) {
          final existing = await _firestore
              .collection('notifications')
              .where('postId', isEqualTo: postId)
              .where('triggerUserId', isEqualTo: recentLikerId)
              .where('type', isEqualTo: 'like')
              .limit(1)
              .get();

          if (existing.docs.isEmpty) {
            await createLikeNotification(
              postId: postId,
              postOwnerId: postOwnerId,
              postOwnerName: newData['userName'] ?? 'User',
            );
          }
        }
      }
    } catch (e) {
      print('Error checking for new likes: $e');
    }
  }

  // Handle new comment
  Future<void> _handleNewComment(
    DocumentSnapshot commentDoc,
    String currentUserId,
  ) async {
    try {
      final commentData = commentDoc.data() as Map<String, dynamic>;
      final postId = commentData['postId'];
      final commenterId = commentData['userId'];

      final postDoc = await _firestore.collection('posts').doc(postId).get();
      if (!postDoc.exists) return;

      final postData = postDoc.data()!;
      final postOwnerId = postData['userId'];

      if (commenterId != postOwnerId && commenterId != currentUserId) {
        await createCommentNotification(
          postId: postId,
          postOwnerId: postOwnerId,
          postOwnerName: postData['userName'] ?? 'User',
        );
      }
    } catch (e) {
      print('Error handling new comment: $e');
    }
  }

  // Create notification for like
  Future<void> createLikeNotification({
    required String postId,
    required String postOwnerId,
    required String postOwnerName,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null || currentUser.uid == postOwnerId) return;

      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();
      final currentUserName = userDoc.data()?['userName'] ?? 'User';
      final profileImage =
          userDoc.data()?['profileImage'] ?? 'images/default_avatar.jpg';

      await _firestore.collection('notifications').add({
        'targetUserId': postOwnerId,
        'triggerUserId': currentUser.uid,
        'triggerUserName': currentUserName,
        'profileImage': profileImage,
        'activity': 'liked your review',
        'postId': postId,
        'type': 'like',
        'timestamp': Timestamp.now(),
        'read': false,
      });
    } catch (e) {
      print('Error creating like notification: $e');
    }
  }

  // Create notification for comment
  Future<void> createCommentNotification({
    required String postId,
    required String postOwnerId,
    required String postOwnerName,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null || currentUser.uid == postOwnerId) return;

      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();
      final currentUserName = userDoc.data()?['userName'] ?? 'User';
      final profileImage =
          userDoc.data()?['profileImage'] ?? 'images/default_avatar.jpg';

      await _firestore.collection('notifications').add({
        'targetUserId': postOwnerId,
        'triggerUserId': currentUser.uid,
        'triggerUserName': currentUserName,
        'profileImage': profileImage,
        'activity': 'commented on your review',
        'postId': postId,
        'type': 'comment',
        'timestamp': Timestamp.now(),
        'read': false,
      });
    } catch (e) {
      print('Error creating comment notification: $e');
    }
  }

  // Create notification for new post
  Future<void> createPostNotification({
    required String postId,
    required String userName,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return;

      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();
      final followers = userDoc.data()?['followers'] as List<dynamic>? ?? [];
      final profileImage =
          userDoc.data()?['profileImage'] ?? 'images/default_avatar.jpg';

      if (followers.isEmpty) return;

      final batch = _firestore.batch();

      for (String followerId in followers.take(10)) {
        final notificationRef = _firestore.collection('notifications').doc();
        batch.set(notificationRef, {
          'targetUserId': followerId,
          'triggerUserId': currentUser.uid,
          'triggerUserName': userName,
          'profileImage': profileImage,
          'activity': 'posted a new review',
          'postId': postId,
          'type': 'new_post',
          'timestamp': Timestamp.now(),
          'read': false,
        });
      }

      await batch.commit();
    } catch (e) {
      print('Error creating post notification: $e');
    }
  }

  // Get activity summary
  Stream<Map<String, int>> getActivitySummary() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value({});

    return _firestore
        .collection('notifications')
        .where('targetUserId', isEqualTo: currentUser.uid)
        .snapshots()
        .map((snapshot) {
          final notifications = snapshot.docs
              .map((doc) => NotificationModel.fromJson(doc.data(), doc.id))
              .toList();

          return {
            'total': notifications.length,
            'unread': notifications.where((n) => !n.read).length,
            'likes': notifications.where((n) => n.type == 'like').length,
            'comments': notifications.where((n) => n.type == 'comment').length,
            'posts': notifications.where((n) => n.type == 'new_post').length,
          };
        });
  }

  // Mark as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'read': true,
        'readAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // Mark all as read
  Future<void> markAllAsRead() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('targetUserId', isEqualTo: currentUser.uid)
          .where('read', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'read': true, 'readAt': Timestamp.now()});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking all notifications as read: $e');
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('targetUserId', isEqualTo: currentUser.uid)
          .get();

      final batch = _firestore.batch();
      int count = 0;

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
        count++;

        if (count % 100 == 0) {
          await batch.commit();
          break;
        }
      }

      if (count % 100 != 0) {
        await batch.commit();
      }
    } catch (e) {
      print('Error clearing all notifications: $e');
    }
  }
}
