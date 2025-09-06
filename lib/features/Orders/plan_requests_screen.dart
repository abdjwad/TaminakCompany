import 'package:comptaminak/features/Orders/plan_requests_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/plan_request_model.dart';

// --- لوحة الألوان الموحدة ---
class AppColors {
  static const Color background = Color(0xFF101010);
  static const Color primaryText = Colors.white;
  static const Color secondaryText = Color(0xFF888888);
  static const Color accent = Color(0xFFF0B90B); // الذهبي
  static const Color cardBackground = Color(0xFF1A1A1A);
  static const Color divider = Color(0xFF2C2C2C);
}

class PlanRequestsScreen extends GetView<PlanRequestsController> {
  const PlanRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme.apply(
          bodyColor: AppColors.primaryText,
          displayColor: AppColors.primaryText,
        )),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          foregroundColor: AppColors.primaryText,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.cardBackground,
          hintStyle: const TextStyle(color: AppColors.secondaryText),
          prefixIconColor: AppColors.secondaryText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardBackground,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        dividerColor: AppColors.divider,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('طلبات الخطط'),
          actions: [
            // إضافة زر التحديث هنا
            Obx(
                  () => IconButton(
                // إذا كان في حالة تحميل، لا تفعل شيئاً عند الضغط
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.fetchPlanRequests(),
                icon: controller.isLoading.value
                // إذا كان يحمل، أظهر مؤشر تحميل صغير
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.accent,
                  ),
                )
                // إذا لم يكن يحمل، أظهر أيقونة التحديث
                    : const Icon(Icons.refresh_rounded),
                tooltip: 'تحديث',
              ),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () => controller.fetchPlanRequests(),
          color: AppColors.accent,
          child: Column(
            children: [
              _buildSearchAndFilterBar(),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                  }
                  if (controller.errorMessage.value.isNotEmpty) {
                    return Center(child: Text('خطأ: ${controller.errorMessage.value}'));
                  }
                  if (controller.filteredRequests.isEmpty) {
                    return const Center(child: Text('لا توجد طلبات.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: controller.filteredRequests.length,
                    itemBuilder: (context, index) {
                      final request = controller.filteredRequests[index];
                      return FadeInUp(
                        delay: Duration(milliseconds: 50 * index),
                        child: PlanRequestCard(request: request),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.searchController,
              onChanged: (value) => controller.filterAndSearchRequests(),
              style: const TextStyle(color: AppColors.primaryText),
              decoration: const InputDecoration(
                hintText: 'ابحث بالاسم أو الخطة...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Obx(
                  () => DropdownButton<String>(
                value: controller.selectedStatus.value,
                onChanged: (value) {
                  if (value != null) controller.filterAndSearchRequests(status: value);
                },
                items: controller.statusOptions.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(translateStatus(status)),
                  );
                }).toList(),
                underline: const SizedBox.shrink(),
                icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.secondaryText),
                dropdownColor: AppColors.cardBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ويدجت بطاقة طلب الخطة
class PlanRequestCard extends StatelessWidget {
  final PlanRequestModel request;
  const PlanRequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showRequestDetails(context, request),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(request.plan.title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent, fontSize: 16), overflow: TextOverflow.ellipsis)),
                  StatusChip(status: request.status),
                ],
              ),
              const Divider(height: 24),
              _buildInfoRow(Icons.person_outline, 'المستخدم', request.user.name),
              _buildInfoRow(Icons.calendar_today_outlined, 'تاريخ الطلب', DateFormat('yyyy/MM/dd', 'ar').format(request.createdAt)),
            ],
          ),
        ),
      ),
    );
  }

  void _showRequestDetails(BuildContext context, PlanRequestModel request) {
    final PlanRequestsController controller = Get.find();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(top: BorderSide(color: AppColors.accent, width: 2))
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('تفاصيل طلب: ${request.plan.title}', style: Get.textTheme.headlineSmall?.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              Text("معلومات العميل", style: Get.textTheme.titleMedium?.copyWith(color: AppColors.secondaryText)),
              const Divider(height: 16),
              _buildInfoRow(Icons.person, 'اسم العميل', request.user.name),
              _buildInfoRow(Icons.email, 'بريد العميل', request.user.email),
              _buildInfoRow(Icons.phone, 'هاتف العميل', request.user.phoneNumber),
              const SizedBox(height: 20),

              Text("بيانات الفورم المقدم", style: Get.textTheme.titleMedium?.copyWith(color: AppColors.secondaryText)),
              const Divider(height: 16),
              ...request.submittedForm.entries.map((entry) {
                return _buildInfoRow(Icons.article_outlined, entry.key, entry.value.toString());
              }).toList(),
              const SizedBox(height: 20),

              Row(children: [const Text('الحالة:', style: TextStyle(color: AppColors.secondaryText)), const SizedBox(width: 8), StatusChip(status: request.status)]),
              const SizedBox(height: 30),

              if (request.status == 'pending')
                Obx(
                      () => controller.isProcessingAction.value
                      ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                      : Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('قبول'),
                          onPressed: () => controller.approveRequest(request.id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('رفض'),
                          // --- تفعيل الدالة هنا ---
                          onPressed: () => controller.rejectRequest(request.id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.secondaryText),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(color: AppColors.secondaryText)),
          Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.primaryText),
              )
          ),
        ],
      ),
    );
  }
}

// ويدجت حالة الطلب بتصميم جديد (معاد استخدامه)
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    switch (status) {
      case 'pending': chipColor = AppColors.accent; break;
      case 'approved': chipColor = Colors.green; break;
      case 'rejected': chipColor = Colors.redAccent; break;
      default: chipColor = AppColors.secondaryText;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: chipColor, width: 1),
      ),
      child: Text(
          translateStatus(status),
          style: TextStyle(color: chipColor, fontWeight: FontWeight.bold, fontSize: 12)
      ),
    );
  }
}

// دالة الترجمة (معاد استخدامها)
String translateStatus(String status) {
  switch (status) {
    case 'pending': return 'جديد';
    case 'approved': return 'مقبول';
    case 'rejected': return 'مرفوض';
    case 'الكل': return 'الكل';
    default: return 'غير معروف';
  }
}