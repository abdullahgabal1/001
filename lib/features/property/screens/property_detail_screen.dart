import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

final propertyDetailProvider = FutureProvider.autoDispose.family<Map<String,dynamic>, String>((ref, id) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.listingDetail(id));
    return Map<String,dynamic>.from(r.data['data'] ?? {});
  } catch (_) { return {}; }
});

class PropertyDetailScreen extends ConsumerWidget {
  final String propertyId;
  const PropertyDetailScreen({super.key, required this.propertyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(propertyDetailProvider(propertyId));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (_,__) => const Center(child: Text('Failed to load')),
        data: (p) {
          final amenities = List<String>.from(p['amenities'] ?? ['Pool','Parking','Gym','Security','Garden']);
          return CustomScrollView(slivers: [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              backgroundColor: AppColors.primary,
              leading: GestureDetector(
                onTap: () => context.pop(),
                child: Container(margin: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.arrow_back_ios, size: 16, color: AppColors.primary)),
              ),
              actions: [
                GestureDetector(
                  onTap: () async {
                    final api = ref.read(apiClientProvider);
                    await api.dio.post(ApiEndpoints.favorites, data: {'property': propertyId, 'source': 'manual'});
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to favorites ❤️'), backgroundColor: AppColors.success));
                  },
                  child: Container(margin: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.bookmark_outline, size: 20, color: AppColors.primary)),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: AppColors.surfaceSecondary,
                  child: Stack(alignment: Alignment.center, children: [
                    const Icon(Icons.home_outlined, size: 100, color: AppColors.primary),
                    Positioned(bottom: 16, left: 0, right: 0,
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) =>
                        Container(width: i == 0 ? 20 : 8, height: 8, margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(color: i == 0 ? AppColors.primary : AppColors.border, borderRadius: BorderRadius.circular(4))),
                      )),
                    ),
                  ]),
                ),
              ),
            ),
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(p['title'] ?? 'Zamalek Luxury Apartment', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
                  if ((p['match_score'] ?? 0) > 0)
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: AppColors.aiBadge.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)), child: Text('${p['match_score']}% Match', style: const TextStyle(color: AppColors.aiBadge, fontSize: 12, fontWeight: FontWeight.w700))),
                ]).animate().fadeIn(),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('${p['area_name'] ?? 'Zamalek'}, ${p['city'] ?? 'Cairo'}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ]).animate(delay: 50.ms).fadeIn(),
                const SizedBox(height: 16),
                Text('EGP ${_fmt(p['price'])}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)).animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 20),
                Row(children: [
                  _StatBox(value: '${p['bedrooms'] ?? 3}', label: 'Bedrooms'),
                  const SizedBox(width: 10),
                  _StatBox(value: '${p['bathrooms'] ?? 2}', label: 'Bathrooms'),
                  const SizedBox(width: 10),
                  _StatBox(value: '${p['area'] ?? 180}', label: 'm² Area'),
                ]).animate(delay: 150.ms).fadeIn(),
                const SizedBox(height: 24),
                const Text('About this property', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate(delay: 200.ms).fadeIn(),
                const SizedBox(height: 8),
                Text(p['description'] ?? 'Stunning Nile-view apartment in Zamalek. Recently renovated with premium finishes, open plan living and breathtaking panoramic views. Immediate delivery.',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6)).animate(delay: 250.ms).fadeIn(),
                const SizedBox(height: 20),
                const Text('Amenities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate(delay: 300.ms).fadeIn(),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: amenities.asMap().entries.map((e) =>
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(AppSizes.radiusCircle), border: Border.all(color: AppColors.border)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.check_circle_outline, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(e.value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    ]),
                  ).animate(delay: Duration(milliseconds: 350 + e.key * 40)).fadeIn(),
                ).toList()),
                const SizedBox(height: 20),
                if (p['payment_plan'] != null) ...[
                  const Text('Payment Plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(AppSizes.cardRadius)),
                    child: Row(children: [
                      const Icon(Icons.calendar_month_outlined, size: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('10% Down — 7 Years', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        Text('Monthly installment: EGP ${_fmt(p['monthly_installment'])}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ]),
                    ]),
                  ).animate(delay: 450.ms).fadeIn(),
                ],
                const SizedBox(height: 100),
              ]),
            )),
          ]);
        },
      ),
      bottomNavigationBar: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: const Icon(Icons.phone_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(
            onPressed: () => context.push('/book-visit/$propertyId'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size(0, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg))),
            child: const Text('Book a Visit →', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          )),
        ]),
      )),
    );
  }

  String _fmt(dynamic v) {
    if (v == null) return '4,200,000';
    final n = int.tryParse(v.toString()) ?? 0;
    return n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}

class _StatBox extends StatelessWidget {
  final String value, label;
  const _StatBox({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd), border: Border.all(color: AppColors.border)),
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
    ]),
  ));
}
