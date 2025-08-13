import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/user_model.dart';
import '../../data/services/api_service .dart';
import '../../routes/app_routes.dart';
import '../login_screen.dart';

class AuthController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();

  AuthController(this._apiService);

  late TextEditingController emailController;
  late TextEditingController passwordController;

  // تم استبدال isLoading بـ buttonState لتوفير تحكم أفضل بواجهة المستخدم
  final buttonState = ButtonState.idle.obs;
  var isLoggedIn = false.obs;
  var errorMessage = ''.obs;
  var user = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    // يمكنك هنا إضافة وظيفة للتحقق من وجود توكن قديم وتسجيل الدخول تلقائياً
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    // 1. بدء حالة التحميل ومسح الأخطاء السابقة
    buttonState.value = ButtonState.loading;
    errorMessage.value = '';

    try {
      // التحقق من أن الحقول ليست فارغة
      if (emailController.text.trim().isEmpty || passwordController.text.trim().isEmpty) {
        throw 'يرجى إدخال البريد الإلكتروني وكلمة المرور';
      }

      final response = await _apiService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      // تخزين التوكن بأمان
      await _storage.write(key: 'authToken', value: response.token);

      // تحديث حالة التطبيق
      user.value = response.user;
      isLoggedIn.value = true;

      // 2. تحديث الواجهة لحالة النجاح
      buttonState.value = ButtonState.success;

      // انتظار قصير لإظهار علامة الصح للمستخدم قبل الانتقال
      await Future.delayed(const Duration(milliseconds: 1200));

      // الانتقال إلى الشاشة الرئيسية
      Get.offAllNamed(Routes.HOME);

    } catch (e) {
      // 3. تحديث الواجهة لحالة الفشل وعرض رسالة الخطأ
      errorMessage.value = e.toString().replaceAll("Exception: ", ""); // لإزالة كلمة Exception من الرسالة
      buttonState.value = ButtonState.error;

      // انتظار قصير لإظهار علامة الخطأ ثم إعادة الزر للحالة الطبيعية
      await Future.delayed(const Duration(seconds: 2));
      buttonState.value = ButtonState.idle;
    }
    // لم نعد بحاجة لكتلة finally هنا لأن كل مسار (try/catch) يدير حالته بنفسه
  }

  void logout() async {
    await _storage.delete(key: 'authToken'); // حذف التوكن
    user.value = null; // مسح بيانات المستخدم
    isLoggedIn.value = false;
    emailController.clear();
    passwordController.clear();
    // إعادة حالة الزر إلى الوضع الطبيعي عند تسجيل الخروج
    buttonState.value = ButtonState.idle;
    Get.offAllNamed(Routes.LOGIN);
  }
}