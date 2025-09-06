import 'dart:io';
import 'dart:typed_data';

class CreateOfferRequestModel {
  final int planId;
  final int percent;
  final String description;
  final File? imageFile;// الصورة مطلوبة في هذه الحالة
  final Uint8List? imageBytes;
  final String? imageName; // نحتاج اسم الملف للويب


  CreateOfferRequestModel({
    required this.planId,
    required this.percent,
    required this.description,
     this.imageFile,
    this.imageBytes, // <-- تأكد من وجود هذا السطر
    this.imageName,
  });
}