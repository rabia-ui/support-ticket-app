/// Represents a row in the "profiles" table.
/// This mirrors a Supabase auth user, plus our custom "role" field.
class Profile {
  final String id;
  final String email;
  final String? fullName;
  final String role; // 'user' | 'admin'
  final DateTime createdAt;

  const Profile({
    required this.id,
    required this.email,
    this.fullName,
    required this.role,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      role: json['role'] as String? ?? 'user',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
