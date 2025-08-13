import 'dart:io';

class CreatePlanRequestModel {
  final String title;
  final String description;
  final double price;
  final List<int> categoryIds; // نرسل IDs فقط
  final Map<String, String> form; // نرسل خريطة كما يتوقع الـ API
  final File? imageFile; // نرسل الملف الخام، وهو اختياري

  CreatePlanRequestModel({
    required this.title,
    required this.description,
    required this.price,
    required this.categoryIds,
    required this.form,
    this.imageFile,
  });
}