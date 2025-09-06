import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/models/ServiceProviderModel.dart';
import '../../data/services/api_service .dart';


class ServiceProvidersController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final _storage = const FlutterSecureStorage();
  var isLoading = true.obs;
  var providerList = <ServiceProviderModel>[].obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchServiceProviders();
  }

  Future<void> fetchServiceProviders() async {
    try {
      if (providerList.isEmpty) {
        isLoading.value = true;
      }
      errorMessage.value = '';

      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';

      final result = await _apiService.getServiceProviders(token);
      providerList.assignAll(result);

    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}

