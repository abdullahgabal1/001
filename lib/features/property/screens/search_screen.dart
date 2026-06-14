import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/error_view.dart';
import 'filter_screen.dart';

final _searchQueryProvider = StateProvider<String>((ref) => '');
final _typeFilterProvider = StateProvider<String>((ref) => 'All');
final _bedroomsProvider = StateProvider<int?>((ref) => null);
final _priceRangeProvider = StateProvider<RangeValues>((ref) => const RangeValues(0, 10000000));

// Combined provider that merges quick filters + advanced FilterScreen state
final searchResultsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final q = ref.watch(_searchQueryProvider);
  final type = ref.watch(_typeFilterProvider);
  final beds = ref.watch(_bedroomsProvider);
  final price = ref.watch(_priceRangeProvider);
  final advFilter = ref.watch(filterStateProvider);

  final params = <String, dynamic>{};

  // Search keyword
  if (q.isNotEmpty) params['search'] = q;

  // Quick type filter (takes precedence over advanced if set)
  if (type != 'All') {
    params['property_type'] = type.toLowerCase();
  } else if (advFilter.type != null) {
    params['property_type'] = advFilter.type;
  }

  // Bedrooms
  if (beds != null) {
    params['bedrooms'] = beds;
  } else if (advFilter.bedrooms != null) {
    params['bedrooms'] = advFilter.bedrooms;
  }

  // Price
  if (price.start > 0) params['min_price'] = price.start.toInt();
  if (price.end < 10000000) params['max_price'] = price.end.toInt();

  // Advanced filter overrides
  if (advFilter.minPrice > 0 && price.start == 0) params['min_price'] = advFilter.minPrice.toInt();
  if (advFilter.maxPrice < 15000000 && price.end == 10000000) params['max_price'] = advFilter.maxPrice.toInt();
  if (advFilter.minArea > 0) params['min_area'] = advFilter.minArea.toInt();
  if (advFilter.maxArea < 500) params['max_area'] = advFilter.maxArea.toInt();
  if (advFilter.city != null) params['city'] = advFilter.city;
  if (advFilter.finishing != null) params['finishing'] = advFilter.finishing;
  if (advFilter.isFeatured == true) params['is_featured'] = true;

  try {
    final r = await api.dio.get(ApiEndpoints.listings, queryParameters: params);
    return List<Map<String, dynamic>>.from(r.data['data']?['results'] ?? []);
  } catch (_) {
    return [];
  }
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  final _types = ['All', 'Apartment', 'Villa', 'Duplex', 'Studio'];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Count how many advanced filters are active
  int get _activeFilterCount {
    final f = ref.read(filterStateProvider);
    int c = 0;
    if (f.type != null) c++;
    if (f.bedrooms != null) c++;
    if (f.finishing != null) c++;
    if (f.city != null) c++;
    if (f.minPrice > 0 || f.maxPrice < 15000000) c++;
    if (f.minArea > 0 || f.maxArea < 500) c++;
    if (f.isFeatured == true) c++;
    return c;
  }

  @override
  Widget build(BuildContext context) {
    final selectedType = ref.watch(_typeFilterProvider);
    final beds = ref.watch(_bedroomsProvider);
    final price = ref.watch(_priceRangeProvider);
    final results = ref.watch(searchResultsProvider);
    final filterCount = _activeFilterCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Find Property', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)).animate().fadeIn(),
            const SizedBox(height: 12),

            // Search bar + filter icon
            Row(children: [
              Expanded(child: TextField(
                controller: _ctrl,
                onChanged: (v) => ref.read(_searchQueryProvider.notifier).state = v,
                decoration: InputDecoration(
                  hintText: 'Search by area, title, city...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textHint),
                  suffixIcon: _ctrl.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.close, size: 18, color: AppColors.textHint), onPressed: () { _ctrl.clear(); ref.read(_searchQueryProvider.notifier).state = ''; })
                      : null,
                  filled: true, fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd), borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd), borderSide: const BorderSide(color: AppColors.border)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              )),
              const SizedBox(width: 10),
              // Filter button — opens FilterScreen and applies result
              GestureDetector(
                onTap: () async {
                  final result = await context.push<Map<String, dynamic>>(AppRoutes.filter);
                  if (result != null) {
                    // FilterScreen already updates filterStateProvider via pop
                    ref.invalidate(searchResultsProvider);
                  }
                },
                child: Stack(children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color: filterCount > 0 ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(color: filterCount > 0 ? AppColors.primary : AppColors.border),
                    ),
                    child: Icon(Icons.tune, color: filterCount > 0 ? Colors.white : AppColors.textPrimary, size: 20),
                  ),
                  if (filterCount > 0)
                    Positioned(top: 4, right: 4,
                      child: Container(width: 16, height: 16, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                        child: Center(child: Text('$filterCount', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))))),
                ]),
              ),
            ]).animate(delay: 80.ms).fadeIn(),

            const SizedBox(height: 10),

            // Type chips
            SizedBox(height: 36, child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _types.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final t = _types[i]; final sel = t == selectedType;
                return GestureDetector(
                  onTap: () => ref.read(_typeFilterProvider.notifier).state = t,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16), alignment: Alignment.center,
                    decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
                    child: Text(t, style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                );
              },
            )).animate(delay: 120.ms).fadeIn(),

            const SizedBox(height: 10),

            // Bedrooms quick filter
            Row(children: [
              const Text('Beds:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(width: 8),
              ...([null, 1, 2, 3, 4, 5].map((n) {
                final sel = beds == n;
                return GestureDetector(
                  onTap: () => ref.read(_bedroomsProvider.notifier).state = n,
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    width: 34, height: 30,
                    decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
                    child: Center(child: Text(n == null ? 'All' : (n == 5 ? '5+' : '$n'), style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 11))),
                  ),
                );
              }).toList()),
            ]).animate(delay: 150.ms).fadeIn(),

            const SizedBox(height: 8),

            // Price range
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Price: ${(price.start / 1000000).toStringAsFixed(1)}M — ${(price.end / 1000000).toStringAsFixed(1)}M EGP', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              if (price.start > 0 || price.end < 10000000)
                GestureDetector(
                  onTap: () => ref.read(_priceRangeProvider.notifier).state = const RangeValues(0, 10000000),
                  child: const Text('Reset', style: TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
            ]),
            RangeSlider(
              values: price, min: 0, max: 10000000, divisions: 100,
              activeColor: AppColors.primary, inactiveColor: AppColors.border,
              onChanged: (v) => ref.read(_priceRangeProvider.notifier).state = v,
            ),
          ]),
        ),

        // Results header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            results.when(
              loading: () => const Text('Searching...', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              error: (_, __) => const SizedBox(),
              data: (d) => Text('Results (${d.length})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            // Clear all filters
            if (filterCount > 0 || beds != null || ref.watch(_searchQueryProvider).isNotEmpty)
              GestureDetector(
                onTap: () {
                  ref.read(_searchQueryProvider.notifier).state = '';
                  ref.read(_typeFilterProvider.notifier).state = 'All';
                  ref.read(_bedroomsProvider.notifier).state = null;
                  ref.read(_priceRangeProvider.notifier).state = const RangeValues(0, 10000000);
                  ref.read(filterStateProvider.notifier).state = const FilterState();
                  _ctrl.clear();
                },
                child: const Text('Clear all', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
          ]),
        ),

        // Results list
        Expanded(child: results.when(
          loading: () => const LoadingView(message: 'Finding properties...'),
          error: (e, _) => ErrorView(message: 'Search failed. Please try again.', onRetry: () => ref.invalidate(searchResultsProvider)),
          data: (data) {
            if (data.isEmpty) {
              return EmptyView(
                title: 'No properties found',
                subtitle: 'Try adjusting your filters or search terms',
                icon: Icons.search_off,
                actionLabel: 'Clear Filters',
                onAction: () {
                  ref.read(_searchQueryProvider.notifier).state = '';
                  ref.read(_typeFilterProvider.notifier).state = 'All';
                  ref.read(_bedroomsProvider.notifier).state = null;
                  ref.read(_priceRangeProvider.notifier).state = const RangeValues(0, 10000000);
                  ref.read(filterStateProvider.notifier).state = const FilterState();
                  _ctrl.clear();
                },
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async => ref.invalidate(searchResultsProvider),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                itemCount: data.length,
                itemBuilder: (_, i) {
                  final p = data[i];
                  return GestureDetector(
                    onTap: () => context.push('/property/${p['id']}'),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                      child: Row(children: [
                        Stack(children: [
                          Container(width: 80, height: 80, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.home_outlined, color: AppColors.primary, size: 36)),
                          if (p['is_featured'] == true)
                            Positioned(top: 4, left: 4, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(6)), child: const Text('⭐', style: TextStyle(fontSize: 10)))),
                        ]),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p['title'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text('${p['area_name'] ?? ''}, ${p['city'] ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          const SizedBox(height: 6),
                          Text('EGP ${_fmt(p['price'])}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 15)),
                          const SizedBox(height: 4),
                          Row(children: [
                            _Tag('${p['bedrooms'] ?? 0} Beds'),
                            const SizedBox(width: 4),
                            _Tag('${p['area'] ?? 0} m²'),
                            if ((p['match_score'] as int? ?? 0) > 0) ...[
                              const SizedBox(width: 4),
                              _Tag('${p['match_score']}% Match', color: AppColors.aiBadge.withValues(alpha: 0.12), textColor: AppColors.aiBadge),
                            ],
                          ]),
                        ])),
                        const Icon(Icons.chevron_right, color: AppColors.textHint, size: 18),
                      ]),
                    ).animate(delay: Duration(milliseconds: i * 40)).fadeIn().slideY(begin: 0.04),
                  );
                },
              ),
            );
          },
        )),
      ])),
    );
  }

  String _fmt(dynamic v) {
    if (v == null) return '0';
    final n = int.tryParse(v.toString()) ?? 0;
    return n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? textColor;
  const _Tag(this.label, {this.color, this.textColor});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(color: color ?? AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(6)),
    child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: textColor ?? AppColors.textSecondary)),
  );
}
