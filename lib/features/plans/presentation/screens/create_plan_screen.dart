import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:dotted_border/dotted_border.dart';
import '../controllers/create_plan_controller.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Import kIsWeb

class AppColors {
  static const Color backgroundColor = Color(0xFF121212);
  static const Color primaryTextColor = Colors.white;
  static const Color secondaryTextColor = Colors.white70;
  static const Color accentColor = Color(0xFFF0B90B);
}


class CreatePlanScreen extends GetView<CreatePlanController> {
  const CreatePlanScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.backgroundColor,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.backgroundColor.withOpacity(0.8),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(color: AppColors.primaryTextColor, fontWeight: FontWeight.bold),
          iconTheme: const IconThemeData(color: AppColors.primaryTextColor),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إنشاء خطة تأمين جديدة'),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('تفاصيل الخطة', Icons.edit_note),
                _StyledTextField(
                  controller: controller.titleController,
                  hint: 'عنوان الخطة (مثال: تأمين شامل للسيارات)',
                  icon: Icons.title,
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                _StyledTextField(
                  controller: controller.descriptionController,
                  hint: 'وصف الخطة والمميزات...',
                  icon: Icons.notes,
                  maxLines: 5,
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                _StyledTextField(
                  controller: controller.priceController,
                  hint: 'السعر (بالعملة المحلية)',
                  icon: Icons.monetization_on_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'هذا الحقل مطلوب';
                    if (double.tryParse(value) == null) return 'الرجاء إدخال رقم صحيح';
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                _buildSectionTitle('صورة الخطة (اختياري)', Icons.image_outlined),
                _buildImagePicker(),
                const SizedBox(height: 30),
                _buildSectionTitle('الحقول الإضافية (Form)', Icons.dynamic_form_outlined),
                _buildDynamicFormFields(),
                const SizedBox(height: 10),
                _buildAddFormFieldButton(),
                _buildSectionTitle('اختر الفئات', Icons.category_outlined),
                _buildCategoryChips(),
                const SizedBox(height: 40),
                _SubmitButton(
                  isLoading: controller.isLoading,
                  onTap: () => controller.submitPlan(),
                ),
              ],
            ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentColor, size: 22),
          const SizedBox(width: 10),
          Text(
            title,
            style: Theme.of(Get.context!).textTheme.titleLarge?.copyWith(
              color: AppColors.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDynamicFormFields() {
    return Obx(
          () => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.formFields.length,
        itemBuilder: (context, index) {
          final fieldController = controller.formFields[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 2,
                  child: _StyledTextField(
                    controller: fieldController.keyController,
                    hint: 'اسم الحقل',
                    icon: Icons.vpn_key_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: _StyledTextField(
                    controller: fieldController.valueController,
                    hint: 'القيمة',
                    icon: Icons.text_fields_outlined,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                  onPressed: () => controller.removeFormField(index),
                ),
              ],
            ).animate().fadeIn(),
          );
        },
      ),
    );
  }

  Widget _buildAddFormFieldButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => controller.addFormField(),
        icon: const Icon(Icons.add_circle_outline, color: AppColors.accentColor),
        label: const Text(
          'إضافة حقل جديد',
          style: TextStyle(color: AppColors.accentColor, fontWeight: FontWeight.bold),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: () => controller.pickImage(),
      child: Obx(
            () => AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: controller.selectedImageBytes.value == null && controller.selectedImage.value == null
              ? DottedBorder(
            borderType: BorderType.RRect,
            radius: const Radius.circular(15),
            color: AppColors.secondaryTextColor,
            strokeWidth: 1.5,
            dashPattern: const [6, 4],
            child: Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, color: AppColors.secondaryTextColor, size: 40),
                  SizedBox(height: 8),
                  Text('انقر هنا لإضافة صورة', style: TextStyle(color: AppColors.secondaryTextColor)),
                ],
              ),
            ),
          )
              : ClipRRect(
            // Use different keys for AnimatedSwitcher when content changes types
            key: ValueKey(kIsWeb ? controller.selectedImageBytes.value.hashCode : controller.selectedImage.value.hashCode),
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (kIsWeb && controller.selectedImageBytes.value != null)
                  Image.memory(
                    controller.selectedImageBytes.value!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                else if (controller.selectedImage.value != null)
                  Image.file(
                    controller.selectedImage.value!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.black.withOpacity(0.3),
                ),
                const Icon(Icons.edit, color: Colors.white70, size: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildCategoryChips() {
    return Obx(() {
      if (controller.isLoadingCategories.value) {
        return const Center(
            child: CircularProgressIndicator(color: AppColors.accentColor));
      }

      if (controller.categoryError.value != null) {
        return Center(
          child: Column(
            children: [
              const Icon(
                  Icons.error_outline, color: Colors.redAccent, size: 40),
              const SizedBox(height: 10),
              Text(
                'فشل تحميل الفئات',
                style: TextStyle(
                    color: Colors.redAccent.shade100, fontSize: 16),
              ),
              const SizedBox(height: 10),
              // يمكنك إضافة زر لإعادة المحاولة هنا
            ],
          ),
        );
      }

      if (controller.categories.isEmpty) {
        return const Center(
          child: Text('لا توجد فئات متاحة حالياً',
              style: TextStyle(color: AppColors.secondaryTextColor)),
        );
      }

      return Wrap(
        spacing: 12.0,
        runSpacing: 12.0,
        children: controller.categories.map((
            category) { // <-- التكرار على القائمة من الـ Controller
          final bool isSelected = controller.selectedCategoryIds.contains(
              category.id);
          return ChoiceChip(
            label: Text(category.title),
            // <-- استخدام category.title
            selected: isSelected,
            onSelected: (selected) {
              controller.toggleCategory(category.id);
            },
            labelStyle: TextStyle(
              color: isSelected ? Colors.black : AppColors.primaryTextColor,
              fontWeight: FontWeight.bold,
            ),
            backgroundColor: Colors.white.withOpacity(0.1),
            selectedColor: AppColors.accentColor,
            avatar: isSelected ? const Icon(
                Icons.check_circle, color: Colors.black, size: 18) : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected ? AppColors.accentColor : Colors.white
                    .withOpacity(0.2),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          );
        }).toList(),
      );
    });
  }}





class _StyledTextField extends StatefulWidget {
  final TextEditingController controller;
  final List<TextInputFormatter>? inputFormatters; // 1. اجعله Nullable بإضافة '?'

  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _StyledTextField({
    Key? key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
    this.inputFormatters, // 2. قم بإزالة كلمة 'required' من هنا

  }) : super(key: key);

  @override
  State<_StyledTextField> createState() => _StyledTextFieldState();
}

class _StyledTextFieldState extends State<_StyledTextField> {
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
          inputFormatters: widget.inputFormatters, // 3. قم بتمريره هنا إلى TextFormField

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

class _SubmitButton extends StatelessWidget {
  final RxBool isLoading;
  final VoidCallback onTap;

  const _SubmitButton({
    Key? key,
    required this.isLoading,
    required this.onTap,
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
              key: ValueKey(isLoading.value), // Added key for AnimatedSwitcher
              child: isLoading.value
                  ? const SizedBox(key: ValueKey('loader'), width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.backgroundColor, strokeWidth: 2.5))
                  : const Row(
                key: ValueKey('text'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_task_outlined, color: AppColors.backgroundColor),
                  SizedBox(width: 12),
                  Text("إنشاء الخطة", style: TextStyle(color: AppColors.backgroundColor, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}