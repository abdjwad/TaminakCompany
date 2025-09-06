import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../data/models/rate_model.dart';
import '../controllers/profile_controller.dart';
import '../../../../data/models/CompanyProfileModel.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  static const Color primaryTextColor = Color(0xFFE0E0E0);
  static const Color secondaryTextColor = Color(0xFF9E9E9E);
  static const Color accentColor = Color(0xFFD4AF37); // ذهبي/برونزي
  static const Color backgroundColor = Color(0xFF0A192F); // أزرق ليلي

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.tajawalTextTheme(Theme.of(context).textTheme);

    return Theme(
      data: ThemeData(textTheme: textTheme),
      child: Scaffold(
        backgroundColor: backgroundColor,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text( "الملف التعريفي", style: textTheme.titleLarge?.copyWith(color: primaryTextColor)),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            const CalmAnimatedBackground(),
            Obx(() {
              if (controller.isLoading.value && controller.profile.value == null) {
                return const Center(child: CircularProgressIndicator(color: accentColor));
              }
              if (controller.errorMessage.value.isNotEmpty) {
                return Center(child: Text('خطأ: ${controller.errorMessage.value}', style: const TextStyle(color: secondaryTextColor)));
              }
              if (controller.profile.value == null) {
                return const Center(child: Text('لم يتم العثور على بيانات.', style: TextStyle(color: secondaryTextColor)));
              }
              return _buildProfileBody(controller.profile.value!);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileBody(CompanyProfileModel profile) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 30),
            _ProfileHeader(profile: profile),
            const SizedBox(height: 24),
            _StatsSection(profile: profile),
            const SizedBox(height: 30),
            const SizedBox(height: 30),

            _buildRatingsSection(),
            Obx(
                  () => ReorderableListView.builder(
                buildDefaultDragHandles: false, // لتعطيل المقابض الافتراضية
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.infoCardsList.length,
                onReorder: controller.reorderInfoCards,
                itemBuilder: (context, index) {
                  final cardData = controller.infoCardsList[index];
                  return ReorderableDragStartListener(
                    key: ValueKey(cardData['id']),
                    index: index,
                    child: _InfoCard(
                      icon: cardData['icon'],
                      label: cardData['label'],
                      value: cardData['value'],
                    ),
                  );
                },
                proxyDecorator: (widget, index, animation) {
                  return AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) {
                      final animValue = Curves.easeInOut.transform(animation.value);
                      final elevation = lerpDouble(0, 15, animValue)!;
                      final scale = lerpDouble(1, 1.05, animValue)!;
                      return Material(
                        elevation: elevation,
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(15),
                        child: Transform.scale(scale: scale, child: widget),
                      );
                    },
                    child: widget,
                  );
                },
              ),
            ),

            const SizedBox(height: 30),
            _EditProfileButton(
              onTap: () => controller.openEditProfileDialog(),
            ),
            const SizedBox(height: 40),
          ],
        ).animate().fadeIn(duration: 800.ms, curve: Curves.easeOutCubic).slideY(begin: 0.3),
      ),
    );
  }
  Widget _buildRatingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "أحدث التقييمات",
          style: Get.textTheme.titleLarge?.copyWith(color: ProfileScreen.primaryTextColor),
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.isRatesLoading.value) {
            return const Center(child: CircularProgressIndicator(color: ProfileScreen.accentColor));
          }
          if (controller.ratesErrorMessage.value.isNotEmpty) {
            return Text('خطأ في جلب التقييمات: ${controller.ratesErrorMessage.value}');
          }
          if (controller.ratesList.isEmpty) {
            return const Text('لا توجد تقييمات حتى الآن.', style: TextStyle(color: ProfileScreen.secondaryTextColor));
          }
          // استخدام ListView.builder لعرض قائمة التقييمات
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.ratesList.length,
            separatorBuilder: (context, index) => const Divider(color: Colors.white12, height: 24),
            itemBuilder: (context, index) {
              final rate = controller.ratesList[index];
              return _RateCard(rate: rate)
                  .animate()
                  .fadeIn(delay: (100 * index).ms)
                  .slideX(begin: -0.1);
            },
          );
        }),
      ],
    );
  }
}


// ===== ويدجت الخلفية الهادئة =====
class CalmAnimatedBackground extends StatefulWidget {
  const CalmAnimatedBackground({super.key});

  @override
  State<CalmAnimatedBackground> createState() => _CalmAnimatedBackgroundState();
}

class _CalmAnimatedBackgroundState extends State<CalmAnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            // دوائر ضوئية ناعمة تتحرك ببطء
            _buildLightBlob(
              color: ProfileScreen.accentColor.withOpacity(0.1),
              size: 400,
              alignment: Alignment(
                math.sin(_controller.value * 2 * math.pi) * 0.7,
                math.cos(_controller.value * 2 * math.pi) * 0.7 - 0.5,
              ),
            ),
            _buildLightBlob(
              color: Colors.blue.withOpacity(0.08),
              size: 500,
              alignment: Alignment(
                math.cos((_controller.value + 0.5) * 2 * math.pi) * 0.8,
                math.sin((_controller.value + 0.5) * 2 * math.pi) * 0.8 + 0.3,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLightBlob({required Color color, required double size, required Alignment alignment}) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withOpacity(0.0)],
          ),
        ),
      ),
    );
  }
}

