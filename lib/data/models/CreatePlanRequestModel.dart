import 'dart:io';
import 'dart:typed_data'; // Import Uint8List for web image data

class CreatePlanRequestModel {
  final String title;
  final String description;
  final double price;
  final List<int> categoryIds; // نرسل IDs فقط
  final Map<String, String> form; // نرسل خريطة كما يتوقع الـ API
  final File? imageFile;       // نرسل الملف الخام، وهو اختياري (for mobile/desktop)
  final Uint8List? imageBytes; // نرسل بيانات الصورة كـ bytes (for web)
  final String? imageFileName; // Optional: To provide a name for web image files

  CreatePlanRequestModel({
    required this.title,
    required this.description,
    required this.price,
    required this.categoryIds,
    required this.form,
    this.imageFile,
    this.imageBytes,     // Add this
    this.imageFileName, // Add this
  });
}