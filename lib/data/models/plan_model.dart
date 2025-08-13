import '../constants/api_constants.dart';

// مودل صغير لتمثيل عنصر في الفورم
class FormItem {
  final String key;
  final String? value;

  FormItem({required this.key, this.value});

  factory FormItem.fromJson(Map<String, dynamic> json) {
    return FormItem(
      key: json['key'] ?? '',
      value: json['value'],
    );
  }
}

class PlanModel {
  final int id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final List<Category> categories;
  final List<FormItem> form; // <-- تحديث هنا

  PlanModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.categories,
    required this.form, // <-- تحديث هنا
  });

  String get fullImageUrl {
    // 1. التحقق إذا كانت imageUrl فارغة أو null
    if (imageUrl.isEmpty) {
      return 'https://via.placeholder.com/400x300.png/E3F2FD/0D47A1?text=No+Image';
    }
    if (imageUrl.startsWith('http')) {
    return imageUrl;
    }
    return '${ApiConstants.storageBaseUrl}/$imageUrl';
  }

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    List<Category> parsedCategories = [];
    // التحقق إذا كان حقل 'categories' موجودًا ومن نوع List
    if (json['categories'] != null && json['categories'] is List) {
      var categoriesList = json['categories'] as List;
      parsedCategories = categoriesList.map((i) => Category.fromJson(i)).toList();
    }

    List<FormItem> parsedForm = [];
    // التحقق إذا كان حقل 'form' موجودًا ومن نوع List
    if (json['form'] != null && json['form'] is List) {
      var formList = json['form'] as List;
      parsedForm = formList.map((i) => FormItem.fromJson(i)).toList();
    }

    return PlanModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'بدون عنوان',
      description: json['description'] ?? 'لا يوجد وصف',
      // التعامل مع السعر بأمان سواء كان int or double
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image'] ?? 'https://via.placeholder.com/150',
      categories: parsedCategories,
      form: parsedForm,
    );
  }
}



class Category {
  final int id;
  final String title; // <-- تم التغيير من name إلى title
  final String? image; // إضافة حقل الصورة (اختياري)

  Category({required this.id, required this.title, this.image});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'غير مصنف', // <-- تم التغيير من name إلى title
      image: json['image'],
    );
  }
}