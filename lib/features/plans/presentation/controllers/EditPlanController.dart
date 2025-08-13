// في ملف جديد وليكن: edit_plan_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../data/models/plan_model.dart';
import '../../../../data/services/api_service .dart';
import 'my_plans_controller.dart'; // نحتاجه لتحديث القائمة

class EditPlanController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();

  final PlanModel planToEdit;

  EditPlanController(this._apiService, {required this.planToEdit});

  var isProcessing = false.obs;
  late TextEditingController priceController;

  var selectedCategoryIds = <int>[].obs;

  @override
  void onInit() {
    super.onInit();
    priceController = TextEditingController(text: planToEdit.price.toStringAsFixed(0));
    selectedCategoryIds.assignAll(planToEdit.categories.map((c) => c.id).toList());
  }

  @override
  void onClose() {
    priceController.dispose();
    super.onClose();
  }

  void toggleCategory(int categoryId) {
    if (selectedCategoryIds.contains(categoryId)) {
      selectedCategoryIds.remove(categoryId);
    } else {
      selectedCategoryIds.add(categoryId);
    }
  }

  Future<void> submitPlanUpdate() async {
    if (selectedCategoryIds.isEmpty) {
      Get.snackbar('خطأ', 'يجب اختيار فئة واحدة على الأقل');
      return;
    }

    isProcessing.value = true;
    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';
      print("Attempting to update Plan with ID: ${planToEdit.id}");

      await _apiService.updatePlan(
        token: token,
        planId: planToEdit.id,
        newPrice: double.parse(priceController.text),
        newCategoryIds: selectedCategoryIds.toList(),
      );

      Get.back();// العودة من شاشة التعديل
      await Get.find<MyPlansController>().fetchMyPlans();

      Get.snackbar('نجاح', 'تم تعديل الخطة بنجاح.', backgroundColor: Colors.green, colorText: Colors.white);

    } catch (e) {
      Get.snackbar('خطأ', 'فشل تعديل الخطة: ${e.toString()}', backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isProcessing.value = false;
    }
  }
}