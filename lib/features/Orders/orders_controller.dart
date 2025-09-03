import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/models/OrderModel.dart';
import '../../data/services/api_service .dart';

class OrdersController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();
  OrdersController(this._apiService);

  var isLoading = true.obs;
  var allOrders = <OrderModel>[].obs;
  var filteredOrders = <OrderModel>[].obs;
  var errorMessage = ''.obs;

  // للبحث والفلترة
  late TextEditingController searchController;
  var selectedStatus = 'الكل'.obs;
  final statusOptions = ['الكل', 'pending', 'processing', 'completed', 'rejected'];

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    fetchOrders();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';
      //
      final result = await _apiService.getCompanyOrders(token);
      // ترتيب الطلبات من الأحدث للأقدم
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      allOrders.assignAll(result);
      filterAndSearchOrders(); // تطبيق الفلتر والبحث

    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void filterAndSearchOrders({String? status}) {
    if (status != null) {
      selectedStatus.value = status;
    }

    List<OrderModel> tempOrders = List.from(allOrders);

    // 1. الفلترة حسب الحالة
    if (selectedStatus.value != 'الكل') {
      tempOrders = tempOrders.where((order) => order.status == selectedStatus.value).toList();
    }

    // 2. البحث
    String query = searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      tempOrders = tempOrders.where((order) {
        return order.orderNumber.toLowerCase().contains(query) ||
            order.user.name.toLowerCase().contains(query) ||
            order.user.email.toLowerCase().contains(query);
      }).toList();
    }

    filteredOrders.assignAll(tempOrders);
  }
}