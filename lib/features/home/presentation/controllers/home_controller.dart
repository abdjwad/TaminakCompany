import 'package:get/get.dart';

import '../../../../screens/controllers/auth_controller.dart';

class HomeController extends GetxController {

  final AuthController authController = Get.find<AuthController>();

  @override
  void onInit() {
    super.onInit();
    print("HomeController has been initialized.");
  }

}