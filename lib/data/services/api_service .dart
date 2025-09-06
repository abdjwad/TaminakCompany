import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:comptaminak/data/constants/api_constants.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/CompanyProfileModel.dart';
import '../models/CreatePlanRequestModel.dart';
import '../models/plan_model.dart';
import '../models/CreatePlanRequestModel.dart';
import '../models/ServiceProviderModel.dart';
import '../models/create_offer_request_model.dart';
import '../models/login_response_model.dart';
import '../models/offer_model.dart';
import '../models/plan_model.dart' hide Category;
import '../models/plan_request_model.dart';
import '../models/rate_model.dart';

class ApiService {
//------------------------------------------------------------------------

  Map<String, String> _getAuthHeaders(String token) {
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
  //------------------------------------------------------------------------

  Future<LoginResponse> login(String email, String password) async {
    final url = Uri.parse(ApiConstants.login);

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final responseBody = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return LoginResponse.fromJson(responseBody);
      } else {
        throw (responseBody['message'] ?? 'حدث خطأ غير معروف من الخادم');
      }
    } on SocketException {
      throw 'لا يمكن الوصول للخادم. يرجى التحقق من اتصالك بالإنترنت.';
    } on HttpException {
      throw "حدث خطأ أثناء محاولة الاتصال.";
    } on FormatException {
      throw "استجابة غير صالحة من الخادم.";
    } catch (e) {
      print("ApiService - Unhandled Error: $e");
      throw 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  //.......................meeeee.........................
  Future<CompanyProfileModel> getCompanyProfile(String token) async {
    final url = Uri.parse(ApiConstants.companyProfile);
    print("[ApiService] Fetching profile from URL: $url");
    print("[ApiService] Using token: Bearer $token");

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15)); // إضافة مهلة زمنية

      print("[ApiService] Response Status Code: ${response.statusCode}");

      if (response.statusCode == 404) {
        throw 'الرابط المطلوب غير موجود (404 Not Found). يرجى التحقق من الرابط في ApiConstants.';
      }

