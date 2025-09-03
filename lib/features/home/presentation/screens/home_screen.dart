import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../routes/app_routes.dart';
import '../../../offers/creation/CreateOfferScreen.dart';
import '../controllers/home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final HomeController controller = Get.find<HomeController>();

  final List<Map<String, dynamic>> dashboardItems = [
    {'title': 'بوالص التأمين', 'icon': Icons.description_outlined, 'color': const Color(0xFF42A5F5), 'route': Routes.CREATE_PLAN},
    {'title': 'ServiceProvider', 'icon': Icons.add_card_outlined, 'color': const Color(0xFF66BB6A),'route':Routes.Servise_Provider},
    {'title': 'مقدمي الخدمة', 'icon': Icons.history_outlined, 'color': const Color(0xFFFFA726),'route':Routes.ShwoServes},
    {'title': 'عروضنا الجديدة', 'icon': Icons.new_releases_outlined, 'color': const Color(0xFFEF5350),'route':Routes.creatOffer},
    {'title': 'بوالصي', 'icon': Icons.credit_card_outlined, 'color': const Color(0xFFAB47BC), 'route': Routes.MY_PLANS},
    {'title': 'MyOffer', 'icon': Icons.credit_card_outlined, 'color': const Color(0xFFAB47BC), 'route': Routes.MyOffer},
    {'title': 'MyOrders', 'icon': Icons.credit_card_outlined, 'color': const Color(0xFFAB47BC), 'route': Routes.COMPANY_ORDERS},

  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
          textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
          brightness: Brightness.dark
      ),
      child: Scaffold(
        drawer: _buildDrawer(),
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: const Text('لوحة التحكم', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              tooltip: 'تسجيل الخروج',
              onPressed: () => controller.authController.logout(),
            ),
            IconButton(
              icon: const Icon(Icons.notifications, color: Colors.white),
              tooltip: 'الاشعارات',
              onPressed: () => Get.toNamed(Routes.Notifaction),
            ),
          ],
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            _buildAnimatedGradientBackground(),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(color: Colors.black.withOpacity(0.3)),
              ),
            ),
            SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader()),
                  _buildDashboardGrid(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedGradientBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff0f0c29), Color(0xff302b63), Color(0xff24243e)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).saturate(
      delay: 500.ms,
      duration: GetNumUtils(15).seconds,
      begin: 1.0,
      end: 1.5,
    );
  }

  Widget _buildDashboardGrid() {
    return SliverPadding(
      padding: const EdgeInsets.all(20.0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          childAspectRatio: 1,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
        ),
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final item = dashboardItems[index];
            return FadeInUp(
              delay: Duration(milliseconds: 100 * index),
              duration: const Duration(milliseconds: 500),
              child: DashboardCard(
                title: item['title'],
                icon: item['icon'],
                color: item['color'],
                onTap: () {
                  if (item['route'] != null) {
                    Get.toNamed(item['route']);
                  } else {
                    Get.snackbar(
                      'قيد التطوير',
                      'الخدمة "${item['title']}" ستُتاح قريباً.',
                      backgroundColor: item['color'],
                      colorText: Colors.white,
                    );
                  }
                },
              ),
            );
          },
          childCount: dashboardItems.length,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 20, right: 24, left: 24, bottom: 20),
      child: Obx(() {
        final user = controller.authController.user.value;
        return Row(
          children: [
            const Icon(Icons.shield_moon_outlined, color: Colors.white70, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مرحباً، ${user?.name ?? ''}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 10, color: Colors.black38)]),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'نظام التأمين بين يديك',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF1A1A2E),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Obx(() => Text(controller.authController.user.value?.name ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            accountEmail: Obx(() => Text(controller.authController.user.value?.email ?? 'email@example.com')),
            currentAccountPicture: const CircleAvatar(
              backgroundImage: AssetImage("assets/images/user.png"),
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF16222A), Color(0xFF3A6073)]),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: Colors.white70),
            title: const Text('الملف الشخصي', style: TextStyle(color: Colors.white)),
            onTap: () => Get.toNamed(Routes.PROFILE),
            splashColor: Colors.blueAccent.withOpacity(0.2),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white70),
            title: const Text('تسجيل الخروج', style: TextStyle(color: Colors.white)),
            onTap: () => controller.authController.logout(),
            splashColor: Colors.redAccent.withOpacity(0.2),
          ),
        ],
      ),
    );
  }
}

class DashboardCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const DashboardCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
  });

  @override
  State<DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<DashboardCard> with SingleTickerProviderStateMixin {
  bool isHovered = false;
  double rotationY = 0;
  double rotationX = 0;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (event) => setState(() => isHovered = true),
      onExit: (event) => setState(() => isHovered = false),
      onHover: (event) {
        final rect = (context.findRenderObject() as RenderBox).size;
        setState(() {
          rotationY = (event.localPosition.dx - rect.width / 2) / (rect.width / 1.5);
          rotationX = (rect.height / 2 - event.localPosition.dy) / (rect.height / 1.5);
        });
      },
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          transformAlignment: FractionalOffset.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002) // زيادة العمق قليلاً
            ..rotateX(rotationX * 0.1)
            ..rotateY(rotationY * 0.1)
            ..scale(isHovered ? 1.05 : 1.0), // تكبير بسيط عند المرور
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                widget.color.withOpacity(0.5),
                Colors.black.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            // *** إضافة مهمة للوضع الداكن: توهج نيون ***
            boxShadow: [
              // الظل الخارجي الملون (النيون)
              BoxShadow(
                color: widget.color.withOpacity(isHovered ? 0.6 : 0.3),
                blurRadius: isHovered ? 25 : 12,
                spreadRadius: 0,
              ),
              // الظل الداكن للعمق
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 10,
                offset: const Offset(5, 5),
              ),
            ],
          ),
          child: Container(
            // حاوية داخلية لإضافة حدود داخلية متوهجة
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Colors.white.withOpacity(isHovered ? 0.25 : 0.15),
                    width: 1.5
                )
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // *** تعديل الحجم والتوسيط ***
                Icon(widget.icon, size: 38, color: Colors.white), // تصغير حجم الأيقونة
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith( // استخدام titleMedium
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2, // تحسين تباعد الأسطر إذا كان النص من سطرين
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
