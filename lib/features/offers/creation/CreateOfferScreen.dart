import 'dart:ui';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'CreateOfferController.dart';
class AppColors {
  static const Color backgroundColor = Color(0xFF121212);
  static const Color cardColor = Color(0xFF1E1E1E);
  static const Color primaryTextColor = Colors.white;
  static const Color secondaryTextColor = Colors.white70;
  static const Color accentColor = Color(0xFFF0B90B);
  static const Color errorColor = Colors.redAccent;
}

class CreateOfferScreen extends GetView<CreateOfferController> {
  const CreateOfferScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.backgroundColor,
        primaryColor: AppColors.accentColor,
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme)
            .apply(bodyColor: AppColors.primaryTextColor),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.accentColor, width: 1.5),
          ),
          hintStyle: const TextStyle(color: AppColors.secondaryTextColor),
          fillColor: AppColors.cardColor.withOpacity(0.5),
          filled: true,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.accentColor,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('صياغة عرض جديد'),
          backgroundColor: AppColors.backgroundColor.withOpacity(0.8),
          elevation: 0,
          centerTitle: true,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(icon: Icons.assignment_turned_in_outlined, title: 'اختر الخطة المستهدفة'),
                _PlanDropdown(),
                const SizedBox(height: 30),

                _SectionTitle(icon: Icons.local_offer_outlined, title: 'تفاصيل العرض'),
                _StyledTextField(
                  controller: controller.percentController,
                  hint: 'نسبة الخصم',
                  icon: Icons.percent_rounded,
                  keyboardType: TextInputType.number,
                  suffix: const Text('%', style: TextStyle(color: AppColors.accentColor, fontSize: 18)),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'مطلوب';
                    final p = int.tryParse(v);
                    if (p == null) return 'رقم غير صالح';
                    if (p < 1 || p > 99) return 'بين 1 و 99';
                    return null;
                  },
                ),
                _StyledTextField(
                  controller: controller.descriptionController,
                  hint: 'وصف قصير وجذاب للعرض...',
                  icon: Icons.text_snippet_outlined,
                  maxLines: 4,
                  validator: (v) => (v == null || v.isEmpty) ? 'مطلوب' : null,
                ),
                const SizedBox(height: 30),

                _SectionTitle(icon: Icons.image_outlined, title: 'صورة العرض'),
                _ImagePickerWidget(),
                const SizedBox(height: 40),

                _SubmitButton(
                  isLoading: controller.isLoading,
                  onTap: controller.submitOffer,
                  text: 'نشر العرض',
                ),
              ],
            ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
          ),
        ),
      ),
    );
  }
}

// ============== ويدجتس منفصلة لتحسين التنظيم ==============

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentColor, size: 22),
          const SizedBox(width: 10),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _PlanDropdown extends GetView<CreateOfferController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isPlansLoading.value) {
        return Container(
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.cardColor.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
        );
      }
      if (controller.availablePlans.isEmpty) {
        return Container(
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.errorColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.errorColor.withOpacity(0.5)),
            ),
            child: const Text('لا يوجد خطط متاحة حالياً', style: TextStyle(color: AppColors.errorColor))
        );
      }
      return DropdownButtonFormField<int>(
        value: controller.selectedPlanId.value,
        hint: const Text('اختر خطة من القائمة...'),
        dropdownColor: AppColors.cardColor,
        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.accentColor),
        items: controller.availablePlans.map((plan) {
          return DropdownMenuItem<int>(
            value: plan.id,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(plan.fullImageUrl),
                  radius: 16,
                ),
                const SizedBox(width: 12),
                Text(plan.title),
              ],
            ),
          );
        }).toList(),
        onChanged: (value) => controller.selectPlan(value),
        validator: (value) => value == null ? 'يجب اختيار خطة' : null,
      );
    });
  }
}

class _StyledTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final Widget? suffix;

  const _StyledTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.suffix,
  });

  @override
  _StyledTextFieldState createState() => _StyledTextFieldState();
}

class _StyledTextFieldState extends State<_StyledTextField> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: widget.controller,
        maxLines: widget.maxLines,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        validator: widget.validator,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: Icon(widget.icon, size: 20, color: AppColors.secondaryTextColor),
          suffixIcon: widget.suffix != null ? Padding(padding: const EdgeInsets.only(right: 12.0), child: widget.suffix) : null,
        ),
      ),
    );
  }
}

class _ImagePickerWidget extends GetView<CreateOfferController> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.pickImage(),
      child: Obx(() => AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: controller.selectedImage.value == null
            ? _buildDottedBorder(context)
            : _buildImagePreview(),
      )),
    );
  }

  Widget _buildDottedBorder(BuildContext context) {
    return DottedBorder(
      borderType: BorderType.RRect,
      radius: const Radius.circular(15),
      color: AppColors.secondaryTextColor,
      strokeWidth: 1.5,
      dashPattern: const [6, 4],
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.cardColor.withOpacity(0.3),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_a_photo_outlined, color: AppColors.secondaryTextColor, size: 40),
            const SizedBox(height: 8),
            Text('انقر هنا لإضافة صورة جذابة للعرض', style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    final ImageProvider imageProvider;
    if (kIsWeb && controller.webImageBytes.value != null) {
      imageProvider = MemoryImage(controller.webImageBytes.value!);
    } else if (!kIsWeb && controller.selectedImage.value != null) {
      imageProvider = FileImage(controller.selectedImage.value!);
    } else {
      return _buildDottedBorder(Get.context!);
    }
    return ClipRRect(
      key: ValueKey(controller.selectedImage.value!.path),
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image(
            image: imageProvider, // <-- استخدام ImageProvider
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          // تأثير التعتيم والزجاجية
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
                child: Container(color: Colors.black.withOpacity(0.3)),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit, color: Colors.white70, size: 20),
                SizedBox(width: 8),
                Text('تغيير الصورة', style: TextStyle(color: Colors.white70)),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final RxBool isLoading;
  final VoidCallback onTap;
  final String text;

  const _SubmitButton({required this.isLoading, required this.onTap, required this.text});

  @override
  Widget build(BuildContext context) {
    return Obx(() => GestureDetector(
      onTap: isLoading.value ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.accentColor, Color(0xFFD4AF37)]),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentColor.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 5),
              )
            ]),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: ScaleTransition(scale: animation, child: child)),
            child: isLoading.value
                ? const SizedBox(
              key: ValueKey('loader'),
              width: 24, height: 24,
              child: CircularProgressIndicator(color: AppColors.backgroundColor, strokeWidth: 2.5),
            )
                : Row(
              key: const ValueKey('text'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.rocket_launch_outlined, color: AppColors.backgroundColor),
                const SizedBox(width: 12),
                Text(text, style: const TextStyle(color: AppColors.backgroundColor, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}