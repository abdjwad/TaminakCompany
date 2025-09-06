// ملف: lib/presentation/widgets/common_widgets.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart'; // قد تحتاج لهذا إذا كنت تستخدمه داخل الويدجت

class AppColors {
  static const Color backgroundColor = Color(0xFF121212);
  static const Color primaryTextColor = Colors.white;
  static const Color secondaryTextColor = Colors.white70;
  static const Color accentColor = Color(0xFFF0B90B);
  static const Color cardColor = Color(0xFF1A2135);

}

// =============================================================
// 1. ويدجت حقل الإدخال (أصبحت عامة)
// =============================================================
class StyledTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const StyledTextField({
    Key? key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
  }) : super(key: key);

  @override
  State<StyledTextField> createState() => _StyledTextFieldState();
}

class _StyledTextFieldState extends State<StyledTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() => _isFocused = _focusNode.hasFocus));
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
            color: _isFocused ? AppColors.accentColor : Colors.white.withOpacity(0.2),
            width: _isFocused ? 1.5 : 1,
          ),
          boxShadow: _isFocused ? [BoxShadow(color: AppColors.accentColor.withOpacity(0.2), blurRadius: 8)] : [],
        ),
        child: TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          maxLines: widget.maxLines,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          style: const TextStyle(color: AppColors.primaryTextColor),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: AppColors.secondaryTextColor),
            prefixIcon: Icon(
              widget.icon,
              size: 20,
              color: _isFocused ? AppColors.accentColor : AppColors.secondaryTextColor,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// 2. ويدجت زر الإرسال (أصبحت عامة ومعدلة)
// =============================================================
class SubmitButton extends StatelessWidget {
  final RxBool isLoading;
  final VoidCallback onTap;
  final String buttonText; // <-- إضافة جديدة
  final IconData icon;      // <-- إضافة جديدة

  const SubmitButton({
    Key? key,
    required this.isLoading,
    required this.onTap,
    this.buttonText = "إرسال", // قيمة افتراضية
    this.icon = Icons.add_task_outlined, // أيقونة افتراضية
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => GestureDetector(
        onTap: isLoading.value ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          height: 55,
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.accentColor, Color(0xFFB8860B)],
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: AppColors.accentColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isLoading.value
                  ? const SizedBox(key: ValueKey('loader'), width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.backgroundColor, strokeWidth: 2.5))
                  : Row(
                key: ValueKey(buttonText), // استخدام النص كمفتاح
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: AppColors.backgroundColor),
                  const SizedBox(width: 12),
                  Text(
                      buttonText, // استخدام النص المخصص
                      style: const TextStyle(color: AppColors.backgroundColor, fontWeight: FontWeight.bold, fontSize: 16)
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}