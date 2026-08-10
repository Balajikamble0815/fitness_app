import 'package:flutter/material.dart';

import '../models/notification/notification_model.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  //----------------------------------------------------------
  // Icon
  //----------------------------------------------------------

  IconData _getIcon(String type) {
    switch (type.toLowerCase()) {
      case "workout":
        return Icons.fitness_center;

      case "water":
        return Icons.water_drop;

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
  // Icon Color
  //----------------------------------------------------------

  Color _getColor(String type) {
    switch (type.toLowerCase()) {
      case "workout":
        return Colors.orange;

      case "water":
        return Colors.blue;

      case "steps":
        return Colors.green;

      case "weight":
        return Colors.purple;

      case "goal":
        return Colors.indigo;

      case "streak":
        return Colors.deepOrange;

      case "achievement":
        return Colors.amber;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(notification.type);

    return Card(
      elevation: notification.isRead ? 1 : 3,
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //------------------------------------------------
              // Icon
              //------------------------------------------------

              CircleAvatar(
                backgroundColor: color.withOpacity(.15),
                child: Icon(
                  _getIcon(notification.type),
                  color: color,
                ),
              ),

              const SizedBox(width: 14),

              //------------------------------------------------
              // Text
              //------------------------------------------------

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: TextStyle(
                        fontWeight: notification.isRead
                            ? FontWeight.w500
                            : FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      notification.message,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      notification.timeAgo,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              //------------------------------------------------
              // Unread Dot
              //------------------------------------------------

              if (!notification.isRead)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}