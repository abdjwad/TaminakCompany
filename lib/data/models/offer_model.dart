import 'plan_model.dart'; // تأكد من استيراد مودل الخطة
import '../constants/api_constants.dart';

class OfferModel {
  final int id;
  final int planId;
  final double percent;
  final String description;
  final String imageUrl;
  final PlanModel plan; // <-- يحتوي على كائن الخطة كاملاً

  OfferModel({
    required this.id,
    required this.planId,
    required this.percent,
    required this.description,
    required this.imageUrl,
    required this.plan,
  });

  String get fullImageUrl {
    if (imageUrl.startsWith('http')) return imageUrl;
    return '${ApiConstants.storageBaseUrl}/$imageUrl';
  }

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'] ?? 0,
      planId: int.tryParse(json['plan_id']?.toString() ?? '0') ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] ?? 'لا يوجد وصف',
      imageUrl: json['image'] ?? 'https://via.placeholder.com/150',
      plan: PlanModel.fromJson(json['plan'] ?? {}),
    );
  }
}