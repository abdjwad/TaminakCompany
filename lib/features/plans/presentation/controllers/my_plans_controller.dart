import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../data/models/plan_model.dart';
import '../../../../data/services/api_service .dart';
import '../screens/edit_plan_screen.dart';

class MyPlansController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();

  MyPlansController(this._apiService);

  var isLoading = true.obs;
  var allPlans = <PlanModel>[].obs;
  var filteredPlans = <PlanModel>[].obs;
  var errorMessage = ''.obs;
  var categories = <String>['الكل'].obs;
  var selectedCategory = 'الكل'.obs;
  var isProcessing = false.obs;



  @override
  void onInit() {
    super.onInit();
    fetchMyPlans();
  }

  Future<void> fetchMyPlans() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';
      final plansResult = await _apiService.getMyPlans(token);
      final List<PlanModel> newPlans = plansResult;
      final uniqueCategories = <String>{'الكل'};
      for (var plan in newPlans) {
        for (var category in plan.categories) {
          uniqueCategories.add(category.title);
        }
      }
      allPlans.assignAll(newPlans);
      categories.assignAll(uniqueCategories.toList());
      filterPlansByCategory(selectedCategory.value);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void filterPlansByCategory(String categoryName) {
    selectedCategory.value = categoryName;
    if (categoryName == 'الكل') {
      filteredPlans.assignAll(allPlans);
    } else {
      final result = allPlans
          .where(
            (plan) => plan.categories.any((cat) => cat.title == categoryName),
      )
          .toList();
      filteredPlans.assignAll(result);
    }
  }

  // أصبحت هذه الدالة مسؤولة فقط عن فتح الشاشة
  void openEditPlanScreen(PlanModel plan) {
    Get.to(() => EditPlanScreen(planToEdit: plan));
  }

  Future<void> deletePlan(int planId) async {
    Get.defaultDialog(
      title: "تأكيد الحذف",
      middleText: "هل أنت متأكد من رغبتك في حذف هذه الخطة؟",
      textConfirm: "نعم, حذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back(); // إغلاق رسالة التأكيد
        if (Get.isBottomSheetOpen ?? false) Get.back(); // إغلاق ورقة التفاصيل

        isProcessing.value = true;
        try {
          final token = await _storage.read(key: 'authToken');
          if (token == null) throw 'المستخدم غير مسجل';

          await _apiService.deletePlan(token: token, planId: planId);

          // === تحسين تجربة المستخدم: تحديث فوري للواجهة ===
          allPlans.removeWhere((plan) => plan.id == planId);
          filterPlansByCategory(selectedCategory.value);
          // ===============================================

          Get.snackbar('نجاح', 'تم حذف الخطة بنجاح.', backgroundColor: Colors.orange, colorText: Colors.white);

        } catch (e) {
          Get.snackbar('خطأ', 'فشل حذف الخطة: ${e.toString()}', backgroundColor: Colors.red, colorText: Colors.white);
        } finally {
          isProcessing.value = false;
        }
      },
    );
  }
}