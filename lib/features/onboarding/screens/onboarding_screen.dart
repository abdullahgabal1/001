import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';

class _OnboardingPage {
  final String title;
  final String titleAccent;
  final String subtitle;
  final Color bgColor;
  _OnboardingPage({
    required this.title,
    required this.titleAccent,
    required this.subtitle,
    required this.bgColor,
  });
}

final _pages = [
  _OnboardingPage(
    title: 'Find your dream\n',
    titleAccent: 'home with AI',
    subtitle: 'Smart matching technology finds\nthe perfect property for you.',
    bgColor: AppColors.primary,
  ),
  _OnboardingPage(
    title: 'Connect with\n',
    titleAccent: 'top brokers',
    subtitle: 'Get leads, book visits and manage\ndeals all in one place.',
    bgColor: AppColors.primaryDark,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _current = 0;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Pages
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) => _OnboardingPageWidget(page: _pages[i]),
          ),

          // Skip button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _finish,
                  child: const Text('Skip', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ),
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Page indicator
                  SmoothPageIndicator(
                    controller: _controller,
                    count: _pages.length,
                    effect: const ExpandingDotsEffect(
                      activeDotColor: AppColors.accent,
                      dotColor: Colors.white38,
                      dotHeight: 8,
                      dotWidth: 8,
                      expansionFactor: 3,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Next / Get Started
                  ElevatedButton(
                    onPressed: () {
                      if (_current < _pages.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _finish();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      ),
                    ),
                    child: Text(
                      _current < _pages.length - 1 ? 'Next →' : 'Get Started →',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _finish,
                    child: const Text('Skip for now', style: TextStyle(color: Colors.white54, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageWidget extends StatelessWidget {
  final _OnboardingPage page;
  const _OnboardingPageWidget({required this.page});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: page.bgColor,
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 1),
            // Ripple + Logo
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer rings
                for (final s in [260.0, 200.0, 140.0])
                  Container(
                    width: s, height: s,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
                    ),
                  ),
                // Logo box
                Container(
                  width: 130, height: 130,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(size: const Size(72, 62), painter: _HousePainter()),
                      Positioned(
                        top: 22,
                        child: Container(
                          width: 14, height: 14,
                          decoration: const BoxDecoration(
                            color: AppColors.accent, shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: AppColors.accent, blurRadius: 8, spreadRadius: 2)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
                .animate()
                .scale(duration: 700.ms, curve: Curves.elasticOut, begin: const Offset(0.7, 0.7))
                .fadeIn(duration: 500.ms),

            const Spacer(flex: 1),

            // Text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  RichText(
                    textAlign: TextAlign.left,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: page.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        TextSpan(
                          text: page.titleAccent,
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 12),
                  Text(
                    page.subtitle,
                    style: const TextStyle(color: Colors.white60, fontSize: 15, height: 1.6),
                  ).animate(delay: 350.ms).fadeIn(),
                ],
              ),
            ),
            const SizedBox(height: 180),
          ],
        ),
      ),
    );
  }
}

class _HousePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(0, size.height * 0.4)
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height * 0.4)
      ..moveTo(size.width * 0.1, size.height * 0.4)
      ..lineTo(size.width * 0.1, size.height)
      ..lineTo(size.width * 0.9, size.height)
      ..lineTo(size.width * 0.9, size.height * 0.4)
      ..moveTo(size.width * 0.38, size.height)
      ..lineTo(size.width * 0.38, size.height * 0.7)
      ..lineTo(size.width * 0.62, size.height * 0.7)
      ..lineTo(size.width * 0.62, size.height);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_) => false;
}