// ===== ويدجت رأس الصفحة (الصورة والاسم والنبذة) =====
class _ProfileHeader extends StatelessWidget {
  final CompanyProfileModel profile;
  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    final String fullImageUrl = profile.fullImageUrl;
    final bool hasValidImage = Uri.tryParse(fullImageUrl)?.hasAuthority ?? false;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: ProfileScreen.accentColor.withOpacity(0.5), width: 2),
          ),
          child: CircleAvatar(
            radius: 60,

            backgroundImage: hasValidImage ? NetworkImage(fullImageUrl) : null,
            backgroundColor: ProfileScreen.backgroundColor.withOpacity(0.5),
            child: !(Uri.tryParse(profile.imageUrl)?.hasAuthority ?? false)
                ? const Icon(Icons.shield_outlined, size: 50, color: ProfileScreen.secondaryTextColor)
                : null,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: ProfileScreen.primaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            profile.bio,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: ProfileScreen.secondaryTextColor,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

// ===== ويدجت قسم الإحصائيات =====
class _StatsSection extends StatelessWidget {
  final CompanyProfileModel profile;
  const _StatsSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    // استخراج السنة من تاريخ الإنشاء
    final year = DateTime.tryParse(profile.createdAt)?.year.toString() ?? 'N/A';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatPill(
            icon: Icons.star_border,
            label: "متوسط التقييم",
            value: profile.averageRate?.toStringAsFixed(1) ?? 'N/A',
          ),
          _StatPill(
            icon: Icons.calendar_today_outlined,
            label: "سنة التأسيس",
            value: year,
          ),
          _StarRatingIndicator(
            label: "تقييمك",
            rating: profile.userRate ?? 0,
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatPill({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: ProfileScreen.accentColor, size: 18),
            const SizedBox(width: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ProfileScreen.primaryTextColor)),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ProfileScreen.secondaryTextColor)),
      ],
    );
  }
}

class _StarRatingIndicator extends StatelessWidget {
  final String label;
  final int rating;
  const _StarRatingIndicator({required this.label, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return Icon(
              index < rating ? Icons.star : Icons.star_border,
              color: ProfileScreen.accentColor,
              size: 20,
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ProfileScreen.secondaryTextColor)),
      ],
    );
  }
}

// ===== ويدجت بطاقة المعلومات الأنيقة =====
class _InfoCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  State<_InfoCard> createState() => _InfoCardState();
}

class _InfoCardState extends State<_InfoCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isHovered ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _isHovered ? ProfileScreen.accentColor.withOpacity(0.7) : Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(widget.icon, color: ProfileScreen.accentColor, size: 24),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ProfileScreen.secondaryTextColor)),
                  const SizedBox(height: 4),
                  Text(widget.value, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: ProfileScreen.primaryTextColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ===== ويدجت زر التعديل الاحترافي =====
class _EditProfileButton extends StatefulWidget {
  final VoidCallback onTap;
  const _EditProfileButton({required this.onTap});

  @override
  State<_EditProfileButton> createState() => _EditProfileButtonState();
}

class _EditProfileButtonState extends State<_EditProfileButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ProfileScreen.accentColor, Color(0xFFB8860B)], // Gold to Darker Gold
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: _isHovered ? [
              BoxShadow(
                color: ProfileScreen.accentColor.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              )
            ] : [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.edit_outlined, color: ProfileScreen.backgroundColor, size: 20),
              const SizedBox(width: 12),
              Text(
                "تعديل الملف الشخصي",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ProfileScreen.backgroundColor,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ====> ويدجت جديدة لعرض بطاقة تقييم واحدة <====
class _RateCard extends StatelessWidget {
  final RateModel rate;
  const _RateCard({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: ProfileScreen.accentColor.withOpacity(0.2),
            child: Text(
              rate.user.name.isNotEmpty ? rate.user.name[0].toUpperCase() : 'U',
              style: const TextStyle(color: ProfileScreen.accentColor, fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rate.user.name,
                  style: const TextStyle(
                    color: ProfileScreen.primaryTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                // عرض النجوم
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < rate.rateValue ? Icons.star : Icons.star_border,
                      color: ProfileScreen.accentColor,
                      size: 18,
                    );
                  }),
                ),
              ],
            ),
          ),
          // عرض التاريخ (يمكن تنسيقه بشكل أفضل لاحقاً)
          Text(
            rate.createdAt.split('T').first, // عرض التاريخ فقط
            style: const TextStyle(color: ProfileScreen.secondaryTextColor, fontSize: 12),
          ),
        ],
      ),
    );
  }}