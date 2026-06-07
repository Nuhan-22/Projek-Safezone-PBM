class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String fcmToken;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.fcmToken = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'fcmToken': fcmToken,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] as String? ?? 'user',
      fcmToken: map['fcmToken'] as String? ?? '',
    );
  }
}
