import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

final savedProvider = FutureProvider.autoDispose<List<Map<String,dynamic>>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.favorites);
    return List<Map<String,dynamic>>.from(r.data['data']?['results'] ?? []);
  } catch (_) { return []; }
});

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(savedProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        title: const Text('Saved Properties', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        actions: [
          TextButton(onPressed: () => ref.invalidate(savedProvider), child: const Text('Refresh', style: TextStyle(color: AppColors.accent))),
        ],
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (_,__) => const Center(child: Text('Failed to load saved properties')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.bookmark_outline, size: 64, color: AppColors.textHint),
            SizedBox(height: 16),
            Text('No saved properties yet', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
            SizedBox(height: 8),
            Text('Properties you save will appear here', style: TextStyle(fontSize: 13, color: AppColors.textHint)),
          ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final p = items[i]['property'] as Map<String,dynamic>? ?? items[i];
              return GestureDetector(
                onTap: () => context.push('/property/${p['id']}'),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    Container(
                      width: 90, height: 90,
                      decoration: const BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.horizontal(left: Radius.circular(AppSizes.cardRadius))),
                      child: const Icon(Icons.home_outlined, size: 40, color: AppColors.primary),
                    ),
                    Expanded(child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text('${p['area_name'] ?? ''}, ${p['city'] ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 6),
                        Text('EGP ${p['price'] ?? ''}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 4),
                        Row(children: [
                          _Chip('${p['bedrooms'] ?? 0} Beds'),
                          const SizedBox(width: 6),
                          _Chip('${p['area'] ?? 0} m²'),
                        ]),
                      ]),
                    )),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () async {
                          final api = ref.read(apiClientProvider);
                          await api.dio.delete(ApiEndpoints.favoriteDetail(items[i]['id']?.toString() ?? ''));
                          ref.invalidate(savedProvider);
                        },
                        child: const Icon(Icons.bookmark, color: AppColors.accent, size: 22),
                      ),
                    ),
                  ]),
                ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideX(begin: 0.05),
              );
            },
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(6)),
    child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
  );
}
