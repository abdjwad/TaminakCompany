import 'dart:io';

class CreateOfferRequestModel {
  final int planId;
  final int percent;
  final String description;
  final File imageFile; // الصورة مطلوبة في هذه الحالة

  CreateOfferRequestModel({
    required this.planId,
    required this.percent,
    required this.description,
    required this.imageFile,
  });
}