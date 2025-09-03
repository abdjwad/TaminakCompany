class OrderModel {
  final int id;
  final String orderNumber;
  final String status;
  final double totalPrice;
  final DateTime createdAt;
  final UserInfo user;
  final PlanInfo plan;

  OrderModel ({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    required this.user,
    required this.plan,
  });

  factory OrderModel .fromJson(Map<String, dynamic> json) {
    return OrderModel (
      id: json['id'] ?? 0,
      orderNumber: json['order_number'] ?? 'N/A',
      status: json['status'] ?? 'unknown',
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      user: UserInfo.fromJson(json['user'] ?? {}),
      plan: PlanInfo.fromJson(json['plan'] ?? {}),
    );
  }
}

class UserInfo {
  final String name;
  final String email;
  UserInfo({required this.name, required this.email});
  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(name: json['name'] ?? 'مستخدم', email: json['email'] ?? 'N/A');
  }
}

class PlanInfo {
  final String title;
  PlanInfo({required this.title});
  factory PlanInfo.fromJson(Map<String, dynamic> json) {
    return PlanInfo(title: json['title'] ?? 'خطة محذوفة');
  }
}