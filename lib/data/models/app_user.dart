/// The logged-in user.
class AppUser {
  final String id; // Firebase "localId"
  final String name;
  final String email;

  const AppUser({required this.id, required this.name, required this.email});

  /// The juice bar owner's email. Only this user can add new juices.
  static const String adminEmail = 'admin@freshy.com';

  /// true when this user is the admin (owner).
  bool get isAdmin => email.toLowerCase() == adminEmail;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email};
}
