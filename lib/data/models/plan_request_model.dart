class PlanRequestModel {
  final int id;
  final int userId;
  final int planId;
  final Map<String, dynamic> submittedForm;
  final String status;
  final DateTime createdAt;
  final User user;
  final Plan plan;

  PlanRequestModel({
    required this.id,
    required this.userId,
    required this.planId,
    required this.submittedForm,
    required this.status,
    required this.createdAt,
    required this.user,
    required this.plan,
  });

  factory PlanRequestModel.fromJson(Map<String, dynamic> json) {
    return PlanRequestModel(
      id: json['id'],
      userId: json['user_id'],
      planId: json['plan_id'],
      submittedForm: json['submitted_form'] as Map<String, dynamic>? ?? {},
      status: json['status'] ?? 'unknown',
      createdAt: DateTime.parse(json['created_at']),
      user: User.fromJson(json['user']),
      plan: Plan.fromJson(json['plan']),
    );
  }
}

class User {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;

  User({required this.id, required this.name, required this.email, required this.phoneNumber});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'] ?? 'N/A',
      email: json['email'] ?? 'N/A',
      phoneNumber: json['phone_number'] ?? 'N/A',
    );
  }
}

class Plan {
  final int id;
  final String title;
  final double price;

  Plan({required this.id, required this.title, required this.price});

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'],
      title: json['title'] ?? 'N/A',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}