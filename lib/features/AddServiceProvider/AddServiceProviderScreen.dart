// أنشئ ملفاً جديداً وليكن: lib/features/service_providers/presentation/screens/add_sp_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:dotted_border/dotted_border.dart';

import '../../widgets/common_widgets.dart';
import '../plans/presentation/screens/create_plan_screen.dart' hide AppColors;
import 'AddServiceProviderController.dart';





class AddServiceProviderScreen extends GetView<AddServiceProviderController> {
  const AddServiceProviderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // حقن الكنترولر
    Get.lazyPut(() => AddServiceProviderController());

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
          title: const Text('إضافة مقدم خدمة جديد'),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('بيانات مقدم الخدمة', Icons.person_add_alt_1),
                StyledTextField(
                  controller: controller.nameController,
                  hint: 'اسم مقدم الخدمة (مثال: ورشة الأمانة)',
                  icon: Icons.business_center,
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                StyledTextField(
                  controller: controller.contactNumberController,
                  hint: 'رقم التواصل',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                StyledTextField(
                  controller: controller.locationController,
                  hint: 'الموقع (مثال: الرياض، حي الملز)',
                  icon: Icons.location_on_outlined,
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                const SizedBox(height: 30),
                _buildMapPickerButton(),
                const SizedBox(height: 30),
                _buildSectionTitle('صورة مقدم الخدمة (اختياري)', Icons.image_outlined),
                _buildImagePicker(),
                const SizedBox(height: 50),
                SubmitButton(
                  isLoading: controller.isLoading,
                  onTap: () => controller.submitServiceProvider(),
                  buttonText: "إضافة مقدم الخدمة", // تغيير نص الزر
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
  Widget _buildMapPickerButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: const Text('تحديد الموقع على الخريطة'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryTextColor,
            side: const BorderSide(color: AppColors.accentColor),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => controller.openMapSelectionScreen(),
        ),
        const SizedBox(height: 8),
        Obx(() {
          if (controller.selectedLatLng.value == null) {
            return const SizedBox.shrink();
          }
          return Text(
            'الإحداثيات المختارة: ${controller.selectedLatLng.value!.latitude.toStringAsFixed(4)}, ${controller.selectedLatLng.value!.longitude.toStringAsFixed(4)}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.secondaryTextColor, fontSize: 12),
          );
        }),
      ],
    );
  }
  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: () => controller.pickImage(),
      child: Obx(

            () {
              final bool hasImage = controller.selectedImageFile.value != null ||
                  controller.selectedImageBytes.value != null;
           return  AnimatedSwitcher(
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
                        Icon(Icons.add_a_photo_outlined, color: AppColors.secondaryTextColor, size: 40),
                        SizedBox(height: 8),
                        Text('انقر هنا لإضافة صورة', style: TextStyle(color: AppColors.secondaryTextColor)),
                      ],
                    ),
                  ),
                )
                    : ClipRRect(
                  key: ValueKey(hasImage),
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (kIsWeb)
                      // للويب: استخدم Image.memory
                        Image.memory(
                          controller.selectedImageBytes.value!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      else
                      // للجوال: استخدم Image.file
                        Image.file(
                          controller.selectedImageFile.value!,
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
              );
            }
      ),
    );
  }
}