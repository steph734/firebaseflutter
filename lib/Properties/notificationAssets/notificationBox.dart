import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NotificationBox extends StatelessWidget {
  final String profileImage;
  final String username;
  final String activity;
  final String timestamp;
  final String numseq;
  final bool isRead;
  final String? notificationType;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final bool showDeleteButton;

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
    this.onDismiss,
    this.showDeleteButton = false,
  });

  IconData _getNotificationIcon() {
    switch (notificationType?.toLowerCase()) {
      case 'like':
      case 'liked':
        return Icons.favorite;
      case 'comment':
      case 'commented':
        return Icons.comment;
      case 'follow':
      case 'followed':
        return Icons.person_add;
      case 'post':
      case 'new_post':
        return Icons.post_add;
      case 'mention':
        return Icons.alternate_email;
      case 'share':
        return Icons.share;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor() {
    switch (notificationType?.toLowerCase()) {
      case 'like':
      case 'liked':
        return Colors.red;
      case 'comment':
      case 'commented':
        return Colors.blue;
      case 'follow':
      case 'followed':
        return Colors.green;
      case 'post':
      case 'new_post':
        return Colors.orange;
      case 'mention':
        return Colors.purple;
      case 'share':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getNotificationPrefix() {
    switch (notificationType?.toLowerCase()) {
      case 'like':
      case 'liked':
        return '❤️ ';
      case 'comment':
      case 'commented':
        return '💬 ';
      case 'follow':
      case 'followed':
        return '👤 ';
      case 'post':
      case 'new_post':
        return '📝 ';
      case 'mention':
        return '📍 ';
      case 'share':
        return '🔄 ';
      default:
        return '🔔 ';
    }
  }

  Widget _buildProfileImage() {
    // Check if profileImage is a network URL or local asset
    if (profileImage.startsWith('http') || profileImage.startsWith('https')) {
      return CachedNetworkImage(
        imageUrl: profileImage,
        imageBuilder: (context, imageProvider) =>
            CircleAvatar(radius: 20, backgroundImage: imageProvider),
        placeholder: (context, url) => CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey[300],
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
        errorWidget: (context, url, error) => CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey[300],
          child: Icon(Icons.person, color: Colors.grey[600]),
        ),
      );
    } else {
      // Local asset image
      return CircleAvatar(
        radius: 20,
        backgroundImage: AssetImage(profileImage),
        backgroundColor: Colors.grey[300],
        child: profileImage.isEmpty
            ? Icon(Icons.person, color: Colors.grey[600])
            : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: isRead ? const Color(0xff2f4a5d) : const Color(0xff3a556e),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Notification Icon with Sequence Number
                Stack(
                  children: [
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
                    if (numseq.isNotEmpty)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.amber,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            numseq,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(width: 12),

                // Profile Image
                _buildProfileImage(),

                const SizedBox(width: 12),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Username with notification type
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              username,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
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

                      const SizedBox(height: 4),

                      // Activity text with emoji prefix
                      Text(
                        '${_getNotificationPrefix()}$activity',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 4),

                      // Timestamp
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

                // Delete button (optional)
                if (showDeleteButton && onDismiss != null)
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white54,
                      size: 18,
                    ),
                    onPressed: onDismiss,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