      // محاولة تحليل الـ JSON فقط إذا لم يكن هناك خطأ
      final responseBody = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200) {
        return CompanyProfileModel.fromJson(responseBody);
      } else {
        // للأخطاء الأخرى مثل 401, 403, 500
        throw (responseBody['message'] ?? 'فشل في جلب بيانات البروفايل');
      }
    } on SocketException {
      throw 'لا يمكن الوصول للخادم. يرجى التحقق من اتصالك بالإنترنت.';
    } on TimeoutException {
      throw 'استغرق الخادم وقتاً طويلاً للرد. يرجى المحاولة مرة أخرى.';
    } on FormatException {
      // هذا الخطأ سيظهر الآن بوضوح إذا استلمت HTML
      throw 'استجابة غير صالحة من الخادم (ليست بصيغة JSON).';
    } catch (e) {
      // لأي أخطاء أخرى غير متوقعة
      print("ApiService - getCompanyProfile Unhandled Error: $e");
      throw 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  //..............................................................
  Future<void> updateCompanyProfile({
    required String token,
    required Map<String, String> data,
  }) async {
    final url = Uri.parse(ApiConstants.updateCompanyProfile);
    print("[ApiService] Updating profile with PUT at URL: $url");
    print("[ApiService] Data to update: $data");

    try {
      final response = await http
          .put(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=UTF-8',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 20));

      print("[ApiService] Update Response Status Code: ${response.statusCode}");

      // إذا نجح الطلب (رمز 200)، لا تفعل شيئاً، فقط قم بالعودة.
      if (response.statusCode == 200) {
        print("[ApiService] Profile updated successfully on the server.");
        return; // العودة بنجاح
      } else {
        // إذا فشل الطلب، قم بتحليل رسالة الخطأ وارميها.
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw (responseBody['message'] ?? 'فشل في تحديث بيانات البروفايل');
      }
    } on TimeoutException {
      throw 'استغرق الخادم وقتاً طويلاً للرد.';
    } catch (e) {
      // لأي أخطاء أخرى
      print("ApiService - updateCompanyProfile Unhandled Error: $e");
      throw e.toString();
    }
  }


  //---------------------------------------------------------
  Future<List<Category>> fetchCategories({required String token}) async {
    final url = Uri.parse(ApiConstants.fetchCategories);
    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };

    print("[ApiService] جلب الفئات من: $url");

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(utf8.decode(response.bodyBytes));
        // سيتم الآن استخدام دالة fromJson من ملف plan_model.dart الخاص بك
        final categories = jsonList.map((json) => Category.fromJson(json)).toList();
        print("[ApiService] تم جلب ${categories.length} فئة بنجاح.");
        return categories;
      } else {
        print("[ApiService] Error fetching categories: ${response.statusCode} - ${response.body}");
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw (responseBody['message'] ?? 'فشل في تحميل الفئات.');
      }
    } catch (e) {
      print("[ApiService] خطأ في جلب الفئات: $e");
      throw 'حدث خطأ غير متوقع: ${e.toString()}';
    }
  }
  //----------------------------------------------------------------

  // Your existing createPlan method
  Future<void> createPlan({
    required String token,
    required CreatePlanRequestModel planData,
  }) async {
    final url = Uri.parse(ApiConstants.createPlan);
    final request = http.MultipartRequest('POST', url);

    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';

    request.fields['title'] = planData.title;
    request.fields['description'] = planData.description;
    request.fields['price'] = planData.price.toInt().toString();

    planData.categoryIds.forEach((id) {
      request.fields['categories[]'] = id.toString();
    });

    planData.form.forEach((key, value) {
      if (key.isNotEmpty) {
        request.fields['form[$key]'] = value;
      }
    });

    if (kIsWeb) {
      if (planData.imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            planData.imageBytes!,
            filename: planData.imageFileName ?? 'plan_image.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }
    } else {
      if (planData.imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            planData.imageFile!.path,
            filename: planData.imageFile!.path.split('/').last,
          ),
        );
      }
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        print("[ApiService] تم إنشاء الخطة بنجاح.");
        return;
      } else {
        print("[ApiService] Error Status Code: ${response.statusCode}");
        print("[ApiService] Error Response Body: ${response.body}");
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw (responseBody['message'] ?? 'فشل في إنشاء الخطة.');
      }
    } catch (e) {
      print("[ApiService] خطأ في إنشاء الخطة: $e");
      rethrow;
    }
  }




  //----------------------------------------------------------------

  Future<List<PlanModel>> getMyPlans(String token) async {
    final url = Uri.parse(ApiConstants.myPlans);

    print("[ApiService] Fetching company plans...");

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        // السيرفر يرجع قائمة من الخطط
        final List<dynamic> jsonResponse = jsonDecode(
          utf8.decode(response.bodyBytes),
        );
        // تحويل كل عنصر في القائمة إلى PlanModel
        final plans = jsonResponse
            .map((data) => PlanModel.fromJson(data))
            .toList();
        print("[ApiService] Found ${plans.length} plans.");
        return plans;
      } else {
        throw 'فشل في جلب الخطط. رمز الحالة: ${response.statusCode}';
      }
    } catch (e) {
      print("[ApiService] Error fetching plans: $e");
      throw e.toString();
    }
  }

  //----------------------------------------------------------------
  Future<void> updatePlan({
    required String token,
    required int planId,
    required double newPrice,
    required List<int> newCategoryIds,
  }) async {
    final url = Uri.parse('${ApiConstants.updatePlan}/$planId');

    final Map<String, String> body = {
      'price': newPrice.toInt().toString(),
      '_method': 'PUT',
    };


    final jsonBody = {
      'price': newPrice.toInt(),
      '_method': 'PUT',
      'categories': newCategoryIds, // إرسال المصفوفة مباشرة
    };

    print("[ApiService] Updating plan $planId to URL: $url");
    print("[ApiService] Request JSON Body: ${jsonEncode(jsonBody)}");

    try {
      // سنستخدم http.put مباشرة هذه المرة
      final response = await http.put(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8', // نحدد أننا نرسل JSON
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(jsonBody), // نرسل الـ JSON كنص
      );

      if (response.statusCode == 200) {
        print("[ApiService] Plan $planId updated successfully.");
        return;
      } else {
        print("[ApiService] Error Body: ${response.body}");
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw (responseBody['message'] ?? 'فشل في تعديل الخطة.');
      }
    } catch (e) {
      print("[ApiService] Critical Error updating plan: $e");
      rethrow;
    }
  }
  //----------------------------------------------------------------
  Future<void> deletePlan({required String token, required int planId}) async {
    final url = Uri.parse('${ApiConstants.deletePlan}/$planId');

    print("[ApiService] Deleting plan $planId...");

    try {
      final response = await http.delete(
        url,
        headers: _getAuthHeaders(token),

      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print("[ApiService] Plan $planId deleted successfully.");
        return;
      } else {
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw (responseBody['message'] ??
            'فشل في حذف الخطة. رمز الحالة: ${response.statusCode}');
      }
    } catch (e) {
      print("[ApiService] Error deleting plan: $e");
      throw e.toString();
    }
  }



  //--------------- SERVES PROVIDER-----------------
  Future<void> addServiceProvider({
    required String token,
    required String name,
    required String contactNumber,
    required String location,
    required double lat,
    required double lng,
    File? imageFile, // للجوال
    Uint8List? imageBytes, // للويب
  }) async {
    final url = Uri.parse(ApiConstants.addServiceProvider);

    final request = http.MultipartRequest('POST', url);

    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['lat'] = lat.toString();
    request.fields['lng'] = lng.toString();
    request.fields['name'] = name;
    request.fields['contact_number'] = contactNumber;
    request.fields['location'] = location;

    if (imageFile != null) { // إذا كان هناك ملف (من الجوال)
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'), // يمكن تحسينه لاحقاً
        ),
      );
    } else if (imageBytes != null) { // إذا كانت هناك بيانات (من الويب)
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: 'image.jpg', // اسم افتراضي للملف
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    print("[ApiService] Adding Service Provider...");
    print("[ApiService] Fields: ${request.fields}");

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        print("[ApiService] Service Provider added successfully.");
        return;
      } else {
        print("[ApiService] Error Body: ${response.body}");
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw (responseBody['message'] ?? 'فشل في إضافة مقدم الخدمة.');
      }
    } catch (e) {
      print("[ApiService] Critical Error adding provider: $e");
      rethrow;
    }
  }

