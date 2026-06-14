import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

final analyticsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.brokerDashboard);
    if (r.data['success'] == true) return Map<String, dynamic>.from(r.data['data'] ?? {});
    return {};
  } catch (_) { return {}; }
});

class BrokerAnalyticsScreen extends ConsumerWidget {
  const BrokerAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(analyticsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()),
        title: const Text('Analytics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (_, __) => const Center(child: Text('Failed to load analytics')),
        data: (d) {
          final leads = d['leads'] as Map? ?? {};
          final props = d['properties'] as Map? ?? {};
          final breakdown = leads['breakdown_by_status'] as List? ?? [];
          final topProps = props['top_by_views'] as List? ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // KPI cards
              const Text('Key Metrics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate().fadeIn(),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.3,
                children: [
                  _KpiCard('Total Leads', '${leads['total'] ?? 0}', Icons.people_outline, AppColors.primary),
                  _KpiCard('Converted', '${leads['converted'] ?? 0}', Icons.check_circle_outline, AppColors.success),
                  _KpiCard('Conversion Rate', '${leads['conversion_rate'] ?? 0}%', Icons.trending_up, AppColors.accent),
                  _KpiCard('Active Listings', '${props['active'] ?? 0}', Icons.home_outlined, AppColors.primaryLight),
                ],
              ).animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: 24),

              // Lead breakdown
              const Text('Leads by Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate(delay: 150.ms).fadeIn(),
              const SizedBox(height: 12),
              if (breakdown.isEmpty)
                _emptySection('No lead data yet')
              else
                ...breakdown.asMap().entries.map((e) {
                  final item = e.value as Map;
                  final status = item['status'] as String? ?? '';
                  final count = item['count'] as int? ?? 0;
                  final total = (leads['total'] as int? ?? 1).clamp(1, 999999);
                  final pct = count / total;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Row(children: [
                          Container(width: 10, height: 10, decoration: BoxDecoration(color: _statusColor(status), shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(status[0].toUpperCase() + status.substring(1), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        ]),
                        Text('$count leads', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      ]),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.border, color: _statusColor(status), minHeight: 6),
                      ),
                    ]),
                  ).animate(delay: Duration(milliseconds: 200 + e.key * 60)).fadeIn().slideX(begin: 0.05);
                }),

              const SizedBox(height: 24),

              // Top properties
              const Text('Top Properties by Views', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate(delay: 300.ms).fadeIn(),
              const SizedBox(height: 12),
              if (topProps.isEmpty)
                _emptySection('No property data yet')
              else
                ...topProps.asMap().entries.map((e) {
                  final i = e.key;
                  final p = e.value as Map;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                    child: Row(children: [
                      Container(width: 36, height: 36, decoration: BoxDecoration(color: i == 0 ? AppColors.accent.withValues(alpha: 0.15) : AppColors.surfaceSecondary, shape: BoxShape.circle), child: Center(child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w800, color: i == 0 ? AppColors.accent : AppColors.textSecondary)))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p['title'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text('${p['city'] ?? ''} · EGP ${p['price'] ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      ])),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text('${p['views_count'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary)),
                        const Text('views', style: TextStyle(fontSize: 10, color: AppColors.textHint)),
                      ]),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text('${p['lead_count'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.primary)),
                        const Text('leads', style: TextStyle(fontSize: 10, color: AppColors.textHint)),
                      ]),
                    ]),
                  ).animate(delay: Duration(milliseconds: 350 + i * 60)).fadeIn().slideX(begin: 0.05);
                }),
              const SizedBox(height: 40),
            ]),
          );
        },
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) { case 'hot': return AppColors.leadHot; case 'new': return AppColors.leadNew; case 'warm': return AppColors.leadWarm; case 'converted': return AppColors.success; default: return AppColors.leadCold; }
  }

  Widget _emptySection(String msg) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
    child: Center(child: Text(msg, style: const TextStyle(color: AppColors.textHint, fontSize: 13))),
  );
}

class _KpiCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _KpiCard(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(icon, color: color, size: 20)),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ]),
    ]),
  );
}
