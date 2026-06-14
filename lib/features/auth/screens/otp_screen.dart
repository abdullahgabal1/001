import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/auth_controller.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/app_button.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String email;
  const OtpScreen({super.key, required this.email});
  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _verify() async {
    if (_otpCtrl.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final ok = await ref.read(authStateProvider.notifier).verifyOtp(_otpCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      final isBroker = ref.read(authStateProvider).isBroker;
      context.go(isBroker ? AppRoutes.brokerDashboard : AppRoutes.home);
    } else {
      setState(() => _error = 'Invalid or expired OTP. Please try again.');
    }
  }

  @override
  void dispose() { _otpCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final defaultTheme = PinTheme(
      width: 52, height: 56,
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border, width: 1.5),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        color: AppColors.surface,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: const Row(children: [
                  Icon(Icons.arrow_back_ios, size: 16),
                  Text('Back', style: TextStyle(fontSize: 14)),
                ]),
              ),
              const SizedBox(height: 48),

              const Text('Verify Email', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700))
                  .animate().fadeIn().slideX(begin: -0.1),
              const SizedBox(height: 8),
              Text(
                'We sent a 6-digit code to\n${widget.email}',
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
              ).animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: 48),

              // OTP input
              Center(
                child: Pinput(
                  controller: _otpCtrl,
                  length: 6,
                  defaultPinTheme: defaultTheme,
                  focusedPinTheme: defaultTheme.copyDecorationWith(
                    border: Border.all(color: AppColors.primary, width: 2),
                    color: AppColors.surfaceSecondary,
                  ),
                  errorPinTheme: defaultTheme.copyDecorationWith(
                    border: Border.all(color: AppColors.error, width: 2),
                  ),
                  onCompleted: (_) => _verify(),
                  keyboardType: TextInputType.number,
                ),
              ).animate(delay: 200.ms).fadeIn().scale(begin: const Offset(0.9, 0.9)),

              if (_error != null) ...[
                const SizedBox(height: 16),
                Center(
                  child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                ).animate().shake(),
              ],

              const Spacer(),

              AppButton(
                label: 'Verify Account',
                onTap: _verify,
                isLoading: _loading,
              ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1),

              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text("Didn't receive code? Resend", style: TextStyle(color: AppColors.primary, fontSize: 13)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
