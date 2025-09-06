import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:simple_animations/simple_animations.dart';

class InteractiveBackground extends StatefulWidget {
  final Widget child;
  const InteractiveBackground({super.key, required this.child});

  @override
  State<InteractiveBackground> createState() => _InteractiveBackgroundState();
}

class _InteractiveBackgroundState extends State<InteractiveBackground> {
  Offset _mousePosition = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Get.isDarkMode;

    // تعريف ألوان البداية والنهاية للأنيميشن
    final Color beginColor = isDarkMode ? const Color(0xFF0D47A1) : const Color(0xFFE3F2FD);
    final Color endColor = isDarkMode ? const Color(0xFF1A237E) : const Color(0xFFBBDEFB);
    final Color staticColor = isDarkMode ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

    return MouseRegion(
      onHover: (event) => setState(() => _mousePosition = event.localPosition),
      // استخدام PlayAnimation وهو أبسط ويدجت للأنيميشن المستمر
      child: MirrorAnimationBuilder<Color?>(
        tween: ColorTween(begin: beginColor, end: endColor),
        duration: const Duration(seconds: 15),
        builder: (context, value, child) {
          // value هو اللون المتحرك
          return Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(
                  (_mousePosition.dx / Get.width * 2 - 1).clamp(-1.0, 1.0),
                  (_mousePosition.dy / Get.height * 2 - 1).clamp(-1.0, 1.0),
                ),
                radius: 1.5,
                colors: [value ?? beginColor, staticColor], // استخدام اللون المتحرك مع اللون الثابت
                stops: const [0.0, 1.0],
              ),
            ),
            child: widget.child,
          );
        },
      ),
    );
  }
}