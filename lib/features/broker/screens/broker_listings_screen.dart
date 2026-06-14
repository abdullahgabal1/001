import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/router/app_router.dart';

final brokerListingsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.brokerListings);
    return List<Map<String, dynamic>>.from(r.data['data']?['results'] ?? []);
  } catch (_) {
    return [];
  }
});

class BrokerListingsScreen extends ConsumerWidget {
  const BrokerListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(brokerListingsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('My Listings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        actions: [
          IconButton(icon: const Icon(Icons.add, color: AppColors.primary), onPressed: () => context.push(AppRoutes.addListing)),
        ],
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (_, __) => const Center(child: Text('Failed to load listings')),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.home_work_outlined, size: 64, color: AppColors.textHint),
              const SizedBox(height: 16),
              const Text('No listings yet', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => context.push(AppRoutes.addListing),
                icon: const Icon(Icons.add),
                label: const Text('Add your first listing'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ]));
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => ref.invalidate(brokerListingsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final p = items[i];
                final status = p['status'] as String? ?? 'active';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.home_outlined, color: AppColors.primary, size: 32)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${p['area_name'] ?? ''}, ${p['city'] ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(children: [
                        Text('EGP ${_fmt(p['price'])}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: status == 'active' ? AppColors.success.withValues(alpha: 0.1) : AppColors.border, borderRadius: BorderRadius.circular(10)),
                          child: Text(status, style: TextStyle(color: status == 'active' ? AppColors.success : AppColors.textHint, fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                        if (p['is_featured'] == true) ...[
                          const SizedBox(width: 6),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Text('FEATURED', style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w700))),
                        ],
                      ]),
                    ])),
                    Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('${p['views_count'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.textPrimary)),
                      const Text('views', style: TextStyle(fontSize: 10, color: AppColors.textHint)),
                    ]),
                  ]),
                ).animate(delay: Duration(milliseconds: i * 50)).fadeIn().slideY(begin: 0.05);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addListing),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ).animate(delay: 300.ms).scale(curve: Curves.elasticOut),
    );
  }

  String _fmt(dynamic v) {
    if (v == null) return '0';
    final n = int.tryParse(v.toString()) ?? 0;
    return n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}
