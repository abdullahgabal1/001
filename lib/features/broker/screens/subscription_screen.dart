import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/error_view.dart';

final _billingProvider = StateProvider<bool>((ref) => true); // true=monthly

final currentPlanProvider = FutureProvider.autoDispose<String>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.brokerDashboard);
    if (r.data['success'] == true) {
      final sub = r.data['data']?['subscription'] as Map?;
      return sub?['plan'] as String? ?? 'free';
    }
    return 'free';
  } catch (_) { return 'free'; }
});

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMonthly = ref.watch(_billingProvider);
    final planAsync = ref.watch(currentPlanProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()),
        title: const Text('Subscription Plans', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ),
      body: planAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(currentPlanProvider)),
        data: (currentPlan) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // Billing toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
              child: Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => ref.read(_billingProvider.notifier).state = true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(color: isMonthly ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                    child: Center(child: Text('Monthly', style: TextStyle(color: isMonthly ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.w600))),
                  ),
                )),
                Expanded(child: GestureDetector(
                  onTap: () => ref.read(_billingProvider.notifier).state = false,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(color: !isMonthly ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                    child: Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('Annual', style: TextStyle(color: !isMonthly ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)), child: const Text('-20%', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
                    ])),
                  ),
                )),
              ]),
            ).animate().fadeIn(),
            const SizedBox(height: 20),

            // Plan cards from real data
            ..._plans(isMonthly).asMap().entries.map((e) {
              final i = e.key; final plan = e.value;
              final isCurrent = currentPlan == plan['id'];
              return _PlanCard(
                plan: plan,
                isCurrent: isCurrent,
                isMonthly: isMonthly,
                onSelect: () => _handleUpgrade(context, ref, plan, isMonthly),
              ).animate(delay: Duration(milliseconds: 80 + i * 100)).fadeIn().slideY(begin: 0.08);
            }),

            const SizedBox(height: 20),
            // FAQ
            const _FaqCard('Can I cancel anytime?', 'Yes. Cancel before renewal and your plan stays active until the end of the billing period.'),
            const _FaqCard('What happens when I downgrade?', 'You keep your current features until the billing period ends, then move to the new plan.'),
            const _FaqCard('Are leads refundable?', 'Purchased leads are non-refundable but remain in your account permanently.'),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }

  Future<void> _handleUpgrade(BuildContext context, WidgetRef ref, Map<String, dynamic> plan, bool isMonthly) async {
    final price = isMonthly ? plan['monthlyPiasters'] as int : plan['annualPiasters'] as int;
    final api = ref.read(apiClientProvider);
    try {
      final resp = await api.dio.post(ApiEndpoints.initiatePayment, data: {'type': 'subscription', 'amount': price});
      if (resp.data['success'] == true && context.mounted) {
        context.push(AppRoutes.payment, extra: {
          'url': resp.data['data']['iframe_url'],
          'type': 'subscription',
          'title': '${plan['name']} Plan',
          'subtitle': isMonthly ? 'Monthly subscription' : 'Annual subscription (-20%)',
          'amount': price,
        });
      }
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to initiate payment'), backgroundColor: AppColors.error));
    }
  }

  List<Map<String, dynamic>> _plans(bool isMonthly) => [
    {
      'id': 'free',
      'name': 'Basic',
      'subtitle': 'For individual buyers',
      'monthlyPiasters': 0,
      'annualPiasters': 0,
      'highlighted': false,
      'features': ['Browse all listings', 'AI match score', 'Save up to 5 properties'],
      'disabled': ['No broker tools', 'No analytics'],
    },
    {
      'id': 'pro',
      'name': 'Pro',
      'subtitle': 'Best for active brokers',
      'monthlyPiasters': 29900,
      'annualPiasters': 23920,
      'highlighted': true,
      'badge': 'MOST POPULAR',
      'features': ['All Basic features', 'Unlimited listings', 'Buy up to 50 leads/mo', 'Analytics dashboard', 'Priority support'],
      'disabled': [],
    },
    {
      'id': 'elite',
      'name': 'Elite',
      'subtitle': 'For top agencies',
      'monthlyPiasters': 59900,
      'annualPiasters': 47920,
      'highlighted': false,
      'features': ['All Pro features', 'Unlimited leads', 'Featured listings boost', 'Dedicated account manager', 'Custom branding', 'API access'],
      'disabled': [],
    },
  ];
}

