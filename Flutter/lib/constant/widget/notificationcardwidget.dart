import 'package:flutter/material.dart';
import '../../../model/notification_response.dart';

class NotificationCard extends StatelessWidget {

  final NotificationResponse notification;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Container(
              width: 50,
              height: 50,

              decoration: BoxDecoration(
                color: notification.isRead
                    ? Colors.grey.shade200
                    : Colors.green.shade100,

                shape: BoxShape.circle,
              ),

              child: Icon(
                Icons.calendar_month,
                color: notification.isRead
                    ? Colors.grey
                    : Colors.green,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    notification.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    notification.message,
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            Text(
              "${notification.date.hour}:${notification.date.minute}",
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            )
          ],
        ),
      ),
    );
  }
}