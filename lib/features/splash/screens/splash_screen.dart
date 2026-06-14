import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/router/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rippleController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    // Minimum animation time
    await Future.delayed(const Duration(milliseconds: 3200));
    if (!mounted) return;

    // Wait for session restoration to complete (avoids race condition)
    // _restoreSession() is async; we must not read auth state before it finishes
    while (!ref.read(authStateProvider).isInitialized) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (!mounted) return;
    }

    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool('onboarding_done') ?? false;
    final authState = ref.read(authStateProvider);

    if (!mounted) return;

    if (authState.isAuthenticated) {
      context.go(authState.isBroker ? AppRoutes.brokerDashboard : AppRoutes.home);
    } else if (!onboardingDone) {
      context.go(AppRoutes.onboarding);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.splashGradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // ── Ripple rings (background) ──────────────────────────────
              Center(
                child: AnimatedBuilder(
                  animation: _rippleController,
                  builder: (_, __) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        _buildRipple(size: 280, opacity: (1 - _rippleController.value).clamp(0.0, 1.0) * 0.12),
                        _buildRipple(size: 220, opacity: (1 - ((_rippleController.value + 0.3) % 1.0)).clamp(0.0, 1.0) * 0.15),
                        _buildRipple(size: 160, opacity: (1 - ((_rippleController.value + 0.6) % 1.0)).clamp(0.0, 1.0) * 0.18),
                      ],
                    );
                  },
                ),
              ),

              // ── Main content ───────────────────────────────────────────
              Column(
                children: [
                  const Spacer(flex: 2),

                  // Logo
                  _LogoWidget(pulseController: _pulseController)
                      .animate()
                      .scale(
                        duration: 800.ms,
                        curve: Curves.elasticOut,
                        begin: const Offset(0.5, 0.5),
                      )
                      .fadeIn(duration: 600.ms),

                  const SizedBox(height: 40),

                  // Brand name
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Aqar ',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'AI',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  )
                      .animate(delay: 400.ms)
                      .slideY(begin: 0.3, duration: 600.ms, curve: Curves.easeOut)
                      .fadeIn(duration: 600.ms),

                  const SizedBox(height: 4),

                  // Tagline
                  const Text(
                    AppStrings.tagline,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w400,
                    ),
                  )
                      .animate(delay: 600.ms)
                      .fadeIn(duration: 500.ms),

                  const Spacer(flex: 1),

                  // Subtitle
                  const Text(
                    AppStrings.splashSub,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  )
                      .animate(delay: 800.ms)
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.2),

                  // "powered by AI" in accent color
                  const SizedBox(height: 4),
                  const Text(
                    'powered by AI.',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                      .animate(delay: 900.ms)
                      .fadeIn(duration: 600.ms),

                  const Spacer(flex: 2),

                  // Loading indicator
                  _LoadingDots()
                      .animate(delay: 1200.ms)
                      .fadeIn(duration: 400.ms),

                  const SizedBox(height: 60),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRipple({required double size, required double opacity}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 1.5,
        ),
      ),
    );
  }
}

class _LogoWidget extends StatelessWidget {
  final AnimationController pulseController;
  const _LogoWidget({required this.pulseController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseController,
      builder: (_, child) => Transform.scale(
        scale: 1.0 + (pulseController.value * 0.05),
        child: child,
      ),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.3),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // House icon
            CustomPaint(
              size: const Size(70, 60),
              painter: _HouseIconPainter(),
            ),
            // Orange dot
            Positioned(
              top: 20,
              child: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent,
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HouseIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    // Roof lines
    path.moveTo(size.width / 2, 0);
    path.lineTo(0, size.height * 0.4);
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height * 0.4);

    // House body
    path.moveTo(size.width * 0.1, size.height * 0.4);
    path.lineTo(size.width * 0.1, size.height);
    path.lineTo(size.width * 0.9, size.height);
    path.lineTo(size.width * 0.9, size.height * 0.4);

    // Door
    path.moveTo(size.width * 0.38, size.height);
    path.lineTo(size.width * 0.38, size.height * 0.7);
    path.lineTo(size.width * 0.62, size.height * 0.7);
    path.lineTo(size.width * 0.62, size.height);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _LoadingDots extends StatefulWidget {
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final delay = i / 3;
            final anim = ((_controller.value + delay) % 1.0);
            final opacity = anim < 0.5 ? anim * 2 : (1.0 - anim) * 2;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: opacity.clamp(0.2, 1.0)),
              ),
            );
          }),
        );
      },
    );
  }
}
