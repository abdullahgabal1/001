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

class BrokerRegisterScreen extends ConsumerStatefulWidget {
  const BrokerRegisterScreen({super.key});
  @override
  ConsumerState<BrokerRegisterScreen> createState() => _BrokerRegisterScreenState();
}

class _BrokerRegisterScreenState extends ConsumerState<BrokerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_nameCtrl, _emailCtrl, _phoneCtrl, _passwordCtrl, _companyCtrl, _licenseCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authStateProvider.notifier).registerBroker(
      email: _emailCtrl.text,
      fullName: _nameCtrl.text,
      password: _passwordCtrl.text,
      phone: _phoneCtrl.text.isEmpty ? null : _phoneCtrl.text,
      companyName: _companyCtrl.text.isEmpty ? null : _companyCtrl.text,
      licenseNumber: _licenseCtrl.text.isEmpty ? null : _licenseCtrl.text,
    );
    if (!mounted) return;
    if (ok) context.go(Uri(path: AppRoutes.otp, queryParameters: {'email': _emailCtrl.text}).toString());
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
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Row(children: [
                    Icon(Icons.arrow_back_ios, size: 16),
                    Text('Back'),
                  ]),
                ),
                const SizedBox(height: 24),
                Row(children: [
                  const Text('Broker Registration', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                    child: const Text('BROKER', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  ),
                ]).animate().fadeIn(),
                const Text('Create your broker account', style: TextStyle(color: AppColors.textSecondary, fontSize: 14))
                    .animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 28),

                if (auth.error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text(auth.error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                  ),
                  const SizedBox(height: 16),
                ],

                AppTextField(controller: _nameCtrl, label: 'FULL NAME', hint: 'Mohamed Al-Sayed',
                    validator: (v) => Validators.required(v, 'Name'), textInputAction: TextInputAction.next)
                    .animate(delay: 150.ms).fadeIn(),
                const SizedBox(height: 12),
                AppTextField(controller: _emailCtrl, label: 'EMAIL ADDRESS', hint: 'broker@example.com',
                    keyboardType: TextInputType.emailAddress, validator: Validators.email, textInputAction: TextInputAction.next)
                    .animate(delay: 200.ms).fadeIn(),
                const SizedBox(height: 12),
                AppTextField(controller: _phoneCtrl, label: 'PHONE NUMBER', hint: '+20 100 000 0000',
                    keyboardType: TextInputType.phone, validator: Validators.phone, textInputAction: TextInputAction.next)
                    .animate(delay: 250.ms).fadeIn(),
                const SizedBox(height: 12),
                AppTextField(controller: _companyCtrl, label: 'COMPANY NAME (optional)', hint: 'Al-Sayed Real Estate',
                    textInputAction: TextInputAction.next)
                    .animate(delay: 300.ms).fadeIn(),
                const SizedBox(height: 12),
                AppTextField(controller: _licenseCtrl, label: 'LICENSE NUMBER (optional)', hint: 'REA-2024-XXXXX',
                    textInputAction: TextInputAction.next)
                    .animate(delay: 350.ms).fadeIn(),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _passwordCtrl, label: 'PASSWORD', hint: 'Min 8 characters',
                  obscureText: _obscure, validator: Validators.password, textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _register(),
                  suffix: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.textHint, size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ).animate(delay: 400.ms).fadeIn(),
                const SizedBox(height: 28),
                AppButton(label: 'Create Broker Account', onTap: _register, isLoading: auth.isLoading, backgroundColor: AppColors.primary)
                    .animate(delay: 450.ms).fadeIn(),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already registered?  ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.login),
                      child: const Text('Sign In', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 13)),
                    ),
                  ],
                ).animate(delay: 500.ms).fadeIn(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
