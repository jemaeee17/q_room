import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class StudentProfile extends StatefulWidget {
  const StudentProfile({super.key});

  @override
  State<StudentProfile> createState() => _StudentProfileState();
}

class _StudentProfileState extends State<StudentProfile> {
  final supabase = Supabase.instance.client;

  Map<String, dynamic>? profile;
  String? avatarUrl;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final user = supabase.auth.currentUser;

    final data = await supabase
        .from('profiles')
        .select()
        .eq('id', user!.id)
        .single();

    setState(() {
      profile = data;
      avatarUrl = data['avatar_url'];
      isLoading = false;
    });
  }

  Future<void> uploadAvatar() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    final file = File(pickedFile.path);
    final user = supabase.auth.currentUser;

    if (user == null) return;

    final filePath = '${user.id}/avatar.png';

    try {
      await supabase.storage
          .from('avatars')
          .upload(filePath, file, fileOptions: const FileOptions(upsert: true));

      final publicUrl = supabase.storage.from('avatars').getPublicUrl(filePath);

      await supabase
          .from('profiles')
          .update({'avatar_url': publicUrl})
          .eq('id', user.id);

      setState(() {
        avatarUrl = "$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}";
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  "Profile",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 30),

                _buildAvatar(),

                const SizedBox(height: 15),

                Text(
                  profile?['name'] ?? "",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  profile?['email'] ?? "",
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 20),

                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      _buildInfoTile("Grade Level", profile?['grade_level']),
                      _buildInfoTile("Section", profile?['section']),
                      _buildInfoTile("Address", profile?['address']),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      _buildInfoTile("Parent Name", profile?['parent_name']),
                      _buildInfoTile("Parent Email", profile?['parent_email']),
                      _buildInfoTile("Contact", profile?['parent_contact']),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                _buildOptionsCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final hasAvatar =
        avatarUrl != null &&
        avatarUrl!.isNotEmpty &&
        avatarUrl!.startsWith('http');

    return Stack(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: Colors.blue,

          backgroundImage: hasAvatar ? NetworkImage(avatarUrl!) : null,

          child: !hasAvatar
              ? Text(
                  profile?['name'] != null ? profile!['name'][0] : "?",
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                )
              : null,
        ),

        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: uploadAvatar,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          _buildTile("Edit Profile", () {}),
          const Divider(height: 1),
          _buildTile("Theme", () {}),
          const Divider(height: 1),
          _buildTile("Privacy Policy", () {}),
          const Divider(height: 1),
          _buildTile("Logout", () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text("Logout"),
                content: const Text("Are you sure you want to logout?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("Cancel"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text("Logout"),
                  ),
                ],
              ),
            );

            if (confirm == true) {
              await supabase.auth.signOut();
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            }
          }),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String title, dynamic value) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value?.toString() ?? 'N/A'),
    );
  }

  Widget _buildTile(String title, VoidCallback onTap) {
    return ListTile(
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
