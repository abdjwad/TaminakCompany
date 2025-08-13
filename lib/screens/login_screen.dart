import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lottie/lottie.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:particles_flutter/particles_flutter.dart';
import 'controllers/auth_controller.dart';

enum ButtonState { idle, loading, success, error }

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NativeAuroraBackground(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Get.width > 950 ? _buildWebAppLayout() : _buildLoginForm(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWebAppLayout() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: FadeInLeft(
            duration: const Duration(milliseconds: 1500),
            child: Lottie.asset(
              'assets/animations/7-day Free Trial Security.json',
              height: 500,
            ),
          ),
        ),
        const SizedBox(width: 40),
        Expanded(
          flex: 2,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: _buildLoginForm(),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return FadeInUp(
      duration: const Duration(milliseconds: 1200),
      child: InteractiveCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeInDown(
              duration: const Duration(milliseconds: 800),
              child: Text(
                'مرحباً بعودتك',
                style: Get.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Get.isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 10),
            FadeInDown(
              delay: const Duration(milliseconds: 200),
              duration: const Duration(milliseconds: 800),
              child: Text(
                'سجل الدخول للمتابعة',
                style: Get.textTheme.titleMedium?.copyWith(
                  color: Get.isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // حقول الإدخال المحسّنة
            InteractiveTextField(
              delay: const Duration(milliseconds: 300),
              controller: controller.emailController,
              label: 'البريد الإلكتروني',
              icon: Icons.alternate_email_outlined,
            ),
            const SizedBox(height: 20),
            InteractiveTextField(
              delay: const Duration(milliseconds: 400),
              controller: controller.passwordController,
              label: 'كلمة المرور',
              icon: Icons.lock_outline_rounded,
              isPassword: true,
            ),
            const SizedBox(height: 15),

            // رابط "نسيت كلمة المرور"
            FadeInUp(
              delay: const Duration(milliseconds: 500),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    /* أضف منطق نسيت كلمة المرور هنا */
                  },
                  child: const Text('نسيت كلمة المرور؟'),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // عرض رسائل الخطأ
            Obx(() {
              if (controller.errorMessage.value.isNotEmpty) {
                return FadeIn(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: Text(
                      controller.errorMessage.value,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            // زر الدخول فائق التطور
            FadeInUp(
              delay: const Duration(milliseconds: 600),
              child: LoginButton(
                // يجب أن تقوم بتعريف buttonState في AuthController الخاص بك
                // مثال: final buttonState = ButtonState.idle.obs;
                // وعند بدء التحميل: buttonState.value = ButtonState.loading;
                // وعند النجاح: buttonState.value = ButtonState.success;
                // وعند الفشل: buttonState.value = ButtonState.error;
                buttonState: controller.buttonState,
                onPressed: () => controller.login(),
              ),
            ),

            const SizedBox(height: 30),

            // فاصل و أزرار الدخول الاجتماعي
            _buildSocialLoginDivider(700),
            const SizedBox(height: 20),
            _buildSocialLoginButtons(800),

            const SizedBox(height: 20),

            // رابط إنشاء حساب جديد
            FadeInUp(
              delay: const Duration(milliseconds: 900),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "ليس لديك حساب؟",
                    style: TextStyle(
                      color: Get.isDarkMode ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      /* منطق الانتقال لصفحة التسجيل */
                    },
                    child: Text(
                      "إنشاء حساب",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Get.theme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت الفاصل
  Widget _buildSocialLoginDivider(int delay) {
    return FadeInUp(
      delay: Duration(milliseconds: delay),
      child: Row(
        children: [
          const Expanded(child: Divider(thickness: 0.8)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'أو سجل الدخول باستخدام',
              style: Get.textTheme.bodySmall?.copyWith(
                color: Get.isDarkMode ? Colors.white54 : Colors.black45,
              ),
            ),
          ),
          const Expanded(child: Divider(thickness: 0.8)),
        ],
      ),
    );
  }

  Widget _buildSocialLoginButtons(int delay) {
    return FadeInUp(
      delay: Duration(milliseconds: delay),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SocialLoginButton(
            icon: FontAwesomeIcons.google,
            color: Colors.redAccent,
            onPressed: () {
              /* منطق الدخول بجوجل */
            },
          ),
          const SizedBox(width: 20),
          SocialLoginButton(
            icon: FontAwesomeIcons.facebookF,
            color: Colors.blueAccent,
            onPressed: () {
              /* منطق الدخول بفيسبوك */
            },
          ),
          const SizedBox(width: 20),
          SocialLoginButton(
            icon: FontAwesomeIcons.apple,
            color: Get.isDarkMode ? Colors.white : Colors.black,
            onPressed: () {
              /* منطق الدخول بآبل */
            },
          ),
        ],
      ),
    );
  }
}



class InteractiveCard extends StatefulWidget {
  final Widget child;
  const InteractiveCard({super.key, required this.child});

  @override
  State<InteractiveCard> createState() => _InteractiveCardState();
}

class _InteractiveCardState extends State<InteractiveCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _x = 0.0;
  double _y = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Colors.black.withOpacity(0.25);
    // !! التغيير الجديد هنا !!
    // لون التوهج يعتمد على اللون الأساسي للثيم
    final glowColor = Get.theme.primaryColor;

    return MouseRegion(
      onEnter: (_) => _controller.forward(),
      onExit: (_) => _controller.reverse(),
      onHover: (event) {
        // ... (منطق حساب الميلان يبقى كما هو)
        final RenderBox box = context.findRenderObject() as RenderBox;
        final offset = box.globalToLocal(event.position);
        setState(() {
          _y = (offset.dx - box.size.width / 2) / (box.size.width / 2);
          _x = -(offset.dy - box.size.height / 2) / (box.size.height / 2);
        });
      },
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(_x * 0.1 * _animation.value)
            ..rotateY(_y * 0.1 * _animation.value);

          return Transform(
            transform: transform,
            alignment: FractionalOffset.center,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(30),
                    // !! التغيير الجديد هنا !!
                    // نضيف ظلًا داخليًا وخارجيًا متوهجًا يظهر عند مرور الماوس
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                    boxShadow: [
                      // الظل الخارجي المتوهج
                      BoxShadow(
                        color: glowColor.withOpacity(0.5 * _animation.value),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                      // الظل الداخلي (يظهر كحدود ناعمة)
                      BoxShadow(
                        color: glowColor.withOpacity(0.3 * _animation.value),
                        blurRadius: 10,
                        spreadRadius: -5, // القيمة السالبة تجعله داخليًا
                      ),
                    ],
                  ),
                  child: widget.child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
class InteractiveTextField extends StatefulWidget {
  final Duration delay;
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool isPassword;

  const InteractiveTextField({
    super.key,
    required this.delay,
    required this.controller,
    required this.label,
    required this.icon,
    this.isPassword = false,
  });

  @override
  State<InteractiveTextField> createState() => _InteractiveTextFieldState();
}

class _InteractiveTextFieldState extends State<InteractiveTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      delay: widget.delay,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: _obscureText,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1 + (_animationController.value * 0.1),
                child: Icon(
                  widget.icon,
                  color: Color.lerp(
                    Get.theme.inputDecorationTheme.prefixIconColor,
                    Get.theme.primaryColor,
                    _animationController.value,
                  ),
                ),
              );
            },
          ),
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    _obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                )
              : null,
        ),
      ),
    );
  }
}
class LoginButton extends StatefulWidget {
  final Rx<ButtonState> buttonState;
  final VoidCallback onPressed;

  const LoginButton({
    super.key,
    required this.buttonState,
    required this.onPressed,
  });

  @override
  State<LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<LoginButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: Obx(() {
        final state = widget.buttonState.value;
        final bool isLoading = state == ButtonState.loading;
        final bool isInteractable = state == ButtonState.idle;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(
            0,
            _isHovering && isInteractable ? -5 : 0,
            0,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: _isHovering && isInteractable ? 15 : 5,
                shadowColor: Get.theme.primaryColor.withOpacity(0.5),
                backgroundColor: state == ButtonState.success
                    ? Colors.green
                    : state == ButtonState.error
                    ? Colors.redAccent
                    : null,
              ),
              onPressed: isLoading ? null : widget.onPressed,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: _buildButtonChild(state),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildButtonChild(ButtonState state) {
    switch (state) {
      case ButtonState.loading:
        return const SizedBox(
          key: ValueKey('loading'),
          height: 24,
          width: 24,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        );
      case ButtonState.success:
        return const Icon(
          Icons.check,
          color: Colors.white,
          key: ValueKey('success'),
        );
      case ButtonState.error:
        return const Icon(
          Icons.close,
          color: Colors.white,
          key: ValueKey('error'),
        );
      case ButtonState.idle:
      default:
        return const Text('دخــول', key: ValueKey('idle'));
    }
  }
}

class SocialLoginButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const SocialLoginButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  State<SocialLoginButton> createState() => _SocialLoginButtonState();
}

class _SocialLoginButtonState extends State<SocialLoginButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovering ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: InkWell(
          onTap: widget.onPressed,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Get.isDarkMode ? Colors.white38 : Colors.grey.shade300,
              ),
              color: Get.isDarkMode
                  ? Colors.grey.shade800.withOpacity(0.5)
                  : Colors.white,
            ),
            child: FaIcon(widget.icon, color: widget.color, size: 20),
          ),
        ),
      ),
    );
  }
}


