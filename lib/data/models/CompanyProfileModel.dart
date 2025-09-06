import '../constants/api_constants.dart';

class CompanyProfileModel {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;
  final String address;
  final String licenseNumber;
  final String imageUrl;
  final String bio;
  final String createdAt;
  final double? averageRate;
  final int? userRate;

  CompanyProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.licenseNumber,
    required this.imageUrl,
    required this.bio,
    required this.createdAt,
    this.averageRate,
    this.userRate,
  });

  String get fullImageUrl {
    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }
    if (imageUrl.isEmpty) {
      return '';
    }
    return '${ApiConstants.storageBaseUrl}/$imageUrl';
  }

  // ====================================================
  factory CompanyProfileModel.fromJson(Map<String, dynamic> json) {
    return CompanyProfileModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'اسم الشركة غير متوفر',
      email: json['email'] ?? 'لا يوجد بريد إلكتروني',
      phoneNumber: json['phone_number'] ?? 'لا يوجد رقم هاتف',
      address: json['address'] ?? 'العنوان غير محدد',
      licenseNumber: json['license_number'] ?? 'غير مرخص',
      imageUrl: json['image'] ?? '',
      bio: json['bio'] ?? 'لا يوجد نبذة تعريفية.',
      createdAt: json['created_at'] ?? '',
      averageRate: (json['average_rate'] as num?)?.toDouble(),
      userRate: (json['user_rate'] as num?)?.toInt(),
    );
  }

}