import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/router/app_router.dart';

const _plans = [
  {'leads': 10, 'price': 49900, 'label': 'Starter', 'desc': 'Best for trying out'},
  {'leads': 50, 'price': 19900, 'label': 'Growth', 'desc': 'Most popular', 'badge': 'POPULAR'},
  {'leads': 200, 'price': 9900,  'label': 'Scale',   'desc': 'Best value', 'badge': 'BEST VALUE'},
];

class LeadPurchaseScreen extends ConsumerStatefulWidget {
  final String propertyId;
  const LeadPurchaseScreen({super.key, required this.propertyId});
  @override ConsumerState<LeadPurchaseScreen> createState() => _LeadPurchaseScreenState();
}

class _LeadPurchaseScreenState extends ConsumerState<LeadPurchaseScreen> {
  int _selected = 1;
  bool _loading = false;

  Future<void> _purchase() async {
    setState(() => _loading = true);
    try {
      final plan = _plans[_selected];
      final api = ref.read(apiClientProvider);
      final createResp = await api.dio.post('/brokers/lead-packages/purchase/', data: {
        'property': widget.propertyId,
        'lead_count': plan['leads'],
      });
      if (createResp.data['success'] != true) throw Exception('Failed to create purchase');
      final purchaseId = createResp.data['data']['id'];

      final payResp = await api.dio.post(ApiEndpoints.initiatePayment, data: {
        'type': 'lead_purchase',
        'amount': (plan['price'] as int) * (plan['leads'] as int),
        'object_id': purchaseId,
      });
      if (payResp.data['success'] == true && mounted) {
        context.push(AppRoutes.payment, extra: {
          'url': payResp.data['data']['iframe_url'],
          'type': 'lead_purchase',
          'title': '${plan['leads']} Leads Pack',
          'subtitle': 'Lead purchase for your listing',
          'amount': (plan['price'] as int) * (plan['leads'] as int),
        });
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchase failed. Please try again.'), backgroundColor: AppColors.error));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: AppColors.background, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()), title: const Text('Buy Leads', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))), child: const Row(children: [
          Icon(Icons.info_outline, color: AppColors.primary, size: 18),
          SizedBox(width: 10),
          Expanded(child: Text('Each lead = one interested buyer who saved or visited this property. Pricing is per-lead.', style: TextStyle(color: AppColors.primary, fontSize: 13, height: 1.4))),
        ])).animate().fadeIn(),
        const SizedBox(height: 24),
        const Text('Select a Package', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate(delay: 80.ms).fadeIn(),
        const SizedBox(height: 12),
        ..._plans.asMap().entries.map((e) {
          final i = e.key; final plan = e.value;
          final sel = i == _selected;
          final totalEgp = ((plan['price'] as int) * (plan['leads'] as int) / 100).toStringAsFixed(0);
          final perLead = ((plan['price'] as int) / 100).toStringAsFixed(0);
          return GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: sel ? AppColors.primary : AppColors.border, width: sel ? 2 : 1)),
              child: Row(children: [
                Container(width: 22, height: 22, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: sel ? Colors.white : AppColors.border, width: 2), color: sel ? Colors.white : Colors.transparent), child: sel ? Center(child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))) : null),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('${plan['leads']} Leads', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: sel ? Colors.white : AppColors.textPrimary)),
                    const SizedBox(width: 8),
                    if (plan.containsKey('badge'))
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)), child: Text(plan['badge'] as String, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700))),
                  ]),
                  Text('${plan['desc']} · EGP $perLead/lead', style: TextStyle(color: sel ? Colors.white70 : AppColors.textSecondary, fontSize: 12)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('EGP $totalEgp', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: sel ? Colors.white : AppColors.textPrimary)),
                  Text('total', style: TextStyle(color: sel ? Colors.white60 : AppColors.textHint, fontSize: 11)),
                ]),
              ]),
            ).animate(delay: Duration(milliseconds: 120 + i * 80)).fadeIn().slideX(begin: 0.05),
          );
        }),
        const SizedBox(height: 24),
        // Summary
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Package'), Text('${_plans[_selected]['leads']} leads')]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Price per lead'), Text('EGP ${((_plans[_selected]['price'] as int) / 100).toStringAsFixed(0)}')]),
            const Divider(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text('EGP ${((_plans[_selected]['price'] as int) * (_plans[_selected]['leads'] as int) / 100).toStringAsFixed(0)}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 18)),
            ]),
          ])).animate(delay: 350.ms).fadeIn(),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: _loading ? null : _purchase,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size(double.infinity, AppSizes.buttonHeight), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg)), disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.5)),
          child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : Text('Buy ${_plans[_selected]['leads']} Leads Now →', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
        ).animate(delay: 400.ms).fadeIn(),
        const SizedBox(height: 12),
        const Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.lock_outline, size: 14, color: AppColors.textHint), SizedBox(width: 4),
          Text('Secured by Paymob · SSL Encrypted', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
        ])).animate(delay: 450.ms).fadeIn(),
        const SizedBox(height: 40),
      ])),
    );
  }
}
