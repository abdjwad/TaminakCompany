import 'package:comptaminak/features/Orders/plan_requests_controller.dart';
import 'package:comptaminak/features/Orders/plan_requests_list_controller.dart';
import 'package:comptaminak/features/Orders/plan_requests_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/plan_request_model.dart';

class PlanRequestsListScreen extends StatelessWidget {
  final int planId;
  final String planTitle;
  const PlanRequestsListScreen({super.key, required this.planId, required this.planTitle});

  @override
  Widget build(BuildContext context) {
    final PlanRequestsListController controller = Get.put(
      PlanRequestsListController(Get.find(), planId: planId, planTitle: planTitle),
      tag: planId.toString(),
    );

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
          title: Text('طلبات خطة: $planTitle', style: const TextStyle(fontSize: 18)),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator(color: AppColors.accent));
          }
          if (controller.errorMessage.value.isNotEmpty) {
            return Center(child: Text('خطأ: ${controller.errorMessage.value}'));
          }
          if (controller.requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inbox_outlined, size: 80, color: AppColors.secondaryText),
                  const SizedBox(height: 16),
                  Text('لا توجد طلبات لهذه الخطة بعد.', style: TextStyle(color: AppColors.secondaryText, fontSize: 16)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.requests.length,
            itemBuilder: (context, index) {
              final request = controller.requests[index];
              return FadeInUp(
                delay: Duration(milliseconds: 100 * (index + 1)),
                child: PlanRequestCard(request: request),
              );
            },
          );
        }),
      ),
    );
  }
}

// ============== ويدجتات العرض الجديدة ==============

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.accent.withOpacity(0.1),
                    // يمكنك هنا عرض صورة المستخدم إذا كانت متوفرة
                    child: Text(
                      request.user.name.isNotEmpty ? request.user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.user.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryText),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          DateFormat.yMMMMd('ar').format(request.createdAt),
                          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusChip(status: request.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRequestDetails(BuildContext context, PlanRequestModel request) {
    final PlanRequestsController mainController = Get.find();

    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.8),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(top: BorderSide(color: AppColors.accent, width: 2))
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Text('تفاصيل طلب: ${request.plan.title}', style: Get.textTheme.headlineSmall?.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("معلومات العميل"),
                    _buildInfoRow(Icons.person, 'اسم العميل', request.user.name),
                    _buildInfoRow(Icons.email, 'بريد العميل', request.user.email),
                    _buildInfoRow(Icons.phone, 'هاتف العميل', request.user.phoneNumber),
                    const SizedBox(height: 20),

                    _buildSectionTitle("بيانات الفورم المقدم"),
                    ...request.submittedForm.entries.map((entry) {
                      return _buildInfoRow(Icons.article_outlined, entry.key.replaceAll('_', ' ').capitalizeFirst!, entry.value.toString());
                    }).toList(),
                    const SizedBox(height: 20),

                    _buildSectionTitle("حالة الطلب"),
                    StatusChip(status: request.status),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            if (request.status == 'pending')
              Obx(
                    () => mainController.isProcessingAction.value
                    ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                    : Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('قبول'),
                        onPressed: () {
                          // استدعاء الدالة من الـ Controller الرئيسي
                          mainController.approveRequest(request.id).then((_) {
                            // بعد النجاح، قم بتحديث قائمة هذه الصفحة
                            final PlanRequestsListController specificController = Get.find(tag: request.planId.toString());
                            specificController.fetchRequests();
                          });
                        },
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
                        onPressed: () {
                          mainController.rejectRequest(request.id).then((_) {
                            // بعد النجاح، قم بتحديث قائمة هذه الصفحة
                            final PlanRequestsListController specificController = Get.find(tag: request.planId.toString());
                            specificController.fetchRequests();
                          });
                        },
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
            // ===============================================
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: Get.textTheme.titleMedium?.copyWith(color: AppColors.secondaryText)),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.secondaryText),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.primaryText, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}