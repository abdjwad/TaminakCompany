import 'package:get/get.dart';

import '../../../../screens/controllers/auth_controller.dart';

class HomeController extends GetxController {
  // للوصول إلى بيانات المستخدم وحالة تسجيل الدخول بسهولة
  // Get.find() تبحث عن نسخة AuthController التي سجلناها كـ permanent في InitialBinding
  final AuthController authController = Get.find<AuthController>();

  // يمكنك إضافة أي منطق خاص بالشاشة الرئيسية هنا في المستقبل
  // مثال:
  // var notificationsCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // يمكنك هنا استدعاء دوال لجلب بيانات خاصة بالـ Home Screen
    // مثال: fetchDashboardData();
    print("HomeController has been initialized.");
  }

// مثال لدالة مستقبلية
// void fetchDashboardData() async {
//   // ... جلب إحصائيات أو إشعارات
// }
}