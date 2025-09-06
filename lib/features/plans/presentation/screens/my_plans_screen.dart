import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:simple_animations/animation_builder/mirror_animation_builder.dart';
import '../../../../data/models/plan_model.dart';
import '../../../Orders/plan_requests_list_screen.dart';
import '../controllers/my_plans_controller.dart';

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


class PlanDetailsSheet extends StatefulWidget {
  final PlanModel plan;
  const PlanDetailsSheet({super.key, required this.plan});

  @override
  State<PlanDetailsSheet> createState() => _PlanDetailsSheetState();
}

class _PlanDetailsSheetState extends State<PlanDetailsSheet> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MyPlansController controller = Get.find();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.9),
          decoration: BoxDecoration(
            // --- 1. خلفية الشفق القطبي المتحركة ---
            color: const Color(0xFF1A1A2E).withOpacity(0.8),
          ),
          child: Stack(
            children: [
              // --- الخلفية المتحركة ---
              Positioned.fill(child: AuroraBackground()),

              // --- المحتوى ---
              CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // --- 2. الرأس بتأثير Parallax ---
                  _buildSliverHeader(context),

                  // --- 3. بقية المحتوى ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120), // مساحة للأزرار
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTitleAndPrice(),
                          const SizedBox(height: 24),
                          _buildInfoSection(
                            title: 'عن الخطة',
                            content: Text(widget.plan.description, style: const TextStyle(color: Colors.white70, height: 1.7, fontSize: 16)),
                          ),
                          const SizedBox(height: 24),
                          _buildInfoSection(
                            title: 'الفئات المشمولة',
                            content: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: widget.plan.categories.map((cat) => Chip(
                                label: Text(cat.title), // تم التعديل من title إلى name
                                backgroundColor: AppColors.accentColor.withOpacity(0.2),
                                labelStyle: const TextStyle(color: AppColors.accentColor),
                                side: BorderSide.none,
                              )).toList(),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 500.ms),
                    ),
                  ),
                ],
              ),

              // --- 4. الأزرار العائمة في الأسفل ---
              _buildFloatingActionButtons(controller),
            ],
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildSliverHeader(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close, color: Colors.white),
        style: IconButton.styleFrom(backgroundColor: Colors.black38),
        onPressed: () => Get.back(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: AnimatedBuilder(
          animation: _scrollController,
          builder: (context, child) {
            double offset = _scrollController.hasClients ? _scrollController.offset : 0;
            return Transform.scale(
              scale: 1.0 + (offset / -500), // يكبر عند السحب للأسفل
              child: Opacity(
                opacity: 1.0 - (offset / 250).clamp(0.0, 1.0), // يختفي عند الصعود
                child: child,
              ),
            );
          },
          child: Image.network(
            widget.plan.imageUrl, // تم التعديل من fullImageUrl
            fit: BoxFit.cover,
            errorBuilder: (_,__,___) => Container(
              color: Colors.grey.shade800,
              child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 50),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleAndPrice() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(widget.plan.title, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28))),
        Text('${widget.plan.price.toStringAsFixed(0)} ر.س', style: GoogleFonts.cairo(color: AppColors.accentColor, fontWeight: FontWeight.bold, fontSize: 26)),
      ],
    );
  }

  Widget _buildInfoSection({required String title, required Widget content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.secondaryTextColor, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        content,
      ],
    );
  }

  Widget _buildFloatingActionButtons(MyPlansController controller) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, const Color(0xFF1A1A2E).withOpacity(1)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.4],
            )
        ),
        child: Column(
          children: [
            ActionButton(
              text: 'عرض طلبات هذه الخطة',
              icon: Icons.list_alt_rounded,
              onTap: () {
                Get.back();
                Get.to(() => PlanRequestsListScreen(planId: widget.plan.id, planTitle: widget.plan.title));
              },
              color: AppColors.accentColor,
              textColor: Colors.black,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ActionButton(
                    text: 'تعديل',
                    icon: Icons.edit_outlined,
                    onTap: () => controller.openEditPlanScreen(widget.plan),
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ActionButton(
                    text: 'حذف',
                    icon: Icons.delete_outline,
                    onTap: () => controller.deletePlan(widget.plan.id),
                    color: Colors.redAccent.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============== ويدجتات مساعدة للتصميم المبهر ==============

class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key});

  @override
  Widget build(BuildContext context) {
    // استخدام PlayAnimation وهو أبسط ويدجت للأنيميشن المستمر
    return MirrorAnimationBuilder<Color?>(
      tween: ColorTween(
          begin: Colors.blue.withOpacity(0.3),
          end: Colors.purple.withOpacity(0.3)),
      duration: const Duration(seconds: 4),
      builder: (context, value, child) {
        // value هو اللون المتحرك
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                value ?? Colors.blue.withOpacity(0.3), // اللون المتحرك
                Colors.teal.withOpacity(0.3) // لون ثابت
              ],
              center: Alignment.topLeft,
              radius: 1.5,
            ),
          ),
        );
      },
    );
  }
}

// ويدجت الزر التفاعلي
class ActionButton extends StatefulWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color? textColor;

  const ActionButton({super.key, required this.text, required this.icon, required this.onTap, required this.color, this.textColor});

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _isHovering = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                if (_isHovering)
                  BoxShadow(
                    color: widget.color.withOpacity(0.5),
                    blurRadius: 15,
                    spreadRadius: 2,
                  )
              ]
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 20, color: widget.textColor ?? Colors.white),
              const SizedBox(width: 8),
              Text(widget.text, style: TextStyle(color: widget.textColor ?? Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}

