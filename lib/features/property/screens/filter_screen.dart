import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';

// Shared filter state — used by both FilterScreen and SearchScreen
class FilterState {
  final String? type;
  final int? bedrooms;
  final String? finishing;
  final double minPrice, maxPrice;
  final double minArea, maxArea;
  final String? city;
  final bool? isFeatured;

  const FilterState({this.type, this.bedrooms, this.finishing, this.minPrice = 0, this.maxPrice = 15000000, this.minArea = 0, this.maxArea = 500, this.city, this.isFeatured});

  FilterState copyWith({String? type, int? bedrooms, String? finishing, double? minPrice, double? maxPrice, double? minArea, double? maxArea, String? city, bool? isFeatured}) =>
    FilterState(type: type ?? this.type, bedrooms: bedrooms ?? this.bedrooms, finishing: finishing ?? this.finishing, minPrice: minPrice ?? this.minPrice, maxPrice: maxPrice ?? this.maxPrice, minArea: minArea ?? this.minArea, maxArea: maxArea ?? this.maxArea, city: city ?? this.city, isFeatured: isFeatured ?? this.isFeatured);

  Map<String, dynamic> toQueryParams() {
    final m = <String, dynamic>{};
    if (type != null) m['property_type'] = type;
    if (bedrooms != null) m['bedrooms'] = bedrooms;
    if (finishing != null) m['finishing'] = finishing;
    if (minPrice > 0) m['min_price'] = minPrice.toInt();
    if (maxPrice < 15000000) m['max_price'] = maxPrice.toInt();
    if (minArea > 0) m['min_area'] = minArea.toInt();
    if (maxArea < 500) m['max_area'] = maxArea.toInt();
    if (city != null) m['city'] = city;
    if (isFeatured == true) m['is_featured'] = true;
    return m;
  }
}

final filterStateProvider = StateProvider<FilterState>((ref) => const FilterState());

class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({super.key});
  @override ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  late FilterState _local;

  final _types = ['apartment', 'villa', 'duplex', 'studio', 'townhouse'];
  final _finishings = ['super_lux', 'lux', 'semi_lux', 'core_shell', 'unfurnished'];
  final _finishLabels = {'super_lux': 'Super Lux', 'lux': 'Lux', 'semi_lux': 'Semi Lux', 'core_shell': 'Core & Shell', 'unfurnished': 'Unfurnished'};
  final _cities = ['Cairo', 'Giza', 'Alexandria', 'New Cairo', 'Sheikh Zayed', '6th of October', 'Maadi', 'Zamalek', 'Heliopolis', 'Nasr City'];

  @override
  void initState() {
    super.initState();
    _local = ref.read(filterStateProvider);
  }

  void _apply() {
    ref.read(filterStateProvider.notifier).state = _local;
    context.pop(_local.toQueryParams());
  }

  void _reset() => setState(() => _local = const FilterState());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        title: const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        actions: [TextButton(onPressed: _reset, child: const Text('Reset', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)))],
      ),
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Property type
        const Text('Property Type', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate().fadeIn(),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: _types.map((t) {
          final sel = _local.type == t;
          return GestureDetector(
            onTap: () => setState(() => _local = _local.copyWith(type: sel ? null : t)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusCircle), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
              child: Text(t[0].toUpperCase() + t.substring(1), style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 13)),
            ),
          );
        }).toList()).animate(delay: 60.ms).fadeIn(),

        const SizedBox(height: 20),
        // Bedrooms
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Bedrooms', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          GestureDetector(onTap: () => setState(() => _local = _local.copyWith(bedrooms: null)), child: Text('Any', style: TextStyle(color: _local.bedrooms == null ? AppColors.accent : AppColors.textHint, fontSize: 13, fontWeight: FontWeight.w600))),
        ]).animate(delay: 100.ms).fadeIn(),
        const SizedBox(height: 10),
        Row(children: [1, 2, 3, 4, 5].map((n) {
          final sel = _local.bedrooms == n;
          return Expanded(child: GestureDetector(
            onTap: () => setState(() => _local = _local.copyWith(bedrooms: sel ? null : n)),
            child: Container(margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
              child: Center(child: Text(n == 5 ? '5+' : '$n', style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)))),
          ));
        }).toList()).animate(delay: 120.ms).fadeIn(),

        const SizedBox(height: 20),
        // Price range
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Price Range', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          Text('${(_local.minPrice / 1000000).toStringAsFixed(1)}M — ${(_local.maxPrice / 1000000).toStringAsFixed(1)}M EGP', style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600)),
        ]).animate(delay: 140.ms).fadeIn(),
        RangeSlider(
          values: RangeValues(_local.minPrice, _local.maxPrice),
          min: 0, max: 15000000, divisions: 150,
          activeColor: AppColors.primary, inactiveColor: AppColors.border,
          onChanged: (v) => setState(() => _local = _local.copyWith(minPrice: v.start, maxPrice: v.end)),
        ),

        const SizedBox(height: 8),
        // Area range
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Area (m²)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          Text('${_local.minArea.toInt()} — ${_local.maxArea.toInt()} m²', style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600)),
        ]).animate(delay: 160.ms).fadeIn(),
        RangeSlider(
          values: RangeValues(_local.minArea, _local.maxArea),
          min: 0, max: 500, divisions: 50,
          activeColor: AppColors.primary, inactiveColor: AppColors.border,
          onChanged: (v) => setState(() => _local = _local.copyWith(minArea: v.start, maxArea: v.end)),
        ),

        const SizedBox(height: 12),
        // City
        const Text('City', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate(delay: 200.ms).fadeIn(),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: _cities.map((c) {
          final sel = _local.city == c;
          return GestureDetector(
            onTap: () => setState(() => _local = _local.copyWith(city: sel ? null : c)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusCircle), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
              child: Text(c, style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
            ),
          );
        }).toList()).animate(delay: 220.ms).fadeIn(),

        const SizedBox(height: 20),
        // Finishing
        const Text('Finishing', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate(delay: 260.ms).fadeIn(),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: _finishings.map((f) {
          final sel = _local.finishing == f;
          return GestureDetector(
            onTap: () => setState(() => _local = _local.copyWith(finishing: sel ? null : f)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusCircle), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
              child: Text(_finishLabels[f] ?? f, style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
            ),
          );
        }).toList()).animate(delay: 280.ms).fadeIn(),

        const SizedBox(height: 20),
        // Featured only toggle
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            const Icon(Icons.star_outline, color: AppColors.accent, size: 20),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Featured Properties Only', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              Text('Show only promoted listings', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ])),
            Switch(value: _local.isFeatured == true, onChanged: (v) => setState(() => _local = _local.copyWith(isFeatured: v ? true : null)), activeThumbColor: AppColors.primary),
          ]),
        ).animate(delay: 320.ms).fadeIn(),

        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: _apply,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size(double.infinity, AppSizes.buttonHeight), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg))),
          child: const Text('Apply Filters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        ).animate(delay: 360.ms).fadeIn(),
        const SizedBox(height: 40),
      ])),
    );
  }
}
