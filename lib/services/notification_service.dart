// services/notification_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:foodtracker_firebase/model/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Start monitoring user activities (example: new likes/comments)
  void startActivityMonitoring() {
    // In a real system, you could subscribe to Firestore events here
    print("Activity monitoring started...");
  }

  /// Stream of all activities (notifications)
  Stream<List<NotificationModel>> getAllActivitiesStream() {
    try {
      return _firestore
          .collection('notifications')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => NotificationModel.fromDocument(doc))
                .toList(),
          );
    } catch (e) {
      print('Error in getAllActivitiesStream: $e');
      rethrow;
    }
  }

  /// Fallback: simple stream (used when query fails)
  Stream<List<NotificationModel>> getNotificationsSimpleStream() {
    return _firestore
        .collection('notifications')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromDocument(doc))
              .toList(),
        );
  }

  /// Mark a specific notification as read
  Future<void> markAsRead(String id) async {
    await _firestore.collection('notifications').doc(id).update({'read': true});
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final batch = _firestore.batch();
    final query = await _firestore.collection('notifications').get();

    for (var doc in query.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  /// Delete a specific notification
  Future<void> deleteNotification(String id) async {
    await _firestore.collection('notifications').doc(id).delete();
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    final query = await _firestore.collection('notifications').get();
    for (var doc in query.docs) {
      await doc.reference.delete();
    }
  }

  /// Get counts for summary display
  Stream<Map<String, int>> getActivitySummary() {
    return _firestore.collection('notifications').snapshots().map((snapshot) {
      int total = snapshot.docs.length;
      int unread = snapshot.docs.where((doc) => !(doc['read'] ?? false)).length;
      int likes = snapshot.docs.where((doc) => doc['type'] == 'like').length;
      int comments = snapshot.docs
          .where((doc) => doc['type'] == 'comment')
          .length;

      return {
        'total': total,
        'unread': unread,
        'likes': likes,
        'comments': comments,
      };
    });
  }
}
