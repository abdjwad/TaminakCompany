import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../data/models/offer_model.dart';
import 'my_offers_controller.dart';

class AppColors {
  static const Color background = Color(0xFF101010);
  static const Color primaryText = Colors.white;
  static const Color accent = Color(0xFFF0B90B); // ذهبي/أصفر
  static const Color cardBackground = Color(0xFF1A1A1A);
}

class MyOffersScreen extends GetView<MyOffersController> {
  const MyOffersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('عروضي الخاصة'),
          backgroundColor: AppColors.background.withOpacity(0.8),
          elevation: 0,
          centerTitle: true,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator(color: AppColors.accent));
          }
          if (controller.errorMessage.value.isNotEmpty) {
            return Center(child: Text('خطأ: ${controller.errorMessage.value}', style: const TextStyle(color: Colors.red)));
          }
          if (controller.offersList.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: controller.offersList.length,
            itemBuilder: (context, index) {
              final offer = controller.offersList[index];
              return OfferCard(
                offer: offer,
                onDelete: () => controller.deleteOffer(offer.id),
                onEdit: () => controller.openEditOfferScreen(offer),
              )
              // إضافة تأثير حركة لكل بطاقة عند ظهورها
                  .animate()
                  .fadeIn(duration: 500.ms, delay: (100 * index).ms)
                  .slideY(begin: 0.2, curve: Curves.easeOut);
            },
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.local_offer_outlined, size: 100, color: Colors.white24),
          const SizedBox(height: 20),
          const Text(
            'لا يوجد لديك عروض حالياً',
            style: TextStyle(fontSize: 20, color: Colors.white54),
          ),
          const SizedBox(height: 10),
          const Text(
            'قم بإنشاء عرض جديد لجذب المزيد من العملاء!',
            style: TextStyle(color: Colors.white38),
            textAlign: TextAlign.center,
          ),
        ],
      ).animate().fadeIn().scale(),
    );
  }
}

// ============== بطاقة العرض الاحترافية ==============
class OfferCard extends StatelessWidget {
  final OfferModel offer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const OfferCard({
    Key? key,
    required this.offer,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: NetworkImage(offer.fullImageUrl),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Stack(
        children: [
          // تدرج لوني لجعل النص واضحًا
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                begin: Alignment.center,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // شريط الخصم في الأعلى
          Positioned(
            top: 15,
            left: -40,
            child: Transform.rotate(
              angle: -0.8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 6),
                color: AppColors.accent,
                child: Text(
                  'خصم ${offer.percent.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          // أزرار التعديل والحذف
          Positioned(
            top: 10,
            right: 10,
            child: Row(
              children: [
                _buildActionButton(Icons.edit, onEdit, Colors.blueAccent),
                const SizedBox(width: 8),
                _buildActionButton(Icons.delete_forever, onDelete, Colors.redAccent),
              ],
            ),
          ),
          // تفاصيل الخطة في الأسفل
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'عرض خاص على:',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  offer.plan.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Colors.black, blurRadius: 2)],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'السعر الأصلي: ${offer.plan.price.toStringAsFixed(0)} ر.س',
                      style: const TextStyle(
                        color: Colors.white70,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'بعد الخصم: ${_calculateDiscountedPrice(offer.plan.price, offer.percent as double)}S.P',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // دالة مساعدة لحساب السعر بعد الخصم
  String _calculateDiscountedPrice(double originalPrice, double percent) {
    final discountedPrice = originalPrice - (originalPrice * percent / 100);
    return discountedPrice.toStringAsFixed(0);
  }

  // دالة مساعدة لبناء أزرار التعديل والحذف
  Widget _buildActionButton(IconData icon, VoidCallback onPressed, Color color) {
    return Material(
      color: Colors.black.withOpacity(0.5),
      borderRadius: BorderRadius.circular(50),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(50),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }
}