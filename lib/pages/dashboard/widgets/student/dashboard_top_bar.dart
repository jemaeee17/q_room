import 'package:flutter/material.dart';

class DashboardTopBar extends StatelessWidget {
  final String? studentName;
  final String? subtitle;
  final String? avatarUrl;
  final VoidCallback? onNotificationTap;

  const DashboardTopBar({
    super.key,
    this.studentName,
    this.subtitle = 'Ready to learn something new today?',
    this.avatarUrl,
    this.onNotificationTap,
  });

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final name = (studentName == null || studentName!.isEmpty)
        ? 'Student'
        : studentName!;

    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $name',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                subtitle ?? '',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: onNotificationTap,
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.blue,
              backgroundImage: hasAvatar ? NetworkImage(avatarUrl!) : null,
              child: !hasAvatar
                  ? Text(
                      _getInitials(name),
                      style: const TextStyle(color: Colors.white),
                    )
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