class _PlanCard extends StatelessWidget {
  final Map<String, dynamic> plan;
  final bool isCurrent, isMonthly;
  final VoidCallback onSelect;
  const _PlanCard({required this.plan, required this.isCurrent, required this.isMonthly, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final highlighted = plan['highlighted'] as bool;
    final price = isMonthly ? plan['monthlyPiasters'] as int : plan['annualPiasters'] as int;
    final priceStr = price == 0 ? 'Free' : 'EGP ${price ~/ 100}';
    final perStr = price == 0 ? 'forever' : (isMonthly ? '/month' : '/month (billed annually)');
    final features = List<String>.from(plan['features'] as List);
    final disabled = List<String>.from(plan['disabled'] as List);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: highlighted ? AppColors.primary : (isCurrent ? AppColors.accent : AppColors.border), width: highlighted || isCurrent ? 2 : 1),
        boxShadow: highlighted ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8))] : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(plan['name'] as String, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: highlighted ? Colors.white : AppColors.textPrimary)),
          Row(children: [
            if (isCurrent)
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(20)), child: const Text('CURRENT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5))),
            if (!isCurrent && plan.containsKey('badge')) ...[
              const SizedBox(width: 6),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: highlighted ? AppColors.accent : AppColors.primary, borderRadius: BorderRadius.circular(20)), child: Text(plan['badge'] as String, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
            ],
          ]),
        ]),
        const SizedBox(height: 4),
        Text(plan['subtitle'] as String, style: TextStyle(fontSize: 12, color: highlighted ? Colors.white60 : AppColors.textSecondary)),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(priceStr, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: highlighted ? Colors.white : AppColors.textPrimary)),
          Padding(padding: const EdgeInsets.only(bottom: 4, left: 4), child: Text(perStr, style: TextStyle(fontSize: 12, color: highlighted ? Colors.white54 : AppColors.textHint))),
        ]),
        const SizedBox(height: 16),
        ...features.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(children: [
            Icon(Icons.check_circle_rounded, size: 16, color: highlighted ? AppColors.accent : AppColors.success),
            const SizedBox(width: 8),
            Expanded(child: Text(f, style: TextStyle(fontSize: 13, color: highlighted ? Colors.white : AppColors.textPrimary))),
          ]),
        )),
        ...disabled.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(children: [
            Icon(Icons.cancel_outlined, size: 16, color: highlighted ? Colors.white30 : AppColors.textHint),
            const SizedBox(width: 8),
            Text(f, style: TextStyle(fontSize: 13, color: highlighted ? Colors.white30 : AppColors.textHint)),
          ]),
        )),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: isCurrent ? null : onSelect,
          style: ElevatedButton.styleFrom(
            backgroundColor: highlighted ? AppColors.accent : AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
            disabledBackgroundColor: Colors.white.withValues(alpha: 0.2),
            disabledForegroundColor: Colors.white54,
          ),
          child: Text(isCurrent ? '✓ Current Plan' : (price == 0 ? 'Downgrade to Basic' : 'Upgrade to ${plan['name']}'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        )),
      ]),
    );
  }
}

class _FaqCard extends StatefulWidget {
  final String q, a;
  const _FaqCard(this.q, this.a);
  @override
  State<_FaqCard> createState() => _FaqCardState();
}
class _FaqCardState extends State<_FaqCard> {
  bool _open = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _open = !_open),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(widget.q, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          Icon(_open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppColors.textHint),
        ]),
        if (_open) ...[const SizedBox(height: 8), Text(widget.a, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5))],
      ]),
    ),
  );
}
