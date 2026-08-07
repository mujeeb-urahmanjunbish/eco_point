class User {
  final String id;
  final String email;
  final String username;
  final String role;
  final int points;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.role,
    required this.points,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      role: json['role'] ?? 'user',
      points: json['points'] ?? 0,
    );
  }
}
