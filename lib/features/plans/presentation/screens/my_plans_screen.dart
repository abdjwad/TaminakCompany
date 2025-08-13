import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/plan_model.dart';
import '../controllers/my_plans_controller.dart';

// تعريف الألوان لتجنب الأخطاء
class AppColors {
  static const Color backgroundColor = Color(0xFF121212);
  static const Color primaryTextColor = Colors.white;
  static const Color secondaryTextColor = Colors.white70;
  static const Color accentColor = Colors.cyanAccent;
}

class MyPlansScreen extends GetView<MyPlansController> {
  const MyPlansScreen({super.key});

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
          title: const Text('إدارة خطط التأمين'),
          backgroundColor: AppColors.backgroundColor.withOpacity(0.8),
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: AppColors.primaryTextColor),
        ),
        body: Obx(() {
          if (controller.isLoading.value && controller.allPlans.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppColors.accentColor));
          }
          if (controller.errorMessage.value.isNotEmpty) {
            return Center(child: Text('خطأ: ${controller.errorMessage.value}'));
          }
          return Column(
            children: [
              _buildFilterTabs(),
              const SizedBox(height: 16),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Obx(
                        () => controller.filteredPlans.isEmpty
                        ? _buildEmptyState(key: const ValueKey('empty'))
                        : _buildPlansList(key: ValueKey(controller.selectedCategory.value)),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SizedBox(
      height: 50,
      child: Obx(
            () => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: controller.categories.length,
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            final isSelected = category == controller.selectedCategory.value;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: ChoiceChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (selected) => controller.filterPlansByCategory(category),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : AppColors.primaryTextColor,
                  fontWeight: FontWeight.bold,
                ),
                backgroundColor: Colors.white.withOpacity(0.1),
                selectedColor: AppColors.accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? AppColors.accentColor : Colors.white.withOpacity(0.2),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ).animate(delay: (50 * index).ms).fadeIn(duration: 300.ms).slideX(begin: 0.2),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlansList({Key? key}) {
    return GridView.builder(
      key: key,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 400,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 1.5,
      ),
      itemCount: controller.filteredPlans.length,
      itemBuilder: (context, index) {
        final plan = controller.filteredPlans[index];
        return PlanCard(
          plan: plan,
          onTap: () => _showPlanDetailsSheet(context, plan),
        ).animate().fadeIn(delay: (100 * index).ms).moveY(begin: 20);
      },
    );
  }

  void _showPlanDetailsSheet(BuildContext context, PlanModel plan) {
    Get.bottomSheet(
      PlanDetailsSheet(plan: plan),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      enterBottomSheetDuration: const Duration(milliseconds: 400),
      exitBottomSheetDuration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildEmptyState({Key? key}) {
    return Center(
      key: key,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 80, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
              "لا توجد خطط تطابق هذا الفلتر",
              style: Theme.of(Get.context!).textTheme.titleMedium?.copyWith(color: Colors.white54)
          ),
        ],
      ).animate().fadeIn().scale(),
    );
  }
}

class PlanCard extends StatefulWidget {
  final PlanModel plan;
  final VoidCallback onTap;
  const PlanCard({super.key, required this.plan, required this.onTap});

  @override
  State<PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<PlanCard> with SingleTickerProviderStateMixin {
  bool isHovered = false;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => isHovered = true);
        _shimmerController.repeat();
      },
      onExit: (_) {
        setState(() => isHovered = false);
        _shimmerController.stop();
      },
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: isHovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 250),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  // =================== التعديل الأول هنا ===================
                  image: NetworkImage(widget.plan.fullImageUrl),
                  // ========================================================
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken),
                ),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.accentColor.withOpacity(isHovered ? 0.4 : 0.0),
                      blurRadius: 20,
                      spreadRadius: 0
                  )
                ]
            ),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.4, 1.0]
                      )
                  ),
                ),
                if(isHovered)
                  AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) => Opacity(
                      opacity: 0.7,
                      child: Transform.translate(
                        offset: Offset.lerp(const Offset(-200, -100), const Offset(400, 100), _shimmerController.value)!,
                        child: Transform.rotate(angle: -0.4, child: Container(width: 50, height: 400, color: Colors.white.withOpacity(0.15))),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.plan.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '${widget.plan.price.toStringAsFixed(0)} ر.س',
                            style: const TextStyle(
                              color: AppColors.accentColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (widget.plan.categories.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.plan.categories.first.title,
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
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
        ),
      ),
    );
  }
}

class PlanDetailsSheet extends StatelessWidget {
  final PlanModel plan;
  const PlanDetailsSheet({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final MyPlansController controller = Get.find();

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.85),
        decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E).withOpacity(0.9),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            border: Border(top: BorderSide(color: AppColors.accentColor.withOpacity(0.7), width: 1.5))
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeaderImage(context),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(plan.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold))),
                        Text('${plan.price.toStringAsFixed(0)} ر.س', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.accentColor, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('عن الخطة', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.secondaryTextColor)),
                    const SizedBox(height: 8),
                    Text(plan.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70, height: 1.6)),
                    const SizedBox(height: 20),
                    Text('الفئات المشمولة', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.secondaryTextColor)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: plan.categories.map((cat) => Chip(
                        label: Text(cat.title),
                        backgroundColor: AppColors.accentColor.withOpacity(0.2),
                        labelStyle: const TextStyle(color: AppColors.accentColor),
                      )).toList(),
                    ),
                    const SizedBox(height: 40),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            label: const Text('تعديل'),
                            onPressed: () => controller.openEditPlanScreen(plan),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            label: const Text('حذف'),
                            onPressed: () => controller.deletePlan(plan.id),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: Colors.redAccent.withOpacity(0.8),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderImage(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      child: Stack(
        children: [
          Image.network(
            // =================== التعديل الثاني هنا ===================
            plan.fullImageUrl,
            // ========================================================
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_,__,___) => Container(
              height: 200,
              color: Colors.grey.shade800,
              child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 50),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: Colors.black38),
              onPressed: () => Get.back(),
            ),
          )
        ],
      ),
    );
  }
}