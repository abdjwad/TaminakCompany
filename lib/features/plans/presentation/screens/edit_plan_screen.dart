import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../data/models/plan_model.dart';

import '../../../../data/services/api_service .dart';
import '../../../../data/shared/app_data.dart';
import '../controllers/EditPlanController.dart';
import 'my_plans_screen.dart';

class EditPlanScreen extends StatelessWidget {
  final PlanModel planToEdit;

  const EditPlanScreen({Key? key, required this.planToEdit}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final EditPlanController controller = Get.put(
      EditPlanController(Get.find<ApiService>(), planToEdit: planToEdit),
    );

    return Theme(
      data: ThemeData(
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
        brightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          title: Text('تعديل خطة: ${planToEdit.title}'),
          backgroundColor: AppColors.backgroundColor.withOpacity(0.8),
          elevation: 0,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('تعديل السعر', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: controller.priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'السعر الجديد',
                  prefixIcon: const Icon(Icons.monetization_on_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 30),
              Text('تعديل الفئات', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Obx(() => Wrap(
                spacing: 12.0,
                runSpacing: 12.0,
                // ===> التعديل هنا <===
                children: AppData.availableCategories.map((category) {
                  final bool isSelected = controller.selectedCategoryIds.contains(category['id']);
                  return ChoiceChip(
                    label: Text(category['name']),
                    selected: isSelected,
                    onSelected: (selected) => controller.toggleCategory(category['id']),
                    // ...
                  );
                }).toList(),
              )),
              const SizedBox(height: 50),
              Obx(() => SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: controller.isProcessing.value
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white))
                      : const Icon(Icons.save_outlined),
                  label: Text(controller.isProcessing.value ? 'جاري الحفظ...' : 'حفظ التعديلات'),
                  onPressed: controller.isProcessing.value ? null : () => controller.submitPlanUpdate(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}