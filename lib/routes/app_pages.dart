import 'package:comptaminak/features/AddServiceProvider/AddServiceProviderScreen.dart';
import 'package:get/get.dart';
import '../features/AddServiceProvider/service_providers_screen.dart';
import '../features/Orders/plan_requests_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/notifications/views/notification_view.dart';
import '../features/offers/creation/CreateOfferScreen.dart';
import '../features/offers/myoffer/my_offers_screen.dart';
import '../features/plans/presentation/screens/create_plan_screen.dart';
import '../features/plans/presentation/screens/my_plans_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../screens/login_screen.dart';
import 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.LOGIN;

  static final routes = [
    GetPage(name: Routes.LOGIN, page: () => const LoginScreen()),
    GetPage(name: Routes.HOME, page: () => const HomeScreen()),
    GetPage(name: Routes.PROFILE, page: () => const ProfileScreen()),
    GetPage(name: Routes.CREATE_PLAN, page: () => const CreatePlanScreen()),
    GetPage(name: Routes.MY_PLANS, page: () => const MyPlansScreen()),
    GetPage(name: Routes.Servise_Provider, page: () => const AddServiceProviderScreen()),
    GetPage(name: Routes.ShwoServes, page: () => const ServiceProvidersScreen()),
    GetPage(name: Routes.creatOffer, page: () => const CreateOfferScreen()),
    GetPage(name: Routes.MyOffer, page: () => const MyOffersScreen()),
    GetPage(name: Routes.Notifaction, page: () => const NotificationView()),
    GetPage(name: Routes.PLAN_REQUESTS, page: () => const PlanRequestsScreen()),


  ];
}
