import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

final _leadFilterProvider = StateProvider<String>((ref) => 'all');
final leadsProvider = FutureProvider.autoDispose<List<Map<String,dynamic>>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final filter = ref.watch(_leadFilterProvider);
  try {
    final params = <String,dynamic>{};
    if (filter != 'all') params['status'] = filter;
    final r = await api.dio.get(ApiEndpoints.brokerLeads, queryParameters: params);
    return List<Map<String,dynamic>>.from(r.data['data']?['results'] ?? []);
  } catch (_) { return []; }
});

class BrokerLeadsScreen extends ConsumerWidget {
  const BrokerLeadsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_leadFilterProvider);
    final leads = ref.watch(leadsProvider);
    final filters = ['all','new','hot','warm','cold','converted'];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: AppColors.background, elevation: 0, title: const Text('Leads', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
      body: Column(children: [
        SizedBox(height: 44, child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: filters.length,
          separatorBuilder: (_,__) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final f = filters[i]; final sel = f == filter;
            return GestureDetector(
              onTap: () { ref.read(_leadFilterProvider.notifier).state = f; ref.invalidate(leadsProvider); },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
                child: Text(f[0].toUpperCase() + f.substring(1), style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 13)),
              ),
            );
          },
        )).animate().fadeIn(),
        const SizedBox(height: 8),
        Expanded(child: leads.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          error: (_,__) => const Center(child: Text('Failed to load leads')),
          data: (items) {
            if (items.isEmpty) {
              return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.people_outline, size: 64, color: AppColors.textHint),
              SizedBox(height: 16),
              Text('No leads yet', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              Text('Leads appear when users interact with your listings', style: TextStyle(fontSize: 13, color: AppColors.textHint), textAlign: TextAlign.center),
            ]));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final lead = items[i];
                final status = lead['status'] as String? ?? 'new';
                final statusColor = _statusColor(status);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(radius: 20, backgroundColor: AppColors.surfaceSecondary, child: Text((lead['buyer_name'] as String? ?? 'U')[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(lead['buyer_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        Text(lead['property_title'] ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ])),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)), child: Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700))),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      const Icon(Icons.phone_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(lead['buyer_phone'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(width: 16),
                      const Icon(Icons.email_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(child: Text(lead['buyer_email'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 10),
                    // Status update buttons
                    SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['new','hot','warm','converted'].map((s) =>
                      GestureDetector(
                        onTap: () async {
                          final api = ref.read(apiClientProvider);
                          await api.dio.patch(ApiEndpoints.leadStatus(lead['id']?.toString() ?? ''), data: {'status': s});
                          ref.invalidate(leadsProvider);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(color: status == s ? _statusColor(s) : AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(20)),
                          child: Text(s[0].toUpperCase() + s.substring(1), style: TextStyle(color: status == s ? Colors.white : AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                      )
                    ).toList())),
                  ]),
                ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideX(begin: 0.05);
              },
            );
          },
        )),
      ]),
    );
  }

  Color _statusColor(String s) {
    switch (s) { case 'hot': return AppColors.leadHot; case 'new': return AppColors.leadNew; case 'warm': return AppColors.leadWarm; case 'converted': return AppColors.success; default: return AppColors.leadCold; }
  }
}
