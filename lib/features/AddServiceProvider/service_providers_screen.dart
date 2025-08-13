import 'package:comptaminak/features/AddServiceProvider/service_providers_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../data/models/ServiceProviderModel.dart';
import '../../widgets/common_widgets.dart';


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
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator(color: AppColors.accentColor));
          }
          if (controller.errorMessage.value.isNotEmpty) {
            return Center(child: Text('خطأ: ${controller.errorMessage.value}', style: const TextStyle(color: Colors.white70)));
          }
          if (controller.providerList.isEmpty) {
            return _buildEmptyState();
          }
          return _buildProvidersGrid();
        }),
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
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Image.network(
              provider.fullImageUrl, // استخدام الـ getter الذكي
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(Icons.business, color: Colors.white24, size: 40),
              ),
            ),
          ),
          // جزء التفاصيل
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    provider.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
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
          ),
        ],
      ),
    );
  }
}