
import '../constants/api_constants.dart';

class ServiceProviderModel {
  final int id;
  final String name;
  final String imageUrl;
  final String contactNumber;
  final String location;
  final String createdAt;
  final String updatedAt;
  final double lat;
  final double lng;
  ServiceProviderModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.contactNumber,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
    required this.lat,
    required this.lng,
  });

  String get fullImageUrl {
    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }
    if (imageUrl.isEmpty) {
      return 'https://via.placeholder.com/150/E3F2FD/0D47A1?text=No+Image';
    }
    return '${ApiConstants.storageBaseUrl}/$imageUrl';
  }

  factory ServiceProviderModel.fromJson(Map<String, dynamic> json) {
    return ServiceProviderModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'اسم غير متوفر',
      imageUrl: json['image'] ?? '',
      contactNumber: json['contact_number'] ?? 'غير محدد',
      location: json['location'] ?? 'غير محدد',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      lat: double.tryParse(json['lat']?.toString() ?? '0.0') ?? 0.0,
      lng: double.tryParse(json['lng']?.toString() ?? '0.0') ?? 0.0,
    );
  }
}