import 'package:comptaminak/features/AddServiceProvider/service_providers_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../data/models/ServiceProviderModel.dart';
import '../../widgets/common_widgets.dart';
import 'AddServiceProviderScreen.dart';


class ServiceProvidersScreen extends GetView<ServiceProvidersController> {
  const ServiceProvidersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return Theme(
      data: ThemeData(
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
        brightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          title: const Text('مقدمي الخدمات'),
          backgroundColor: AppColors.backgroundColor.withOpacity(0.8),
          elevation: 0,
          centerTitle: true,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            // عند الانتقال لشاشة الإضافة والعودة منها، قم بتحديث القائمة
            var result = await Get.to(() => const AddServiceProviderScreen());
            if (result == 'success') { // يمكنك تعديل هذه الآلية
              controller.fetchServiceProviders();
            }
          },
          label: const Text('إضافة'),
          icon: const Icon(Icons.add),
          backgroundColor: AppColors.accentColor,
        ),
        // ----------------------
        body: Obx(() {
          if (controller.isLoading.value && controller.providerList.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppColors.accentColor));
          }
          if (controller.errorMessage.value.isNotEmpty) {
            // --- تحسين عرض الخطأ مع زر إعادة المحاولة ---
            return _buildErrorState(controller.errorMessage.value);
          }
          if (controller.providerList.isEmpty) {
            return _buildEmptyState();
          }
          return RefreshIndicator(
            onRefresh: () => controller.fetchServiceProviders(),
            backgroundColor: AppColors.cardColor,
            color: AppColors.accentColor,
            child: _buildProvidersList(), // تغيير اسم الدالة لتكون أوضح
          );
          // --------------------------------
        }),
      ),
    );
  }
  Widget _buildProvidersList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.providerList.length,
      itemBuilder: (context, index) {
        final provider = controller.providerList[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: SizedBox(
            height: 220, // ارتفاع مناسب للبطاقة
            child: ProviderCard(provider: provider)
                .animate()
                .fadeIn(delay: (100 * index).ms)
                .moveY(begin: 30),
          ),
        );
      },
    );
  }

// --- ويدجت جديدة لعرض حالة الخطأ بشكل أفضل ---
  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, size: 80, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            "حدث خطأ أثناء جلب البيانات",
            style: Theme.of(Get.context!).textTheme.titleMedium?.copyWith(color: Colors.white54),
          ),
          const SizedBox(height: 8),
          Text(error, style: const TextStyle(color: Colors.white38)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text("إعادة المحاولة"),
            onPressed: () => controller.fetchServiceProviders(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildProvidersGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 0.8,
    ),
      itemCount: controller.providerList.length,
      itemBuilder: (context, index) {
        final provider = controller.providerList[index];
        return ProviderCard(provider: provider)
            .animate()
            .fadeIn(delay: (100 * index).ms)
            .moveY(begin: 30);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 80, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            "لم يتم إضافة أي مقدم خدمة بعد",
            style: Theme.of(Get.context!).textTheme.titleMedium?.copyWith(color: Colors.white54),
          ),
        ],
      ).animate().fadeIn().scale(),
    );
  }
}

class ProviderCard extends StatelessWidget {
  final ServiceProviderModel provider;
  const ProviderCard({Key? key, required this.provider}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      // استخدام Card يعطينا تأثير elevation وظلال بشكل افتراضي
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.4),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          // TODO: أضف هنا الانتقال إلى شاشة تفاصيل مقدم الخدمة
          Get.snackbar('تم النقر', 'سيتم عرض تفاصيل ${provider.name}');
        },
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // --- الصورة كخلفية ---
            Positioned.fill(
              child: Hero( // لإضافة تأثير انتقال جميل عند النقر
                tag: 'provider_image_${provider.id}',
                child: Image.network(
                  provider.fullImageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentColor,));
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.white.withOpacity(0.05),
                    child: const Center(
                      child: Icon(Icons.business_center_outlined, color: Colors.white24, size: 50),
                    ),
                  ),
                ),
              ),
            ),

            // --- التدرج اللوني لتمييز النص ---
            Container(
              height: 100, // ارتفاع منطقة التدرج
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.9),
                    Colors.black.withOpacity(0.0),
                  ],
                ),
              ),
            ),

            // --- التفاصيل ---
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min, // ليجعل العمود يأخذ أقل مساحة ممكنة
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.name,
                    maxLines: 2, // السماح بسطرين للاسم الطويل
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.primaryTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        shadows: [Shadow(blurRadius: 2, color: Colors.black54)]
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: AppColors.secondaryTextColor, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          provider.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.secondaryTextColor, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}