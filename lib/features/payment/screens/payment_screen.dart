import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/router/app_router.dart';

final _paymentMethodProvider = StateProvider<String>((ref) => 'card');

class PaymentScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> paymentData;
  const PaymentScreen({super.key, required this.paymentData});
  @override ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _showWebview = false;
  bool _loading = false;
  late WebViewController _webCtrl;

  @override
  void initState() {
    super.initState();
    // If payment_key was already passed (e.g. from subscription), open directly
    if (widget.paymentData.containsKey('url')) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPaymobIframe(widget.paymentData['url'] as String));
    }
  }

  void _openPaymobIframe(String url) {
    _webCtrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (req) {
          // Detect Paymob success/failure redirect
          if (req.url.contains('success=true') || req.url.contains('/success')) {
            _webCtrl.clearCache();
            if (mounted) {
              setState(() => _showWebview = false);
              _showSuccessDialog();
            }
            return NavigationDecision.prevent;
          }
          if (req.url.contains('success=false') || req.url.contains('/failure')) {
            if (mounted) {
              setState(() => _showWebview = false);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment failed. Please try again.'), backgroundColor: AppColors.error));
            }
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(url));
    setState(() => _showWebview = true);
  }

  Future<void> _initiatePayment() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      final resp = await api.dio.post(ApiEndpoints.initiatePayment, data: {
        'type': widget.paymentData['type'] ?? 'lead_purchase',
        'amount': widget.paymentData['amount'] ?? 16000, // piasters
        'object_id': widget.paymentData['object_id'],
      });
      if (resp.data['success'] == true) {
        final iframeUrl = resp.data['data']['iframe_url'] as String;
        _openPaymobIframe(iframeUrl);
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to initiate payment'), backgroundColor: AppColors.error));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Network error. Please try again.'), backgroundColor: AppColors.error));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 70, height: 70, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 40)),
          const SizedBox(height: 16),
          const Text('Payment Successful!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Your payment has been processed successfully.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); context.go(AppRoutes.home); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size(double.infinity, 46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Done', style: TextStyle(color: Colors.white)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final method = ref.watch(_paymentMethodProvider);

    if (_showWebview) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.surface, elevation: 0,
          leading: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _showWebview = false)),
          title: const Text('Complete Payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        body: WebViewWidget(controller: _webCtrl),
      );
    }

    final amount = (widget.paymentData['amount'] as int? ?? 15000) / 100;
    const platformFee = 10.0;
    final total = amount + platformFee;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()),
        title: const Text('Payment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Property card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              Container(width: 52, height: 52, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.home_outlined, color: AppColors.primary, size: 28)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.paymentData['title']?.toString() ?? 'Zamalek Luxury Apt', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(widget.paymentData['subtitle']?.toString() ?? 'Visit booking fee', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const Text('Wed 17 Jun · 2:00 PM', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ])),
              Text('EGP ${amount.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 15)),
            ]),
          ).animate().fadeIn(),
          const SizedBox(height: 24),
          const Text('Payment Method', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate(delay: 100.ms).fadeIn(),
          const SizedBox(height: 12),
          ...[
            ('card', 'Credit / Debit Card', 'Visa, Mastercard', Icons.credit_card),
            ('bank', 'Bank Transfer', 'Instant transfer', Icons.account_balance_outlined),
            ('fawry', 'Fawry', 'Pay at Fawry outlet', Icons.store_outlined),
            ('vodafone', 'Vodafone Cash', 'Mobile wallet', Icons.phone_android_outlined),
          ].asMap().entries.map((e) {
            final i = e.key; final item = e.value;
            final sel = method == item.$1;
            return GestureDetector(
              onTap: () => ref.read(_paymentMethodProvider.notifier).state = item.$1,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  border: Border.all(color: sel ? AppColors.primary : AppColors.border, width: sel ? 2 : 1),
                ),
                child: Row(children: [
                  Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(8)), child: Icon(item.$4, color: AppColors.primary, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(item.$3, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ])),
                  // ignore: deprecated_member_use
                  Radio<String>(value: item.$1, groupValue: method, onChanged: (v) => ref.read(_paymentMethodProvider.notifier).state = v!, activeColor: AppColors.primary),
                ]),
              ),
            ).animate(delay: Duration(milliseconds: 150 + i * 60)).fadeIn().slideX(begin: 0.05);
          }),
          const SizedBox(height: 20),
          // Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Booking Fee', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                Text('EGP ${amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14)),
              ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Platform Fee', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                Text('EGP ${platformFee.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14)),
              ]),
              const Divider(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text('EGP ${total.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 18)),
              ]),
            ]),
          ).animate(delay: 400.ms).fadeIn(),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: _loading ? null : _initiatePayment,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size(double.infinity, AppSizes.buttonHeight), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg))),
            child: _loading
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : Text('Pay EGP ${total.toStringAsFixed(0)} Now →', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          ).animate(delay: 450.ms).fadeIn(),
          const SizedBox(height: 8),
          const Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.lock_outline, size: 14, color: AppColors.textHint),
            SizedBox(width: 4),
            Text('Secured by Paymob · SSL Encrypted', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
          ])).animate(delay: 500.ms).fadeIn(),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}