//------------------------------------------------------------------------
  Future<List<ServiceProviderModel>> getServiceProviders(String token) async {
    // استخدمنا ShowServiceProvider كمثال، يجب تعريفه في ApiConstants
    final url = Uri.parse(ApiConstants.ShowServiceProvider);

    print("[ApiService] Fetching Service Providers...");

    try {
      final response = await http.get(
        url,
        headers: _getAuthHeaders(token), // استخدام الهيدرز الموحدة
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        // السيرفر يرجع قائمة من مقدمي الخدمات
        final List<dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

        // تحويل كل عنصر في القائمة إلى ServiceProviderModel
        final providers = jsonResponse.map((data) => ServiceProviderModel.fromJson(data)).toList();

        print("[ApiService] Found ${providers.length} service providers.");
        return providers;
      } else {
        throw 'فشل في جلب مقدمي الخدمات. رمز الحالة: ${response.statusCode}';
      }
    } on SocketException {
      throw 'لا يمكن الوصول للخادم. يرجى التحقق من اتصالك بالإنترنت.';
    } catch (e) {
      print("[ApiService] Error fetching service providers: $e");
      rethrow;
    }
  }
//------------------------------------------------------------------------

  Future<List<RateModel>> getCompanyRates(String token) async {
    // تأكد من تعريف ShowRates في ApiConstants
    final url = Uri.parse(ApiConstants.ShowRates);
    print("[ApiService] Fetching Company Rates...");

    try {
      final response = await http.get(url, headers: _getAuthHeaders(token));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((json) => RateModel.fromJson(json)).toList();
      } else {
        throw 'فشل في جلب التقييمات. رمز الحالة: ${response.statusCode}';
      }
    } catch (e) {
      print("[ApiService] Error fetching rates: $e");
      rethrow;
    }
  }

//------------------------------------------------------------------------





  //  MY  OFFER API


//------------------------------------------------------------------------

  Future<void> createOffer({
    required String token,
    required CreateOfferRequestModel offerData,
  }) async {
    final url = Uri.parse(ApiConstants.creatOffer);
    final request = http.MultipartRequest('POST', url);

    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';

    request.fields['plan_id'] = offerData.planId.toString();
    request.fields['percent'] = offerData.percent.toString();
    request.fields['description'] = offerData.description;

    // ========= بداية منطقة الإصلاح =========

    // التحقق من وجود الصورة قبل إضافتها
    if ((!kIsWeb && offerData.imageFile != null) || (kIsWeb && offerData.imageBytes != null)) {

      http.MultipartFile multipartFile;

      if (kIsWeb) {
        // **للويب: استخدم fromBytes**
        multipartFile = http.MultipartFile.fromBytes(
          'image', // اسم الحقل في الـ API
          offerData.imageBytes!,
          // يجب توفير اسم الملف ونوعه (MIME type)
          filename: offerData.imageName ?? 'image.jpg',
          contentType: MediaType('image', 'jpeg'), // يمكنك تحسين هذا لاحقًا
        );
      } else {
        // **للموبايل: استخدم fromPath كالعادة**
        multipartFile = await http.MultipartFile.fromPath(
          'image',
          offerData.imageFile!.path,
          contentType: MediaType('image', 'jpeg'),
        );
      }

      request.files.add(multipartFile);
    }
    print("[ApiService] إنشاء عرض جديد...");
    print("[ApiService] Fields: ${request.fields}");

    try {

      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        print("[ApiService] تم إنشاء العرض بنجاح.");
        print("[ApiService] Response: ${response.body}");
        return;
      } else {
        print("[ApiService] Error Response Body: ${response.body}");
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw (responseBody['message'] ?? 'فشل في إنشاء العرض.');
      }
    } catch (e) {
      print("[ApiService] خطأ في إنشاء العرض: $e");
      rethrow; // استخدام rethrow للحفاظ على نوع الخطأ الأصلي
    }
  }

