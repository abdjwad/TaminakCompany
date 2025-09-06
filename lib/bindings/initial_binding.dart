import 'package:get/get.dart';
import '../data/services/api_service .dart';
import '../features/AddServiceProvider/AddServiceProviderController.dart';
import '../features/AddServiceProvider/service_providers_controller.dart';
import '../features/Orders/plan_requests_controller.dart';
import '../features/home/presentation/controllers/home_controller.dart';
import '../features/notifications/controllers/notification_controller.dart';
import '../features/offers/creation/CreateOfferController.dart';
import '../features/offers/myoffer/my_offers_controller.dart';
import '../features/plans/presentation/controllers/create_plan_controller.dart';
import '../features/plans/presentation/controllers/my_plans_controller.dart';
import '../features/profile/presentation/controllers/profile_controller.dart';
import '../screens/controllers/auth_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core Services
    Get.put<ApiService>(ApiService(), permanent: true);

    Get.put<AuthController>(
      AuthController(Get.find<ApiService>()),
      permanent: true,
    );

    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(Get.find<ApiService>()), fenix: true,);
    Get.lazyPut<CreatePlanController>(() => CreatePlanController(Get.find<ApiService>()), fenix: true,);
    Get.lazyPut<MyPlansController>(() => MyPlansController(Get.find<ApiService>()), fenix: true,);
    Get.lazyPut(() => ServiceProvidersController(), fenix: true);
    Get.lazyPut(() => AddServiceProviderController(),fenix: true);
    Get.lazyPut<CreateOfferController>(() => CreateOfferController(Get.find<ApiService>()), fenix: true,);
    Get.lazyPut<MyOffersController>(() => MyOffersController(Get.find<ApiService>()), fenix: true,);
    Get.lazyPut<NotificationController>(() => NotificationController(),fenix: true);
    Get.lazyPut<PlanRequestsController>(() => PlanRequestsController(Get.find<ApiService>()), fenix: true);



  }
}
