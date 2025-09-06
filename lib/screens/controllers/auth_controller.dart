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

  final buttonState = ButtonState.idle.obs;
  var isLoggedIn = false.obs;
  var errorMessage = ''.obs;
  var user = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    buttonState.value = ButtonState.loading;
    errorMessage.value = '';

    try {
      if (emailController.text.trim().isEmpty || passwordController.text.trim().isEmpty) {
        throw 'يرجى إدخال البريد الإلكتروني وكلمة المرور';
      }

      final response = await _apiService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      await _storage.write(key: 'authToken', value: response.token);

      user.value = response.user;
      isLoggedIn.value = true;

      buttonState.value = ButtonState.success;

      await Future.delayed(const Duration(milliseconds: 1200));

      Get.offAllNamed(Routes.HOME);

    } catch (e) {
      errorMessage.value = e.toString();
      buttonState.value = ButtonState.error;

      await Future.delayed(const Duration(seconds: 2));
      buttonState.value = ButtonState.idle;
    }
  }

  void logout() async {
    await _storage.delete(key: 'authToken');
    isLoggedIn.value = false;
    emailController.clear();
    passwordController.clear();

    buttonState.value = ButtonState.idle;
    Get.offAllNamed(Routes.LOGIN);
  }
}