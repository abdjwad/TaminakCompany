import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../controllers/profile_controller.dart';
// استيراد ProfileScreen للوصول إلى ثوابت الألوان (Colors Constants)
import 'profile_screen.dart';

class EditProfileSheet extends GetView<ProfileController> {
  const EditProfileSheet({super.key});

  @override
  Widget build(BuildContext context) {
    // استخدام نفس الخط من الشاشة الرئيسية للحفاظ على التناسق البصري
    final textTheme = GoogleFonts.tajawalTextTheme(Theme.of(context).textTheme);

    return Theme(
      data: ThemeData(textTheme: textTheme, brightness: Brightness.dark),
      // استخدام LayoutBuilder لضمان أن الرسوم المتحركة تعمل بشكل صحيح عند الفتح
      child: LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.9),
              // Padding ليترك مساحة للوحة المفاتيح عند ظهورها
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: ProfileScreen.backgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                border: Border(top: BorderSide(color: ProfileScreen.accentColor, width: 1.5)),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. مقبض السحب (لإعطاء إيحاء بصري للمستخدم)
                      Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 2. العنوان
                      Text(
                        'تعديل الملف الشخصي',
                        style: textTheme.headlineSmall?.copyWith(
                          color: ProfileScreen.primaryTextColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Divider(color: Colors.white.withOpacity(0.1)),
                      const SizedBox(height: 20),

                      // 3. حقول الإدخال الأنيقة
                      _StyledTextField(
                        controller: controller.nameController,
                        hint: 'اسم الشركة',
                        icon: Icons.business_center_outlined,
                      ),
                      _StyledTextField(
                        controller: controller.phoneController,
                        hint: 'رقم الهاتف',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      _StyledTextField(
                        controller: controller.addressController,
                        hint: 'العنوان',
                        icon: Icons.location_on_outlined,
                      ),
                      _StyledTextField(
                        controller: controller.bioController,
                        hint: 'النبذة التعريفية',
                        icon: Icons.info_outline,
                        maxLines: 4,
                      ),
                      const SizedBox(height: 30),

                      // 4. زر الحفظ الديناميكي
                      _SaveChangesButton(
                        isUpdating: controller.isUpdating,
                        onTap: () => controller.updateProfile(),
                      ),
                      const SizedBox(height: 20),
                    ],
                    // تطبيق أنيميشن دخول على كل المحتوى داخل النافذة
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
                ),
              ),
            );
          }
      ),
    );
  }
}

// =======================================================
// --- ويدجت حقل الإدخال المصمم خصيصًا لهذه النافذة ---
// =======================================================
class _StyledTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;

  const _StyledTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  State<_StyledTextField> createState() => _StyledTextFieldState();
}

class _StyledTextFieldState extends State<_StyledTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) {
        setState(() {
          _isFocused = _focusNode.hasFocus;
        });
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: _isFocused
                ? ProfileScreen.accentColor
                : Colors.white.withOpacity(0.2),
            width: _isFocused ? 1.5 : 1,
          ),
          boxShadow: _isFocused ? [
            BoxShadow(
              color: ProfileScreen.accentColor.withOpacity(0.2),
              blurRadius: 8,
            ),
          ] : [],
        ),
        child: TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          maxLines: widget.maxLines,
          keyboardType: widget.keyboardType,
          style: const TextStyle(color: ProfileScreen.primaryTextColor),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: ProfileScreen.secondaryTextColor),
            prefixIcon: Icon(
              widget.icon,
              size: 20,
              color: _isFocused
                  ? ProfileScreen.accentColor
                  : ProfileScreen.secondaryTextColor,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          ),
        ),
      ),
    );
  }
}

// =========================================================
// --- ويدجت زر حفظ التعديلات مع أنيميشن التحميل ---
// =========================================================
class _SaveChangesButton extends StatelessWidget {
  final RxBool isUpdating;
  final VoidCallback onTap;

  const _SaveChangesButton({required this.isUpdating, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => GestureDetector(
        onTap: isUpdating.value ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          height: 55,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ProfileScreen.accentColor, Color(0xFFB8860B)], // Gold to Darker Gold
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: ProfileScreen.accentColor.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Center(
            // استخدام AnimatedSwitcher للانتقال بسلاسة بين النص ومؤشر التحميل
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: isUpdating.value
                  ? const SizedBox( // عرض مؤشر التحميل
                key: ValueKey('loader'),
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: ProfileScreen.backgroundColor,
                  strokeWidth: 2.5,
                ),
              )
                  : Row( // عرض النص والأيقونة
                key: const ValueKey('text'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.save_as_outlined, color: ProfileScreen.backgroundColor),
                  const SizedBox(width: 12),
                  Text(
                    "حفظ التعديلات",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: ProfileScreen.backgroundColor,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}