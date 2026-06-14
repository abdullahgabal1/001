import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/router/app_router.dart';
import '../../auth/controllers/auth_controller.dart';

final brokerDashboardProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final resp = await api.dio.get(ApiEndpoints.brokerDashboard);
    if (resp.data['success'] == true) return Map<String, dynamic>.from(resp.data['data'] ?? {});
    return {};
  } catch (_) { return {}; }
});

class BrokerDashboardScreen extends ConsumerWidget {
  const BrokerDashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;
    final data = ref.watch(brokerDashboardProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Broker Dashboard', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              Text(user?.fullName ?? 'Broker', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ]).animate().fadeIn(),
            Stack(children: [
              CircleAvatar(radius: 21, backgroundColor: AppColors.accent, child: Text(user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'B', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18))),
              Positioned(top: 0, right: 0, child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle))),
            ]).animate().fadeIn(),
          ]),
        )),
        SliverToBoxAdapter(child: data.when(
          loading: () => const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AppColors.primary))),
          error: (_, __) => const Center(child: Text('Failed to load dashboard')),
          data: (d) {
            final leads = d['leads'] as Map? ?? {};
            final props = d['properties'] as Map? ?? {};
            d['subscription'] as Map? ?? {};
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                // Stats grid
                GridView.count(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.4, children: [
                  _StatCard(value: '${props['active'] ?? 0}', label: 'Active Listings', change: '+3', positive: true),
                  _StatCard(value: '${leads['total'] ?? 0}', label: 'Total Leads', change: '+${leads['new_this_week'] ?? 0} new', positive: true),
                  _StatCard(value: '${d['rating'] ?? 0}', label: 'Rating', change: 'out of 5', positive: true),
                  _StatCard(value: '${leads['conversion_rate'] ?? 0}%', label: 'Conversion', change: '', positive: true),
                ]).animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 20),
                // Recent Leads
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Recent Leads', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  GestureDetector(onTap: () => context.go(AppRoutes.brokerLeads), child: const Text('See all →', style: TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 12),
                const _LeadItem(name: 'Sara Mohamed', detail: 'Zamalek Apt · 3 beds', status: 'HOT').animate(delay: 200.ms).fadeIn().slideX(begin: -0.05),
                const _LeadItem(name: 'Ahmed Hassan', detail: 'Maadi Villa · 4 beds', status: 'NEW').animate(delay: 280.ms).fadeIn().slideX(begin: -0.05),
                const _LeadItem(name: 'Nour Khalil', detail: 'New Cairo Apt · 2 beds', status: 'Cold').animate(delay: 360.ms).fadeIn().slideX(begin: -0.05),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: ElevatedButton.icon(
                    onPressed: () => context.go(AppRoutes.addListing),
                    icon: const Icon(Icons.add, size: 18), label: const Text('+ Add Listing'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, minimumSize: const Size(0, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd))),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: OutlinedButton(
                    onPressed: () => context.go(AppRoutes.brokerLeads),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd))),
                    child: const Text('Get More Leads', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  )),
                ]).animate(delay: 400.ms).fadeIn(),
                const SizedBox(height: 100),
              ]),
            );
          },
        )),
      ])),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label, change;
  final bool positive;
  const _StatCard({required this.value, required this.label, required this.change, required this.positive});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      if (change.isNotEmpty) Text(change, style: TextStyle(fontSize: 11, color: positive ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _LeadItem extends StatelessWidget {
  final String name, detail, status;
  const _LeadItem({required this.name, required this.detail, required this.status});
  @override
  Widget build(BuildContext context) {
    final Color statusColor = status == 'HOT' ? AppColors.leadHot : status == 'NEW' ? AppColors.leadNew : AppColors.leadCold;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        CircleAvatar(radius: 20, backgroundColor: AppColors.surfaceSecondary, child: Text(name[0], style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text(detail, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
          child: Text(status, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}
