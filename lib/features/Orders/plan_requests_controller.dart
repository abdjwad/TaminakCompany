import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';


import '../../data/models/plan_request_model.dart';
import '../../data/services/api_service .dart';

class PlanRequestsController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();
  PlanRequestsController(this._apiService);
  var isProcessingAction = false.obs;
  var isLoading = true.obs;
  var allRequests = <PlanRequestModel>[].obs;
  var filteredRequests = <PlanRequestModel>[].obs;
  var errorMessage = ''.obs;

  late TextEditingController searchController;
  var selectedStatus = 'الكل'.obs;
  final statusOptions = ['الكل', 'pending', 'approved', 'rejected'];

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    fetchPlanRequests();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchPlanRequests() async {
    try {
      isLoading.value = true;
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';

      final result = await _apiService.getPlanRequests(token);
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      allRequests.assignAll(result);
      filterAndSearchRequests();

    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> approveRequest(int requestId) async {
    isProcessingAction.value = true;
    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';

      // استدعاء الخدمة
      await _apiService.approvePlanRequest(token: token, requestId: requestId);

      // --- تحديث الواجهة فوراً (Optimistic UI Update) ---
      // ابحث عن الطلب في القائمة الرئيسية وقم بتغيير حالته
      int index = allRequests.indexWhere((req) => req.id == requestId);
      if (index != -1) {
        // إنشاء نسخة جديدة من الطلب بالحالة المحدثة
        final updatedRequest = PlanRequestModel(
          id: allRequests[index].id,
          userId: allRequests[index].userId,
          planId: allRequests[index].planId,
          submittedForm: allRequests[index].submittedForm,
          status: 'approved', // <--- تغيير الحالة هنا
          createdAt: allRequests[index].createdAt,
          user: allRequests[index].user,
          plan: allRequests[index].plan,
        );
        // استبدال العنصر القديم بالجديد
        allRequests[index] = updatedRequest;
        // إعادة تطبيق الفلتر لعرض التغيير في الواجهة
        filterAndSearchRequests();
      }

      Get.back(); // إغلاق نافذة التفاصيل
      Get.snackbar(
        'نجاح', 'تم قبول الطلب بنجاح!',
        backgroundColor: Colors.green, colorText: Colors.white,
      );

    } catch (e) {
      Get.snackbar(
        'خطأ', 'فشل قبول الطلب: ${e.toString()}',
        backgroundColor: Colors.red, colorText: Colors.white,
      );
    } finally {
      isProcessingAction.value = false;
    }
  }
  Future<void> rejectRequest(int requestId) async {
    isProcessingAction.value = true;
    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';

      await _apiService.rejectPlanRequest(token: token, requestId: requestId);

      // تحديث فوري للواجهة
      int index = allRequests.indexWhere((req) => req.id == requestId);
      if (index != -1) {
        final updatedRequest = PlanRequestModel(
          id: allRequests[index].id,
          userId: allRequests[index].userId,
          planId: allRequests[index].planId,
          submittedForm: allRequests[index].submittedForm,
          status: 'rejected', // <--- تغيير الحالة هنا
          createdAt: allRequests[index].createdAt,
          user: allRequests[index].user,
          plan: allRequests[index].plan,
        );
        allRequests[index] = updatedRequest;
        filterAndSearchRequests();
      }

      Get.back(); // إغلاق نافذة التفاصيل
      Get.snackbar(
        'تم الرفض', 'تم رفض الطلب بنجاح.',
        backgroundColor: Colors.orange, colorText: Colors.white,
      );

    } catch (e) {
      Get.snackbar(
        'خطأ', 'فشل رفض الطلب: ${e.toString()}',
        backgroundColor: Colors.red, colorText: Colors.white,
      );
    } finally {
      isProcessingAction.value = false;
    }
  }
  void filterAndSearchRequests({String? status}) {
    if (status != null) selectedStatus.value = status;

    List<PlanRequestModel> tempRequests = List.from(allRequests);

    if (selectedStatus.value != 'الكل') {
      tempRequests = tempRequests.where((req) => req.status == selectedStatus.value).toList();
    }

    String query = searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      tempRequests = tempRequests.where((req) {
        return req.user.name.toLowerCase().contains(query) ||
            req.plan.title.toLowerCase().contains(query);
      }).toList();
    }

    filteredRequests.assignAll(tempRequests);
  }
}