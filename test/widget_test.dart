import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// تأكد من أن اسم المشروع هنا صحيح
// مثلاً إذا كان اسم مشروعك my_insurance_app، سيكون السطر:
// import 'package:my_insurance_app/main.dart';
import 'package:comptaminak/main.dart';
 // <--- قم بتعديل "insurance_app" إلى اسم مشروعك

void main() {
  // نقوم بتجميع الاختبارات المتعلقة بشاشة تسجيل الدخول معاً
  group('Login Screen Tests', () {

    testWidgets('Login screen displays correctly', (WidgetTester tester) async {
      // 1. قم ببناء التطبيق وابدأ من الشاشة الرئيسية
      // استخدمنا InsuranceApp بدلاً من MyApp
      await tester.pumpWidget(const InsuranceApp());

      // 2. تحقق من وجود العناصر الأساسية في شاشة تسجيل الدخول

      // هل يوجد عنوان "تسجيل الدخول"؟
      expect(find.text('تسجيل الدخول'), findsOneWidget);

      // هل يوجد حقل لإدخال اسم المستخدم؟
      expect(find.widgetWithText(TextField, 'اسم المستخدم أو البريد الإلكتروني'), findsOneWidget);

      // هل يوجد حقل لإدخال كلمة المرور؟
      expect(find.widgetWithText(TextField, 'كلمة المرور'), findsOneWidget);

      // هل يوجد زر الدخول؟
      expect(find.widgetWithText(ElevatedButton, 'دخــول'), findsOneWidget);

      // هل توجد أيقونة الدرع؟
      expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
    });

    testWidgets('Tapping login button navigates to home screen', (WidgetTester tester) async {
      // ملاحظة: هذا الاختبار سيعمل بشكل صحيح لأننا نستخدم GetX الذي يسهل التعامل مع التوجيه في الاختبارات

      // بناء التطبيق
      await tester.pumpWidget(const InsuranceApp());

      // الضغط على زر الدخول
      await tester.tap(find.widgetWithText(ElevatedButton, 'دخــول'));

      // انتظر انتهاء الأنيميشن الخاص بالتحميل (الذي أضفناه ثانيتين في AuthController)
      await tester.pump(const Duration(milliseconds: 500)); // انتظر ظهور مؤشر التحميل
      expect(find.byType(CircularProgressIndicator), findsOneWidget); // تحقق من ظهور التحميل

      await tester.pumpAndSettle(const Duration(seconds: 2)); // انتظر انتهاء مدة التحميل والانتقال

      // بعد تسجيل الدخول، يجب أن نكون في الشاشة الرئيسية
      // تحقق من وجود عنوان الشاشة الرئيسية
      expect(find.text('لوحة التحكم الرئيسية'), findsOneWidget);

      // تأكد من اختفاء شاشة تسجيل الدخول
      expect(find.text('تسجيل الدخول'), findsNothing);
    });
  });
}