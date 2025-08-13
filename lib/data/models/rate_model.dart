
class UserModel {
  final int id;
  final String name;

  UserModel({required this.id, required this.name});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'مستخدم غير معروف',
    );
  }
}

// الموديل الرئيسي للتقييم
class RateModel {
  final int id;
  final int rateValue; // قيمة التقييم من 1 إلى 5
  final String createdAt;
  final UserModel user; // كائن المستخدم

  RateModel({
    required this.id,
    required this.rateValue,
    required this.createdAt,
    required this.user,
  });

  factory RateModel.fromJson(Map<String, dynamic> json) {
    return RateModel(
      id: json['id'] ?? 0,
      rateValue: (json['rate'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] ?? '',
      // استخدام fromJson الخاص بـ UserModel لتحويل الكائن المتداخل
      user: UserModel.fromJson(json['user'] ?? {}),
    );
  }
}