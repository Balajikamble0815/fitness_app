import 'package:flutter/material.dart';

import '../../models/notification/notification_model.dart';
import '../../services/notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState
    extends State<NotificationScreen> {
  final NotificationService _service = NotificationService();

  bool isLoading = true;

  List<NotificationModel> notifications = [];

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  //----------------------------------------------------------
  // Load Notifications
  //----------------------------------------------------------

  Future<void> loadNotifications() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final result = await _service.getNotifications();

      if (mounted) {
        setState(() {
          notifications = result;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  //----------------------------------------------------------
  // Mark Read
  //----------------------------------------------------------

  Future<void> markAsRead(
      NotificationModel notification) async {
    if (notification.isRead) return;

    final success =
        await _service.markAsRead(notification.id);

    if (!mounted) return;

    if (success) {
      setState(() {
        notifications = notifications.map((e) {
          if (e.id == notification.id) {
            return e.copyWith(isRead: true);
          }
          return e;
        }).toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Failed to mark notification as read")),
      );
    }
  }

  //----------------------------------------------------------
  // Delete
  //----------------------------------------------------------

  Future<bool> deleteNotification(
      NotificationModel notification) async {
    final success =
        await _service.deleteNotification(notification.id);

    if (!mounted) return success;

    if (success) {
      setState(() {
        notifications.removeWhere(
            (e) => e?.id == notification.id);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Failed to delete notification")),
      );
    }

    return success;
  }

  //----------------------------------------------------------
  // Mark All Read
  //----------------------------------------------------------

  Future<void> markAllRead() async {
    final success = await _service.markAllAsRead();

    if (!mounted) return;

    if (success) {
      setState(() {
        notifications = notifications.map((e) {
          return e.copyWith(isRead: true);
        }).toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Failed to mark all as read")),
      );
    }
  }

  //----------------------------------------------------------
  // Icon
  //----------------------------------------------------------

  IconData getIcon(String type) {
    switch (type.toLowerCase()) {
      case "water":
        return Icons.water_drop;

      case "workout":
        return Icons.fitness_center;

      case "steps":
        return Icons.directions_walk;

      case "weight":
        return Icons.monitor_weight;

      case "goal":
        return Icons.flag;

      case "streak":
        return Icons.local_fire_department;

      case "achievement":
        return Icons.emoji_events;

      default:
        return Icons.notifications;
    }
  }

  //----------------------------------------------------------
  // UI
  //----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: markAllRead,
              child: const Text(
                "Read All",
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : notifications.isEmpty
              ? RefreshIndicator(
                  onRefresh: loadNotifications,
                  child: ListView(
                    children: const [
                      SizedBox(height: 180),
                      Icon(
                        Icons.notifications_none,
                        size: 80,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 20),
                      Center(
                        child: Text(
                          "No Notifications",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadNotifications,
                  child: ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final item =
                          notifications[index];

                      return Dismissible(
                        key: ValueKey(item.id),
                        background: Container(
                          color: Colors.red,
                          alignment:
                              Alignment.centerRight,
                          padding:
                              const EdgeInsets.only(
                                  right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        direction:
                            DismissDirection.endToStart,
                        confirmDismiss: (_) =>
                            deleteNotification(item),
                        child: ListTile(
                          onTap: () =>
                              markAsRead(item),
                          leading: CircleAvatar(
                            child:
                                Icon(getIcon(item.type)),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: item.isRead
                                  ? FontWeight.normal
                                  : FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(item.message),
                              const SizedBox(height: 4),
                              Text(
                                item.timeAgo,
                                style:
                                    const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          trailing: item.isRead
                              ? null
                              : const Icon(
                                  Icons.circle,
                                  color: Colors.blue,
                                  size: 12,
                                ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}