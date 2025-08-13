import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../data/models/offer_model.dart';
import '../../../../data/services/api_service .dart';
// import '../screens/edit_offer_screen.dart'; // سننشئ هذه الشاشة لاحقاً

class MyOffersController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();

  MyOffersController(this._apiService);

  var isLoading = true.obs;
  var offersList = <OfferModel>[].obs;
  var errorMessage = ''.obs;
  var isProcessing = false.obs; // للتحميل على زر الحذف

  @override
  void onInit() {
    super.onInit();
    fetchMyOffers();
  }

  Future<void> fetchMyOffers() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل';

      final result = await _apiService.getMyOffers(token);
      offersList.assignAll(result);
    } catch (e) {
      if (e.toString().contains('500')) {
        errorMessage.value =
            'حدث خطأ غير متوقع في الخادم، يرجى المحاولة مرة أخرى لاحقًا.';
      } else {
        errorMessage.value =
            'فشل في الاتصال بالخادم. تحقق من اتصالك بالإنترنت.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  void openEditOfferScreen(OfferModel offer) {
    // سيتم توجيه المستخدم إلى شاشة التعديل
    // Get.to(() => EditOfferScreen(offerToEdit: offer));
    Get.snackbar('قيد التطوير', 'شاشة تعديل العروض ستكون متاحة قريباً!');
  }

  Future<void> deleteOffer(int offerId) async {
    Get.defaultDialog(
      title: "تأكيد الحذف",
      middleText: "هل أنت متأكد من رغبتك في حذف هذا العرض؟",
      textConfirm: "نعم, حذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back();
        isProcessing.value = true;
        try {
          final token = await _storage.read(key: 'authToken');
          if (token == null) throw 'المستخدم غير مسجل';

          await _apiService.deleteOffer(token: token, offerId: offerId);

          // تحديث فوري للواجهة
          offersList.removeWhere((offer) => offer.id == offerId);

          Get.snackbar(
            'نجاح',
            'تم حذف العرض بنجاح.',
            backgroundColor: Colors.orange,
          );
        } catch (e) {
          Get.snackbar(
            'خطأ',
            'فشل حذف العرض: ${e.toString()}',
            backgroundColor: Colors.red,
          );
        } finally {
          isProcessing.value = false;
        }
      },
    );
  }
}
