// model/notification_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String triggerUserName;
  final String profileImage;
  final String activity;
  final String type;
  final String postId;
  final bool read;
  final Timestamp timestamp;

  NotificationModel({
    required this.id,
    required this.triggerUserName,
    required this.profileImage,
    required this.activity,
    required this.type,
    required this.postId,
    required this.read,
    required this.timestamp,
  });

  factory NotificationModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      triggerUserName: data['triggerUserName'] ?? 'Unknown',
      profileImage: data['profileImage'] ?? '',
      activity: data['activity'] ?? '',
      type: data['type'] ?? '',
      postId: data['postId'] ?? '',
      read: data['read'] ?? false,
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'triggerUserName': triggerUserName,
      'profileImage': profileImage,
      'activity': activity,
      'type': type,
      'postId': postId,
      'read': read,
      'timestamp': timestamp,
    };
  }
}
