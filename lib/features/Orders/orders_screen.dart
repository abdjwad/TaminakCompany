import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/OrderModel.dart';
import 'orders_controller.dart';

class AppColors {
  static const Color background = Color(0xFF101010);
  static const Color primaryText = Colors.white;
  static const Color secondaryText = Color(0xFF888888);
  static const Color accent = Color(0xFFF0B90B); // الذهبي
  static const Color cardBackground = Color(0xFF1A1A1A);
  static const Color divider = Color(0xFF2C2C2C);
}

class OrdersScreen extends GetView<OrdersController> {
  const OrdersScreen({super.key});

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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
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
        appBar: AppBar(title: const Text('سجل الطلبات')),
        body: RefreshIndicator(
          onRefresh: () => controller.fetchOrders(),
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
                  if (controller.filteredOrders.isEmpty) {
                    return const Center(child: Text('لا توجد طلبات.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: controller.filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = controller.filteredOrders[index];
                      return FadeInUp(
                        delay: Duration(milliseconds: 50 * index),
                        duration: const Duration(milliseconds: 400),
                        child: OrderCard(order: order),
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
              onChanged: (value) => controller.filterAndSearchOrders(),
              style: const TextStyle(color: AppColors.primaryText),
              decoration: const InputDecoration(
                hintText: 'ابحث عن طلب...',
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
                  if (value != null) controller.filterAndSearchOrders(status: value);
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

// ويدجت بطاقة الطلب بتصميم جديد
class OrderCard extends StatelessWidget {
  final OrderModel order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showOrderDetails(context, order),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      order.orderNumber,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent, fontSize: 16)
                  ),
                  StatusChip(status: order.status),
                ],
              ),
              const Divider(height: 24),
              _buildInfoRow(Icons.person_outline, 'العميل', order.user.name),
              _buildInfoRow(Icons.description_outlined, 'الخطة', order.plan.title),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoRow(Icons.calendar_today_outlined, 'التاريخ',
                      DateFormat('yyyy/MM/dd', 'ar').format(order.createdAt), small: true
                  ),
                  Text(
                    '${order.totalPrice.toStringAsFixed(2)} ر.س',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {bool small = false}) {
    return Row(
      children: [
        Icon(icon, size: small ? 14 : 16, color: AppColors.secondaryText),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(color: AppColors.secondaryText, fontSize: small ? 12 : 14)),
        Expanded(
            child: Text(value,
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: small ? 12 : 14, color: AppColors.primaryText),
                overflow: TextOverflow.ellipsis
            )
        ),
      ],
    );
  }

  void _showOrderDetails(BuildContext context, OrderModel order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(top: BorderSide(color: AppColors.accent, width: 2))
        ),
        child: Wrap(
          runSpacing: 16,
          children: [
            Text('تفاصيل الطلب ${order.orderNumber}', style: Get.textTheme.headlineSmall?.copyWith(color: AppColors.accent)),
            _buildInfoRow(Icons.person_outline, 'العميل', order.user.name),
            _buildInfoRow(Icons.email_outlined, 'البريد الإلكتروني', order.user.email),
            _buildInfoRow(Icons.description_outlined, 'الخطة', order.plan.title),
            _buildInfoRow(Icons.price_change_outlined, 'المبلغ', '${order.totalPrice.toStringAsFixed(2)} ر.س'),
            _buildInfoRow(Icons.calendar_today_outlined, 'تاريخ الإنشاء', DateFormat.yMMMMEEEEd('ar').format(order.createdAt)),
            Row(children: [const Text('الحالة: ', style: TextStyle(color: AppColors.secondaryText)), StatusChip(status: order.status)]),
          ],
        ),
      ),
    );
  }
}

// ويدجت حالة الطلب بتصميم جديد
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    switch (status) {
      case 'pending': chipColor = AppColors.accent; break;
      case 'processing': chipColor = Colors.blueAccent; break;
      case 'completed': chipColor = Colors.green; break;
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

// دالة الترجمة (لا تتغير)
String translateStatus(String status) {
  switch (status) {
    case 'pending': return 'جديد';
    case 'processing': return 'قيد المراجعة';
    case 'completed': return 'مكتمل';
    case 'rejected': return 'مرفوض';
    case 'الكل': return 'الكل';
    default: return 'غير معروف';
  }
}