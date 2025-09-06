class User {
  final String id;
  final String name;
  final String email;

  User({required this.id, required this.name, required this.email});

  // دالة لتحويل JSON القادم من الـ API إلى كائن User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? 'مستخدم',
      email: json['email'] ?? '',
    );
  }
}