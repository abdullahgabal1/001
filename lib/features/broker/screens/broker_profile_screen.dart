import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/error_view.dart';
import '../../auth/controllers/auth_controller.dart';

final brokerProfileDataProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    // Fetch broker profile + dashboard summary in parallel
    final results = await Future.wait([
      api.dio.get(ApiEndpoints.brokerProfile),
      api.dio.get(ApiEndpoints.brokerDashboard),
    ]);
    final profileResp = results[0];
    final dashResp = results[1];

    final profile = (profileResp.data['data'] is List)
        ? (profileResp.data['data'] as List).isNotEmpty
            ? Map<String, dynamic>.from((profileResp.data['data'] as List).first)
            : <String, dynamic>{}
        : Map<String, dynamic>.from(profileResp.data['data'] ?? {});

    final dash = Map<String, dynamic>.from(dashResp.data['data'] ?? {});

    return {...profile, 'dashboard': dash};
  } catch (_) {
    return {};
  }
});

class BrokerProfileScreen extends ConsumerWidget {
  const BrokerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;
    final data = ref.watch(brokerProfileDataProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: data.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(brokerProfileDataProvider)),
        data: (profile) {
          final dash = profile['dashboard'] as Map? ?? {};
          final sub = (dash['subscription'] as Map?) ?? {};
          final leads = (dash['leads'] as Map?) ?? {};
          final props = (dash['properties'] as Map?) ?? {};
          final plan = profile['subscription_plan'] as String? ?? sub['plan'] as String? ?? 'free';
          final isVerified = profile['is_verified'] as bool? ?? false;
          final rating = (profile['rating'] as num?)?.toDouble() ?? 0.0;
          final companyName = profile['company_name'] as String?;
          final licenseNumber = profile['license_number'] as String?;
          final totalLeads = profile['total_leads'] as int? ?? leads['total'] as int? ?? 0;
          final subExpires = sub['expires'] as String?;

          return SafeArea(child: SingleChildScrollView(child: Column(children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              decoration: const BoxDecoration(color: AppColors.primary),
              child: Column(children: [
                // Avatar
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.accent,
                  child: Text(
                    user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'B',
                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user?.fullName ?? '', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                if (companyName != null && companyName.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(companyName, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
                Text(user?.email ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  // Verification badge
                  _Badge(
                    label: isVerified ? 'Verified' : 'Unverified',
                    color: isVerified ? AppColors.success : AppColors.warning,
                    icon: isVerified ? Icons.verified : Icons.warning_outlined,
                  ),
                  const SizedBox(width: 8),
                  // Plan badge
                  _Badge(
                    label: '${plan[0].toUpperCase()}${plan.substring(1)} Plan',
                    color: plan == 'elite' ? AppColors.accent : (plan == 'pro' ? AppColors.primary : Colors.white38),
                    icon: Icons.workspace_premium_outlined,
                  ),
                ]),
                if (rating > 0) ...[
                  const SizedBox(height: 10),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    ...List.generate(5, (i) => Icon(i < rating.round() ? Icons.star : Icons.star_outline, color: Colors.amber, size: 16)),
                    const SizedBox(width: 6),
                    Text('$rating', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ]),
                ],
              ]),
            ).animate().fadeIn(),

            // Stats row
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                _statCol('${props['active'] ?? 0}', 'Active Listings'),
                _divider(),
                _statCol('$totalLeads', 'Total Leads'),
                _divider(),
                _statCol('${leads['conversion_rate'] ?? 0}%', 'Conversion'),
              ]),
            ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.05),

            // License number
            if (licenseNumber != null && licenseNumber.isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                child: Row(children: [
                  const Icon(Icons.badge_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text('License: $licenseNumber', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ]),
              ).animate(delay: 130.ms).fadeIn(),

            // Subscription expiry
            if (subExpires != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                child: Row(children: [
                  const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text('Subscription expires: ${_fmtDate(subExpires)}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ]),
              ).animate(delay: 150.ms).fadeIn(),

            // Menu
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(children: [
                _Item(Icons.edit_outlined, 'Edit Profile', () => context.push(AppRoutes.editProfile)),
                _Item(Icons.workspace_premium_outlined, 'Subscription Plan', () => context.push(AppRoutes.subscription)),
                _Item(Icons.analytics_outlined, 'Analytics', () => context.push(AppRoutes.brokerAnalytics)),
                _Item(Icons.notifications_outlined, 'Notifications', () => context.push(AppRoutes.notifications)),
                _Item(Icons.tune, 'Preferences', () => context.push(AppRoutes.preferences)),
                _Item(Icons.help_outline, 'Help Center', () {}),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    await ref.read(authStateProvider.notifier).logout();
                    if (context.mounted) context.go(AppRoutes.login);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.logout, color: AppColors.error, size: 18),
                      SizedBox(width: 8),
                      Text('Sign Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600, fontSize: 15)),
                    ]),
                  ),
                ),
                const SizedBox(height: 32),
              ]),
            ).animate(delay: 180.ms).fadeIn(),
          ])));
        },
      ),
    );
  }

  String _fmtDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return iso;
    }
  }

  Widget _divider() => Container(width: 1, height: 36, color: AppColors.border);

  Widget _statCol(String value, String label) => Expanded(child: Column(children: [
    Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
    Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
  ]));
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  const _Badge({required this.label, required this.color, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.4))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Item(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(9)), child: Icon(icon, size: 18, color: AppColors.primary)),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        const Icon(Icons.chevron_right, color: AppColors.textHint, size: 18),
      ]),
    ),
  );
}
