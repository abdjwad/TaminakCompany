
import '../constants/api_constants.dart';

class ServiceProviderModel {
  final int id;
  final String name;
  final String imageUrl;
  final String contactNumber;
  final String location;
  final String createdAt;
  final String updatedAt;

  ServiceProviderModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.contactNumber,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Getter لتركيب رابط الصورة الكامل وجعله قابلاً للعرض
  String get fullImageUrl {
    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }
    // التحقق إذا كان المسار فارغاً لتجنب الأخطاء
    if (imageUrl.isEmpty) {
      // يمكنك إرجاع رابط لصورة افتراضية هنا إذا أردت
      return 'https://via.placeholder.com/150/E3F2FD/0D47A1?text=No+Image';
    }
    // تركيب الرابط الكامل باستخدام الثابت من ApiConstants
    return '${ApiConstants.storageBaseUrl}/$imageUrl';
  }

  /// Factory constructor لإنشاء نسخة من الموديل من بيانات JSON
  factory ServiceProviderModel.fromJson(Map<String, dynamic> json) {
    return ServiceProviderModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'اسم غير متوفر',
      imageUrl: json['image'] ?? '', // إرجاع سلسلة فارغة إذا كان الحقل null
      contactNumber: json['contact_number'] ?? 'غير محدد',
      location: json['location'] ?? 'غير محدد',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}