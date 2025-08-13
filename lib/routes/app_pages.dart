import 'package:comptaminak/features/AddServiceProvider/AddServiceProviderScreen.dart';
import 'package:get/get.dart';
import '../features/AddServiceProvider/service_providers_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/offers/creation/CreateOfferScreen.dart';
import '../features/offers/myoffer/my_offers_screen.dart';
import '../features/plans/presentation/screens/create_plan_screen.dart';
import '../features/plans/presentation/screens/my_plans_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../screens/login_screen.dart';
import 'app_routes.dart';

class AppPages {
  // المسار الأولي الذي يبدأ به التطبيق
  static const INITIAL = Routes.LOGIN;

  // قائمة بجميع صفحات التطبيق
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
  ];
}
