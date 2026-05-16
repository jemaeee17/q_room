class Profile {
  final String id;
  final String email;
  final String name;
  final String role;

  final String? avatarUrl;

  final String? gradeLevel;
  final String? section;
  final String? parentName;
  final String? parentEmail;
  final String? parentContact;
  final String? address;

  Profile({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.avatarUrl,
    this.gradeLevel,
    this.section,
    this.parentName,
    this.parentEmail,
    this.parentContact,
    this.address,
  });

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'],
      email: map['email'],
      name: map['name'],
      role: map['role'],
      avatarUrl: map['avatar_url'],
      gradeLevel: map['grade_level'],
      section: map['section'],
      parentName: map['parent_name'],
      parentEmail: map['parent_email'],
      parentContact: map['parent_contact'],
      address: map['address'],
    );
  }
}
