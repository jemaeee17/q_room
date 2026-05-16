import 'package:flutter/material.dart';
import 'package:q_room/core/constants/app_colors.dart';

class TeacherTopBar extends StatelessWidget {
  final String? teacherName;
  final String? subtitle;
  final String? avatarUrl;
  final VoidCallback? onNotificationTap;

  const TeacherTopBar({
    super.key,
    this.teacherName,
    this.subtitle = 'Manage your classroom easily',
    this.avatarUrl,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = teacherName ?? 'Teacher';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $name',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
              ),
              Text(subtitle ?? '', style: TextStyle(color: AppColors.primaryText)),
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
              radius: 20,

              backgroundImage:
              avatarUrl != null &&
                  avatarUrl!.isNotEmpty &&
                  avatarUrl!.startsWith('http')
                  ? NetworkImage(avatarUrl!)
                  : null,

              child:
              avatarUrl == null ||
                  avatarUrl!.isEmpty ||
                  !avatarUrl!.startsWith('http')
                  ? const Icon(Icons.person)
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
