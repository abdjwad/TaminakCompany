// أنشئ ملفاً جديداً وليكن: lib/features/service_providers/presentation/controllers/add_sp_controller.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/services/api_service .dart';
import '../map/MapSelectionScreen.dart';

class AddServiceProviderController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final _storage = const FlutterSecureStorage();
  var selectedLatLng = Rx<LatLng?>(null);
  var selectedImageFile = Rx<File?>(null);
  var selectedImageBytes = Rx<Uint8List?>(null);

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
  Future<void> openMapSelectionScreen() async {
    final result = await Get.to(() => const MapSelectionScreen());

    if (result != null && result is LatLng) {
      selectedLatLng.value = result;
      Get.snackbar('تم', 'تم تحديد الموقع بنجاح');
    }
  }
  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null) {
        if (kIsWeb) {
          selectedImageBytes.value = await image.readAsBytes();
          selectedImageFile.value = null; // نضمن أن متغير الملف فارغ
        } else {
          selectedImageFile.value = File(image.path);
          selectedImageBytes.value = null; // نضمن أن متغير البيانات فارغ
        }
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
    if (selectedLatLng.value == null) {
      Get.snackbar('خطأ', 'يرجى تحديد موقع مقدم الخدمة على الخريطة.');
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
        imageFile: selectedImageFile.value,
        imageBytes: selectedImageBytes.value,
        lat: selectedLatLng.value!.latitude,
        lng: selectedLatLng.value!.longitude,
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