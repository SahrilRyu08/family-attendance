
class AuthUser {
  final String id;
  final String email;
  final String fullName;
  final List<String> roles;
  final String status;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.roles,
    required this.status,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['fullName'] as String,
      roles: List<String>.from(json['roles'] ?? []),
      status: json['status'] as String? ?? 'ACTIVE',
    );
  }
}