//------------------------------------------------------------------------


  Future<List<OfferModel>> getMyOffers(String token) async {
    final url = Uri.parse(ApiConstants.myOffer);
    print("[ApiService] Fetching company offers...");

    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        // افترض أن الـ API يعيد قائمة مباشرة من العروض
        final List<dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));
        final offers = jsonResponse.map((data) => OfferModel.fromJson(data)).toList();
        print("[ApiService] Found ${offers.length} offers.");
        return offers;
      } else {
        throw 'فشل في جلب العروض. رمز الحالة: ${response.statusCode}';
      }
    } catch (e) {
      print("[ApiService] Error fetching offers: $e");
      rethrow;
    }
  }
//------------------------------------------------------------------------

  Future<void> deleteOffer({required String token, required int offerId}) async {
    final url = Uri.parse('${ApiConstants.deleteOfferBase}/$offerId');
    print("[ApiService] Deleting offer with ID: $offerId");

    try {
      final response = await http.delete(
        url,
        headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200 || response.statusCode == 204) { // 204 No Content
        print("[ApiService] Offer deleted successfully.");
      } else {
        throw 'فشل في حذف العرض. رمز الحالة: ${response.statusCode}';
      }
    } catch (e) {
      print("[ApiService] Error deleting offer: $e");
      rethrow;
    }
  }

//------------------------------------------------------------------------





  Future<List<PlanRequestModel>> getPlanRequests(String token) async {
    final url = Uri.parse(ApiConstants.planRequests);
    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        // الـ API يعيد قائمة مباشرة
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((json) => PlanRequestModel.fromJson(json)).toList();
      } else {
        throw 'فشل في جلب طلبات الخطط. رمز الحالة: ${response.statusCode}';
      }
    } catch (e) {
      throw e.toString();
    }
  }
  Future<void> rejectPlanRequest({
    required String token,
    required int requestId,
  }) async {
    final url = Uri.parse(ApiConstants.rejectRequest(requestId));
    print("[ApiService] Rejecting request at URL: $url");

    try {
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      print("[ApiService] Reject Response Status Code: ${response.statusCode}");

      if (response.statusCode != 200) {
        try {
          final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
          throw (responseBody['message'] ?? 'فشل في رفض الطلب');
        } catch (_) {
          throw 'فشل في رفض الطلب. رمز الحالة: ${response.statusCode}';
        }
      }
    } catch (e) {
      throw e.toString();
    }
  }

  //------------------------------------------------------------------------

  Future<void> approvePlanRequest({
    required String token,
    required int requestId,
  }) async {
    // نفترض أن طريقة الطلب هي POST، إذا كانت PUT يجب تغييرها
    final url = Uri.parse(ApiConstants.approveRequest(requestId));
    print("[ApiService] Approving request at URL: $url");

    try {
      final response = await http.post( // <--- تأكد من أن الطريقة POST صحيحة
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      print("[ApiService] Approve Response Status Code: ${response.statusCode}");

      if (response.statusCode != 200) {
        // محاولة قراءة رسالة الخطأ من الخادم
        try {
          final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
          throw (responseBody['message'] ?? 'فشل في قبول الطلب');
        } catch (_) {
          throw 'فشل في قبول الطلب. رمز الحالة: ${response.statusCode}';
        }
      }
      // لا نحتاج لإعادة أي شيء عند النجاح
    } catch (e) {
      throw e.toString();
    }
  }

//------------------------------------------------------------------------

  Future<List<PlanRequestModel>> getRequestsForSpecificPlan({
    required String token,
    required int planId,
  }) async {
    final url = Uri.parse(ApiConstants.planRequestsForPlan(planId));
    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((json) => PlanRequestModel.fromJson(json)).toList();
      } else {
        throw 'فشل في جلب طلبات الخطة. رمز الحالة: ${response.statusCode}';
      }
    } catch (e) {
      throw e.toString();
    }
  }
//------------------------------------------------------------------------

}

