import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:q_room/core/constants/app_colors.dart';

class AttendanceDayScreen extends StatelessWidget {
  final String date;
  final List<Map<String, dynamic>> records;

  const AttendanceDayScreen({
    super.key,
    required this.date,
    required this.records,
  });

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(date),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),

        itemCount: records.length,

        itemBuilder: (context, index) {
          final item = records[index];

          final profile = item['profiles'];

          final scannedAt = DateTime.parse(item['scanned_at']);

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue,

                backgroundImage:
                profile['avatar_url'] != null &&
                    profile['avatar_url'].toString().isNotEmpty
                    ? NetworkImage(profile['avatar_url'])
                    : null,

                child:
                profile['avatar_url'] == null ||
                    profile['avatar_url'].toString().isEmpty
                    ? Text(
                  _getInitials(profile['name']),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
                    : null,
              ),

              title: Text(profile['name']),

              subtitle: Text(DateFormat('hh:mm a').format(scannedAt)),

              trailing: Text(
                item['status'],

                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
