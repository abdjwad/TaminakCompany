// أنشئ ملفاً جديداً وليكن: lib/features/service_providers/presentation/controllers/add_sp_controller.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/services/api_service .dart';

class AddServiceProviderController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final _storage = const FlutterSecureStorage();

  final formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController contactNumberController;
  late TextEditingController locationController;

  var isLoading = false.obs;
  var selectedImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    contactNumberController = TextEditingController();
    locationController = TextEditingController();
  }

  @override
  void onClose() {
    nameController.dispose();
    contactNumberController.dispose();
    locationController.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null) {
        selectedImage.value = File(image.path);
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في اختيار الصورة: $e');
    }
  }

  Future<void> submitServiceProvider() async {
    if (!formKey.currentState!.validate()) {
      Get.snackbar('خطأ', 'يرجى مراجعة الحقول المطلوبة.');
      return;
    }

    isLoading.value = true;
    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل دخوله';

      await _apiService.addServiceProvider(
        token: token,
        name: nameController.text,
        contactNumber: contactNumberController.text,
        location: locationController.text,
        imageFile: selectedImage.value,
      );

      Get.back(); // العودة للشاشة السابقة
      Get.snackbar(
        'نجاح',
        'تم إضافة مقدم الخدمة بنجاح!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

    } catch (e) {
      Get.snackbar(
        'فشل',
        'فشل في إضافة مقدم الخدمة: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}