class ParticleBackground extends StatelessWidget {
  final Widget child;
  const ParticleBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final screenHeight = Get.height;
    final screenWidth = Get.width;
    final particleColor = Get.isDarkMode ? Colors.white.withOpacity(0.3) : Get.theme.primaryColor.withOpacity(0.5);

    return Stack(
      children: [
        // هذه هي الخلفية المتدرجة
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: Get.isDarkMode
                  ? [const Color(0xff1f2833), Colors.black]
                  : [const Color(0xffa2d2ff), const Color(0xffe9f5ff)],
            ),
          ),
        ),
        CircularParticle(
          key: UniqueKey(),
          awayRadius: 80,
          numberOfParticles: 150,
          speedOfParticles: 1,
          height: screenHeight,
          width: screenWidth,
          onTapAnimation: true,
          particleColor: particleColor,
          awayAnimationDuration: const Duration(milliseconds: 600),
          maxParticleSize: 4,
          isRandomColor: false, // يمكنك جعلها true لألوان عشوائية
          awayAnimationCurve: Curves.easeInOutBack,
          enableHover: true,
          hoverColor: Colors.white,
          hoverRadius: 90,
          connectDots: true, // لربط النقاط ببعضها
        ),
        // هذا هو المحتوى الخاص بك فوق الخلفية
        child,
      ],
    );
  }
}

