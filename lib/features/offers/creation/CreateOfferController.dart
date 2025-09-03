import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/models/create_offer_request_model.dart';
import '../../../../data/models/plan_model.dart';
import '../../../../data/services/api_service .dart';

class CreateOfferController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();
  var webImageBytes = Rx<Uint8List?>(null); // <-- متغير جديد للويب
  var imageName = Rx<String?>(null); // لتخزين اسم الملف

  CreateOfferController(this._apiService);

  final formKey = GlobalKey<FormState>();
  late TextEditingController percentController;
  late TextEditingController descriptionController;

  var isLoading = false.obs;
  var isPlansLoading = true.obs; // لإظهار مؤشر تحميل للخطط

  // قائمة الخطط المتاحة للعرض في القائمة المنسدلة
  var availablePlans = <PlanModel>[].obs;
  var selectedPlanId = Rx<int?>(null);

  final ImagePicker _picker = ImagePicker();
  var selectedImage = Rx<File?>(null);

  @override
  void onInit() {
    super.onInit();
    percentController = TextEditingController();
    descriptionController = TextEditingController();
    _fetchCompanyPlans(); // جلب الخطط عند بدء تشغيل المتحكم
  }

  @override
  void onClose() {
    percentController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  Future<void> _fetchCompanyPlans() async {
    try {
      isPlansLoading.value = true;
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'Token not found';

      // استدعاء الدالة من ApiService لجلب الخطط
      final plans = await _apiService.getMyPlans(token);
      availablePlans.assignAll(plans);
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في جلب قائمة الخطط: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isPlansLoading.value = false;
    }
  }

  void selectPlan(int? planId) {
    selectedPlanId.value = planId;
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        imageName.value = image.name; // <-- تخزين اسم الملف
        if (kIsWeb) {
          webImageBytes.value = await image.readAsBytes();
          selectedImage.value = File('web_stub');
        } else {
          selectedImage.value = File(image.path);
        }
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل اختيار الصورة: ${e.toString()}');
    }
  }

  Future<void> submitOffer() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedPlanId.value == null) {
      Get.snackbar('خطأ', 'يرجى اختيار الخطة لإنشاء العرض عليها.');
      return;
    }
    if (selectedImage.value == null) {
      Get.snackbar('خطأ', 'يرجى اختيار صورة للعرض.');
      return;
    }
    final isImageMissing = kIsWeb
        ? webImageBytes.value == null
        : selectedImage.value == null;

    if (isImageMissing) {
      Get.snackbar('خطأ', 'يرجى اختيار صورة للعرض.');
      return;
    }
    isLoading.value = true;
    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل دخوله';
      final double percentAsDouble = double.parse(percentController.text);

      final int percentAsInt = percentAsDouble.toInt();
      final offerRequest = CreateOfferRequestModel(
        planId: selectedPlanId.value!,
        percent: percentAsInt,
        description: descriptionController.text,
        imageFile: kIsWeb ? null : selectedImage.value,
        imageBytes: kIsWeb ? webImageBytes.value : null,
        imageName: kIsWeb ? imageName.value : null,
      );
      await _apiService.createOffer(token: token, offerData: offerRequest);

      Get.back(); // العودة للصفحة السابقة
      Get.snackbar(
        'نجاح',
        'تم إنشاء العرض بنجاح!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'فشل',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
