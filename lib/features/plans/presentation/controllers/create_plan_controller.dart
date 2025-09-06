import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/plan_model.dart';

import '../../../../data/models/CreatePlanRequestModel.dart';
// <-- تصحيح: استيراد المودل الموحد الذي أرسلته أنت
import '../../../../data/models/plan_model.dart';
import '../../../../data/services/api_service .dart';


class FormFieldController {
  final TextEditingController keyController;
  final TextEditingController valueController;

  FormFieldController()
      : keyController = TextEditingController(),
        valueController = TextEditingController();

  void dispose() {
    keyController.dispose();
    valueController.dispose();
  }
}

class CreatePlanController extends GetxController {
  final ApiService _apiService;
  final _storage = const FlutterSecureStorage();

  CreatePlanController(this._apiService);

  final formKey = GlobalKey<FormState>();
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController priceController;
  var isLoading = false.obs;
  var formFields = <FormFieldController>[].obs;

  final ImagePicker _picker = ImagePicker();
  var selectedImage = Rx<File?>(null);
  var selectedImageBytes = Rx<Uint8List?>(null);
  var selectedImageName = Rx<String?>(null);

  // الآن هذا المتغير يستخدم التعريف الصحيح لـ Category
  var categories = <Category>[].obs;
  var isLoadingCategories = true.obs;
  var categoryError = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    titleController = TextEditingController();
    descriptionController = TextEditingController();
    priceController = TextEditingController();
    _fetchCategories();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    for (var field in formFields) {
      field.dispose();
    }
    super.onClose();
  }

  Future<void> _fetchCategories() async {
    try {
      isLoadingCategories.value = true;
      categoryError.value = null;
      final token = await _storage.read(key: 'authToken');
      if (token == null) {
        throw 'لم يتم العثور على رمز المصادقة. الرجاء تسجيل الدخول.';
      }

      final fetchedCategories = await _apiService.fetchCategories(token: token);
      categories.value = fetchedCategories;
    } catch (e) {
      categoryError.value = e.toString();
      Get.snackbar(
        'خطأ',
        'فشل في تحميل الفئات: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingCategories.value = false;
    }
  }

  void addFormField() {
    formFields.add(FormFieldController());
  }

  void removeFormField(int index) {
    formFields[index].dispose();
    formFields.removeAt(index);
  }

  void toggleCategory(int categoryId) {
    if (selectedCategoryIds.contains(categoryId)) {
      selectedCategoryIds.remove(categoryId);
    } else {
      selectedCategoryIds.add(categoryId);
    }
  }

  var selectedCategoryIds = <int>[].obs;

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        if (kIsWeb) {
          selectedImageBytes.value = await image.readAsBytes();
          selectedImageName.value = image.name;
          selectedImage.value = null;
        } else {
          selectedImage.value = File(image.path);
          selectedImageBytes.value = null;
          selectedImageName.value = null;
        }
      }
    } catch (e) {
      Get.snackbar(
        'خطأ في اختيار الصورة',
        'فشل الوصول إلى معرض الصور. الرجاء التأكد من منح التطبيق الأذونات اللازمة.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> submitPlan() async {
    if (!formKey.currentState!.validate()) {
      Get.snackbar('خطأ في الإدخال', 'يرجى مراجعة الحقول المطلوبة.');
      return;
    }
    if (selectedCategoryIds.isEmpty) {
      Get.snackbar('خطأ في الإدخال', 'ي رجى اختيار فئة واحدة على الأقل.');
      return;
    }

    isLoading.value = true;

    try {
      final token = await _storage.read(key: 'authToken');
      if (token == null) throw 'لم يتم العثور على رمز المصادقة.';

      final Map<String, String> formMap = {};
      for (var field in formFields) {
        if (field.keyController.text.isNotEmpty) {
          formMap[field.keyController.text] = field.valueController.text;
        }
      }

      final planRequestData = CreatePlanRequestModel(
        title: titleController.text,
        description: descriptionController.text,
        price: double.parse(priceController.text),
        categoryIds: selectedCategoryIds.toList(),
        form: formMap,
        imageFile: selectedImage.value,
        imageBytes: selectedImageBytes.value,
        imageFileName: selectedImageName.value,
      );

      await _apiService.createPlan(
        token: token,
        planData: planRequestData,
      );
      Get.back();
      Get.snackbar('نجاح', 'تم إنشاء الخطة بنجاح!',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل في إنشاء الخطة', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}