class NativeAuroraBackground extends StatefulWidget {
  final Widget child;
  const NativeAuroraBackground({super.key, required this.child});

  @override
  State<NativeAuroraBackground> createState() => _NativeAuroraBackgroundState();
}

class _NativeAuroraBackgroundState extends State<NativeAuroraBackground> {
  final List<Color> colors = [
    const Color(0xFF9b59b6),
    const Color(0xff8e44ad),
    const Color(0xff3498db),
    const Color(0xffc0392b),
  ];

  final List<Alignment> alignments = [
    Alignment.topLeft,
    Alignment.topRight,
    Alignment.bottomLeft,
    Alignment.bottomRight,
    Alignment.center,
  ];

  int currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() => currentIndex = (currentIndex + 1) % alignments.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // اللون الأساسي للخلفية
      color: const Color(0xFF2c1f3c), // بنفسجي غامق جداً
      child: Stack(
        children: [
          // طبقة الأضواء المتحركة
          Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(seconds: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: alignments[currentIndex],
                    end: alignments[(currentIndex + 2) % alignments.length],
                    colors: colors,
                  ),
                ),
              ),
            ],
          ),

          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80.0, sigmaY: 80.0),
              child: Container(color: Colors.black.withOpacity(0.2)),
            ),
          ),

          widget.child,
        ],
      ),
    );
  }
}