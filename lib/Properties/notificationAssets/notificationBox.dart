// Properties/notificationAssets/notificationBox.dart
import 'package:flutter/material.dart';

class NotificationBox extends StatelessWidget {
  final String profileImage;
  final String username;
  final String activity;
  final String timestamp;
  final String numseq;
  final bool isRead;
  final String? notificationType;
  final VoidCallback? onTap;

  const NotificationBox({
    super.key,
    required this.profileImage,
    required this.username,
    required this.activity,
    required this.timestamp,
    required this.numseq,
    this.isRead = false,
    this.notificationType,
    this.onTap,
  });

  IconData _getNotificationIcon() {
    switch (notificationType) {
      case 'like':
        return Icons.favorite;
      case 'comment':
        return Icons.comment;
      case 'new_post':
        return Icons.post_add;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor() {
    switch (notificationType) {
      case 'like':
        return Colors.red;
      case 'comment':
        return Colors.blue;
      case 'new_post':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isRead ? const Color(0xff2f4a5d) : const Color(0xff3a556e),
          borderRadius: BorderRadius.circular(12),
          border: isRead
              ? null
              : Border.all(color: _getNotificationColor().withOpacity(0.3)),
        ),
        child: Row(
          children: [
            // Notification Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getNotificationColor().withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getNotificationIcon(),
                color: _getNotificationColor(),
                size: 20,
              ),
            ),

            const SizedBox(width: 12),

            // Profile Image
            CircleAvatar(radius: 20, backgroundImage: AssetImage(profileImage)),

            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timestamp,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Read Status Indicator
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _getNotificationColor(),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
