// pages/NavNotificationsPage.dart
import 'package:flutter/material.dart';
import 'package:foodtracker_firebase/Properties/notificationAssets/notificationBox.dart';
import 'package:foodtracker_firebase/Properties/notificationAssets/notification_service.dart';
import 'package:foodtracker_firebase/model/notification_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NavNotificationsPage extends StatefulWidget {
  const NavNotificationsPage({super.key});

  @override
  State<NavNotificationsPage> createState() => _NavNotificationsPageState();
}

class _NavNotificationsPageState extends State<NavNotificationsPage> {
  String sortOrder = "Newest";
  final NotificationService _notificationService = NotificationService();
  bool _useSimpleQuery = false;

  @override
  void initState() {
    super.initState();
    // Start monitoring trending activities
    _notificationService.startActivityMonitoring();
  }

  String _getTimeAgo(Timestamp timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp.toDate());

    if (difference.inDays > 0) {
      return "${difference.inDays}d ago";
    } else if (difference.inHours > 0) {
      return "${difference.inHours}h ago";
    } else if (difference.inMinutes > 0) {
      return "${difference.inMinutes}m ago";
    } else {
      return "Just now";
    }
  }

  void _navigateToPost(BuildContext context, String postId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Navigating to post: $postId'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Stream<List<NotificationModel>> _getNotificationsStream() {
    if (_useSimpleQuery) {
      return _notificationService.getNotificationsSimpleStream();
    } else {
      return _notificationService.getAllActivitiesStream();
    }
  }

  Widget _buildActivitySummary() {
    return StreamBuilder<Map<String, int>>(
      stream: _notificationService.getActivitySummary(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox();
        }

        final summary = snapshot.data!;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xff2f4a5d),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem('Total', summary['total'] ?? 0),
              _buildSummaryItem(
                'Unread',
                summary['unread'] ?? 0,
                isHighlighted: true,
              ),
              _buildSummaryItem('Likes', summary['likes'] ?? 0),
              _buildSummaryItem('Comments', summary['comments'] ?? 0),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem(
    String title,
    int count, {
    bool isHighlighted = false,
  }) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            color: isHighlighted ? Colors.amber : Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            color: isHighlighted ? Colors.amber : Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff213448),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        toolbarHeight: 100,
        backgroundColor: const Color(0xff213448),
        title: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Text(
            "Notifications",
            style: TextStyle(
              fontFamily: 'Montserrat',
              color: Colors.white,
              fontSize: 30,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Activity Summary
          _buildActivitySummary(),

          // Controls Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              children: [
                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _notificationService.markAllAsRead();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff2f4a5d),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.mark_email_read, size: 18),
                        label: const Text('Mark All Read'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _showClearAllDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.withOpacity(0.8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: const Text('Clear All'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Sort and Query Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Sort Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xff2f4a5d),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        dropdownColor: const Color(0xff2f4a5d),
                        value: sortOrder,
                        style: const TextStyle(color: Colors.white),
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(
                            value: "Newest",
                            child: Text("Newest First"),
                          ),
                          DropdownMenuItem(
                            value: "Oldest",
                            child: Text("Oldest First"),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              sortOrder = value;
                            });
                          }
                        },
                      ),
                    ),

                    // Query Mode Toggle
                    if (!_useSimpleQuery)
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _useSimpleQuery = true;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Using simple query mode'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Fix Query Issues'),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Notifications List
          Expanded(
            child: StreamBuilder<List<NotificationModel>>(
              stream: _getNotificationsStream(),
              builder: (context, snapshot) {
                // Handle connection state
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                // Handle errors
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Error loading activities',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _useSimpleQuery = true;
                            });
                          },
                          child: const Text('Use Simple Query'),
                        ),
                      ],
                    ),
                  );
                }

                // Handle no data
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_none,
                          color: Colors.white54,
                          size: 64,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No activities yet',
                          style: TextStyle(color: Colors.white54, fontSize: 18),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Interact with posts to see activities here',
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                List<NotificationModel> notifications = snapshot.data!;

                // Apply sorting
                if (sortOrder == "Oldest") {
                  notifications.sort(
                    (a, b) => a.timestamp.compareTo(b.timestamp),
                  );
                } else {
                  notifications.sort(
                    (a, b) => b.timestamp.compareTo(a.timestamp),
                  );
                }

                return ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return _buildNotificationItem(notification, index);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification, int index) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        // Delete the notification when dismissed
        _notificationService.deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification deleted'),
            backgroundColor: Colors.red,
          ),
        );
      },
      child: NotificationBox(
        profileImage: notification.profileImage,
        username: notification.triggerUserName,
        activity: notification.activity,
        timestamp: _getTimeAgo(notification.timestamp),
        numseq: (index + 1).toString(),
        isRead: notification.read,
        notificationType: notification.type,
        onTap: () {
          _notificationService.markAsRead(notification.id);
          _navigateToPost(context, notification.postId);
        },
      ),
    );
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Notifications'),
        content: const Text(
          'Are you sure you want to clear all notifications? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _notificationService.clearAllNotifications();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications cleared'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
