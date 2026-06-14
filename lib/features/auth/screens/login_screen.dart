import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/auth_controller.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/utils/validators.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authStateProvider.notifier).login(
          _emailCtrl.text,
          _passwordCtrl.text,
        );
    if (!mounted) return;
    if (ok) {
      final isBroker = ref.read(authStateProvider).isBroker;
      context.go(isBroker ? AppRoutes.brokerDashboard : AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Dark header area ──────────────────────────────────────────
            Container(
              height: size.height * 0.28,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(0),
                  bottomRight: Radius.circular(60),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo row
                      Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.home_outlined, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 10),
                          const Text('Aqar', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                          const Text('  AI', style: TextStyle(color: AppColors.accent, fontSize: 20, fontWeight: FontWeight.w700)),
                        ],
                      ).animate().fadeIn(duration: 400.ms),

                      const Spacer(),

                      const Text(
                        AppStrings.welcomeBack,
                        style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                      ).animate(delay: 100.ms).fadeIn().slideX(begin: -0.1),

                      const SizedBox(height: 4),

                      const Text(
                        AppStrings.signInSubtitle,
                        style: TextStyle(color: Colors.white60, fontSize: 14),
                      ).animate(delay: 150.ms).fadeIn(),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),

            // ── Form area ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(AppSizes.paddingLg),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 8),

                    // Error message
                    if (auth.error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(auth.error!, style: const TextStyle(color: AppColors.error, fontSize: 13))),
                          ],
                        ),
                      ).animate().shake(),

                    // Email
                    AppTextField(
                      controller: _emailCtrl,
                      label: AppStrings.emailAddress,
                      hint: 'ahmed@example.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                      textInputAction: TextInputAction.next,
                    ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1),

                    const SizedBox(height: 12),

                    // Password
                    AppTextField(
                      controller: _passwordCtrl,
                      label: AppStrings.password,
                      hint: '••••••',
                      obscureText: _obscure,
                      validator: Validators.password,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _login(),
                      suffix: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppColors.textHint, size: 20,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.1),

                    // Forgot password
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text('Forgot password?', style: TextStyle(color: AppColors.accent, fontSize: 13)),
                      ),
                    ).animate(delay: 300.ms).fadeIn(),

                    const SizedBox(height: 8),

                    // Sign In button
                    AppButton(
                      label: AppStrings.signIn,
                      onTap: _login,
                      isLoading: auth.isLoading,
                    ).animate(delay: 350.ms).fadeIn().slideY(begin: 0.1),

                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: TextStyle(color: AppColors.textHint))),
                        Expanded(child: Divider()),
                      ],
                    ).animate(delay: 400.ms).fadeIn(),
                    const SizedBox(height: 16),

                    // Login as Broker
                    OutlinedButton(
                      onPressed: () => context.go(AppRoutes.login), // broker login same screen, tab toggle
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Login as  ', style: TextStyle(color: AppColors.textPrimary, fontSize: 15)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('BROKER', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                          ),
                        ],
                      ),
                    ).animate(delay: 450.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Bottom links
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Just browsing?  ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.home),
                          child: const Text('Skip →', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('New here?  ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.register),
                          child: const Text('Create account', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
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
