import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../data/models/CompanyProfileModel.dart';

import '../../../../data/models/rate_model.dart';
import '../../../../data/services/api_service .dart';
import '../screens/edit_profile_sheet.dart';

class ProfileController extends GetxController with GetSingleTickerProviderStateMixin {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();
  ProfileController(this._apiService);

  // === متغيرات الحالة ===
  var isLoading = true.obs;
  var profile = Rxn<CompanyProfileModel>();
  var errorMessage = ''.obs;
  var isUpdating = false.obs;
  var ratesList = <RateModel>[].obs;
  var isRatesLoading = true.obs;
  var ratesErrorMessage = ''.obs;
  // --- قائمة ديناميكية لبطاقات المعلومات القابلة لإعادة الترتيب ---
  var infoCardsList = <Map<String, dynamic>>[].obs;

  // === متحكمات الواجهة ===
  late AnimationController animationController;
  late ScrollController scrollController;
  late TextEditingController nameController, phoneController, addressController, bioController;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    nameController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    bioController = TextEditingController();

    fetchProfile().then((_) {
      if (profile.value != null) {
        animationController.forward();
      }
    });
    fetchProfileData().then((_) {
      if (profile.value != null) {
        animationController.forward();
      }
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    animationController.dispose();
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    bioController.dispose();
    super.onClose();
  }
  Future<void> fetchProfileData() async {
    isLoading.value = true;
    isRatesLoading.value = true;
    errorMessage.value = '';
    ratesErrorMessage.value = '';

    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'التوكن غير موجود.';

      // جلب البروفايل والتقييمات في نفس الوقت لتحسين الأداء
      await Future.wait([
        _fetchProfileDetails(token),
        _fetchCompanyRates(token),
      ]);

    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      // لا نغير isRatesLoading هنا لأنها تُدار في دالتها الخاصة
    }
  }
  // دالة خاصة لجلب البروفايل
  Future<void> _fetchProfileDetails(String token) async {
    final result = await _apiService.getCompanyProfile(token);
    profile.value = result;
    _initializeInfoCards(result);
  }
  // دالة خاصة لجلب التقييمات

  Future<void> _fetchCompanyRates(String token) async {
    try {
      final result = await _apiService.getCompanyRates(token);
      ratesList.assignAll(result);
    } catch (e) {
      ratesErrorMessage.value = e.toString();
    } finally {
      isRatesLoading.value = false;
    }
  }
  /// جلب بيانات البروفايل وتهيئة قائمة البطاقات
  Future<void> fetchProfile() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'التوكن غير موجود.';
      final result = await _apiService.getCompanyProfile(token);
      profile.value = result;
      // --- تهيئة قائمة البطاقات بعد جلب البيانات ---
      _initializeInfoCards(result);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// دالة لتهيئة قائمة البطاقات بالبيانات
  void _initializeInfoCards(CompanyProfileModel profile) {
    infoCardsList.value = [
      {'id': 'email', 'icon': Icons.email_outlined, 'label': 'البريد الإلكتروني', 'value': profile.email},
      {'id': 'phone', 'icon': Icons.phone_outlined, 'label': 'رقم الهاتف', 'value': profile.phoneNumber},
      {'id': 'address', 'icon': Icons.location_on_outlined, 'label': 'العنوان', 'value': profile.address},
      {'id': 'license', 'icon': Icons.badge_outlined, 'label': 'رقم الترخيص', 'value': profile.licenseNumber},
    ];
  }

  /// دالة لمعالجة حدث إعادة ترتيب البطاقات
  void reorderInfoCards(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = infoCardsList.removeAt(oldIndex);
    infoCardsList.insert(newIndex, item);
  }

  /// دالة لفتح نافذة التعديل
  void openEditProfileDialog() {
    if (profile.value == null) return;
    final company = profile.value!;
    nameController.text = company.name;
    phoneController.text = company.phoneNumber;
    addressController.text = company.address;
    bioController.text = company.bio;
    Get.bottomSheet(
      const EditProfileSheet(),
      backgroundColor: Colors.transparent, // جعل الخلفية شفافة
      isScrollControlled: true,
    );
  }

  /// دالة لتنفيذ عملية تحديث البروفايل
  Future<void> updateProfile() async {
    isUpdating.value = true;
    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'المستخدم غير مسجل دخوله';

      final dataToUpdate = {
        'name': nameController.text,
        'phone_number': phoneController.text,
        'address': addressController.text,
        'bio': bioController.text,
      };

      await _apiService.updateCompanyProfile(token: token, data: dataToUpdate);

      Get.back();
      Get.snackbar('نجاح', 'تم تحديث الملف الشخصي بنجاح!', backgroundColor: Colors.green, colorText: Colors.white);
      await fetchProfile(); // إعادة جلب البيانات لتحديث الواجهة والبطاقات

    } catch (e) {
      Get.snackbar('خطأ', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isUpdating.value = false;
    }
  }
}