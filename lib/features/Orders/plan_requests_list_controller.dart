import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../data/models/plan_request_model.dart';
import '../../data/services/api_service .dart';

class PlanRequestsListController extends GetxController {
  final ApiService _apiService;
  final int planId;
  final String planTitle;

  PlanRequestsListController(this._apiService, {required this.planId, required this.planTitle});

  final _storage = const FlutterSecureStorage();
  var isLoading = true.obs;
  var requests = <PlanRequestModel>[].obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    try {
      isLoading.value = true;
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';

      final result = await _apiService.getRequestsForSpecificPlan(token: token, planId: planId);
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      requests.assignAll(result);

    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}