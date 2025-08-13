import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../widgets/common_widgets.dart';
import 'CreateOfferController.dart';

class CreateOfferScreen extends GetView<CreateOfferController> {
  const CreateOfferScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء عرض جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. القائمة المنسدلة لاختيار الخطة
              _buildSectionTitle('اختر الخطة', Icons.assignment_outlined),
              Obx(() {
                if (controller.isPlansLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.availablePlans.isEmpty) {
                  return const Center(
                    child: Text('لا يوجد خطط متاحة لإنشاء عروض عليها.'),
                  );
                }
                return DropdownButtonFormField<int>(
                  value: controller.selectedPlanId.value,
                  hint: const Text('اختر خطة من القائمة...'),
                  items: controller.availablePlans.map((plan) {
                    return DropdownMenuItem<int>(
                      value: plan.id,
                      child: Text(plan.title),
                    );
                  }).toList(),
                  onChanged: (value) => controller.selectPlan(value),
                  validator: (value) =>
                      value == null ? 'هذا الحقل مطلوب' : null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                );
              }),
              const SizedBox(height: 20),

              _buildSectionTitle('تفاصيل العرض', Icons.discount_outlined),
              _StyledTextField(
                // افترض أن هذا Widget متاح
                controller: controller.percentController,
                hint: 'نسبة الخصم (مثال: 30)',
                icon: Icons.percent,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],

                validator: (v) {
                  if (v == null || v.isEmpty) return 'مطلوب';
                  if (int.tryParse(v) == null) return 'أدخل رقمًا صحيحًا';
                  return null;
                },
              ),
              _StyledTextField(
                controller: controller.descriptionController,
                hint: 'وصف العرض...',
                icon: Icons.notes,
                maxLines: 4,
                inputFormatters: [],

                validator: (v) => (v == null || v.isEmpty) ? 'مطلوب' : null,
              ),
              const SizedBox(height: 20),

              // 3. منتقي الصور
              _buildSectionTitle('صورة العرض', Icons.image_outlined),
              _buildImagePicker(),
              // <-- يمكنك إعادة استخدام نفس الـ Widget من شاشة إنشاء خطة
              const SizedBox(height: 40),

              _SubmitButton(
                isLoading: controller.isLoading,
                onTap: controller.submitOffer,
              ),
            ],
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
            style: Theme.of(
              Get.context!,
            ).textTheme.titleLarge?.copyWith(color: AppColors.primaryTextColor),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: () => controller.pickImage(),
      child: Obx(
        () => AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: controller.selectedImage.value == null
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
                        Icon(
                          Icons.add_a_photo_outlined,
                          color: AppColors.secondaryTextColor,
                          size: 40,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'انقر هنا لإضافة صورة',
                          style: TextStyle(color: AppColors.secondaryTextColor),
                        ),
                      ],
                    ),
                  ),
                )
              : ClipRRect(
                  key: ValueKey(controller.selectedImage.value!.path),
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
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
}

class _SubmitButton extends StatelessWidget {
  final RxBool isLoading;
  final VoidCallback onTap;

  const _SubmitButton({Key? key, required this.isLoading, required this.onTap})
    : super(key: key);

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
            boxShadow: [
              BoxShadow(
                color: AppColors.accentColor.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isLoading.value
                  ? const SizedBox(
                      key: ValueKey('loader'),
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: AppColors.backgroundColor,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Row(
                      key: ValueKey('text'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_task_outlined,
                          color: AppColors.backgroundColor,
                        ),
                        SizedBox(width: 12),
                        Text(
                          "إنشاء الخطة",
                          style: TextStyle(
                            color: AppColors.backgroundColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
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

class _StyledTextField extends StatefulWidget {
  final TextEditingController controller;
  final List<TextInputFormatter> inputFormatters; // <-- ليس Nullable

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
    required this.inputFormatters, // <-- أصبح إلزاميًا (required)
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
    _focusNode.addListener(
      () => setState(() => _isFocused = _focusNode.hasFocus),
    );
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
                ? AppColors.accentColor
                : Colors.white.withOpacity(0.2),
            width: _isFocused ? 1.5 : 1,
          ),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: AppColors.accentColor.withOpacity(0.2),
                    blurRadius: 8,
                  ),
                ]
              : [],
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
              color: _isFocused
                  ? AppColors.accentColor
                  : AppColors.secondaryTextColor,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 12,
            ),
          ),
        ),
      ),
    );
  }
}
