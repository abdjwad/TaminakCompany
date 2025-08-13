// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart';
// import 'package:simple_animations/simple_animations.dart';
//
// class InteractiveBackground extends StatefulWidget {
//   final Widget child;
//   const InteractiveBackground({super.key, required this.child});
//
//   @override
//   State<InteractiveBackground> createState() => _InteractiveBackgroundState();
// }
//
// class _InteractiveBackgroundState extends State<InteractiveBackground> {
//   Offset _mousePosition = Offset.zero;
//
//   @override
//   Widget build(BuildContext context) {
//     // تحديد الألوان بناءً على وضع الثيم
//     final isDarkMode = Get.isDarkMode;
//     final colors = isDarkMode
//         ? [const Color(0xFF0D47A1), const Color(0xFF000000), const Color(0xFF1A237E)]
//         : [const Color(0xFFE3F2FD), const Color(0xFFBBDEFB), const Color(0xFFFFFFFF)];
//
//     // --- 1. التغيير هنا: استخدام MultiTween<Color> مباشرة ---
//     final tween = MultiTween<Color>()
//       ..add("color1", ColorTween(begin: colors[0], end: colors[1]))
//       ..add("color2", ColorTween(begin: colors[1], end: colors.last));
//
//     if (isDarkMode) {
//       tween.add("color3", ColorTween(begin: colors[2], end: colors[0]));
//     }
//
//     return MouseRegion(
//       onHover: (event) => setState(() => _mousePosition = event.localPosition),
//       child: LoopAnimationBuilder<MultiTweenValues<String>>( // <--- اسم الكلاس هذا صحيح، لا تقلق
//         // --- 2. التغيير هنا: استخدام tween الذي أنشأناه ---
//         tween: tween.build(),
//         duration: const Duration(seconds: 20),
//         builder: (context, value, child) {
//           return Container(
//             decoration: BoxDecoration(
//               gradient: RadialGradient(
//                 center: Alignment(
//                   // استخدام clamp لضمان أن القيمة بين -1 و 1
//                   (_mousePosition.dx / Get.width * 2 - 1).clamp(-1.0, 1.0),
//                   (_mousePosition.dy / Get.height * 2 - 1).clamp(-1.0, 1.0),
//                 ),
//                 radius: 1.5,
//                 colors: isDarkMode
//                     ? [
//                   value?.get("color1"), // <--- استخدام value مباشرة
//                   value!.get("color2"),
//                   value.get("color3"),
//                 ]
//                     : [
//                   value.get("color1"),
//                   value.get("color2"),
//                 ],
//                 stops: isDarkMode ? const [0.0, 0.5, 1.0] : const [0.0, 1.0],
//               ),
//             ),
//             child: widget.child,
//           );
//         },
//       ),
//     );
//   }
// }