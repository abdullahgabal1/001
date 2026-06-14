import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/auth_controller.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/utils/validators.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to Terms of Service'), backgroundColor: AppColors.error),
      );
      return;
    }
    final ok = await ref.read(authStateProvider.notifier).register(
      email: _emailCtrl.text,
      fullName: _nameCtrl.text,
      password: _passwordCtrl.text,
      phone: _phoneCtrl.text.isEmpty ? null : _phoneCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      context.go(Uri(path: AppRoutes.otp, queryParameters: {'email': _emailCtrl.text}).toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingLg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Row(children: [
                    Icon(Icons.arrow_back_ios, size: 16, color: AppColors.textPrimary),
                    Text('Back', style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                  ]),
                ),
                const SizedBox(height: 24),

                const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary))
                    .animate().fadeIn().slideX(begin: -0.1),
                const Text('Join Aqar AI — it\'s free', style: TextStyle(fontSize: 14, color: AppColors.textSecondary))
                    .animate(delay: 100.ms).fadeIn(),

                const SizedBox(height: 32),

                if (auth.error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                    ),
                    child: Text(auth.error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                  ),
                  const SizedBox(height: 16),
                ],

                AppTextField(
                  controller: _nameCtrl,
                  label: 'FULL NAME',
                  hint: 'Ahmed Mohamed',
                  validator: (v) => Validators.required(v, 'Full name'),
                  textInputAction: TextInputAction.next,
                ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.1),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _emailCtrl,
                  label: 'EMAIL ADDRESS',
                  hint: 'ahmed@email.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  textInputAction: TextInputAction.next,
                ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _phoneCtrl,
                  label: 'PHONE NUMBER',
                  hint: '+20 100 000 0000',
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                  textInputAction: TextInputAction.next,
                ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.1),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _passwordCtrl,
                  label: 'PASSWORD',
                  hint: 'Min 8 characters',
                  obscureText: _obscure,
                  validator: Validators.password,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _register(),
                  suffix: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.textHint, size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1),

                const SizedBox(height: 20),

                // Terms checkbox
                GestureDetector(
                  onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          color: _agreedToTerms ? AppColors.primary : Colors.transparent,
                          border: Border.all(
                            color: _agreedToTerms ? AppColors.primary : AppColors.border,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: _agreedToTerms
                            ? const Icon(Icons.check, color: Colors.white, size: 14)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            children: [
                              const TextSpan(text: 'I agree to the '),
                              TextSpan(
                                text: 'Terms of Service',
                                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                                recognizer: TapGestureRecognizer()..onTap = () {},
                              ),
                              const TextSpan(text: '\nand '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                                recognizer: TapGestureRecognizer()..onTap = () {},
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 350.ms).fadeIn(),

                const SizedBox(height: 28),

                AppButton(
                  label: 'Create Account 🏠',
                  onTap: _register,
                  isLoading: auth.isLoading,
                  backgroundColor: AppColors.primary,
                ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account?  ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.login),
                      child: const Text('Sign In', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 13)),
                    ),
                  ],
                ).animate(delay: 450.ms).fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
