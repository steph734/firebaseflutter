import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String targetUserId;
  final String triggerUserId;
  final String triggerUserName;
  final String profileImage;
  final String activity;
  final String postId;
  final String type;
  final Timestamp timestamp;
  final bool read;

  NotificationModel({
    required this.id,
    required this.targetUserId,
    required this.triggerUserId,
    required this.triggerUserName,
    required this.profileImage,
    required this.activity,
    required this.postId,
    required this.type,
    required this.timestamp,
    required this.read,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json, String id) {
    return NotificationModel(
      id: id,
      targetUserId: json['targetUserId'] ?? '',
      triggerUserId: json['triggerUserId'] ?? '',
      triggerUserName: json['triggerUserName'] ?? '',
      profileImage: json['profileImage'] ?? 'images/default_avatar.jpg',
      activity: json['activity'] ?? '',
      postId: json['postId'] ?? '',
      type: json['type'] ?? '',
      timestamp: json['timestamp'] ?? Timestamp.now(),
      read: json['read'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'targetUserId': targetUserId,
      'triggerUserId': triggerUserId,
      'triggerUserName': triggerUserName,
      'profileImage': profileImage,
      'activity': activity,
      'postId': postId,
      'type': type,
      'timestamp': timestamp,
      'read': read,
    };
  }
}
