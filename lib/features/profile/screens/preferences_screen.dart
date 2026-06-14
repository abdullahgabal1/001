import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/widgets/app_button.dart';

class PreferencesScreen extends ConsumerStatefulWidget {
  const PreferencesScreen({super.key});
  @override ConsumerState<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends ConsumerState<PreferencesScreen> {
  RangeValues _priceRange = const RangeValues(500000, 5000000);
  int? _bedrooms;
  final Set<String> _types = {};
  bool _loading = false;

  final _propTypes = ['apartment', 'villa', 'duplex', 'studio', 'townhouse'];

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      await api.dio.put(ApiEndpoints.preferences, data: {
        'min_price': _priceRange.start.toInt(),
        'max_price': _priceRange.end.toInt(),
        if (_bedrooms != null) 'bedrooms': _bedrooms,
        if (_types.isNotEmpty) 'property_types': _types.toList(),
      });
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preferences saved ✅'), backgroundColor: AppColors.success)); context.pop(); }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Save failed'), backgroundColor: AppColors.error));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(backgroundColor: AppColors.background, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()), title: const Text('Preferences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
    body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Help AI find better matches for you', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)).animate().fadeIn(),
      const SizedBox(height: 24),
      const Text('Price Range', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate(delay: 50.ms).fadeIn(),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('EGP ${(_priceRange.start / 1000000).toStringAsFixed(1)}M', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
        Text('EGP ${(_priceRange.end / 1000000).toStringAsFixed(1)}M', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
      ]),
      RangeSlider(values: _priceRange, min: 0, max: 15000000, divisions: 150, activeColor: AppColors.primary, inactiveColor: AppColors.border, onChanged: (v) => setState(() => _priceRange = v)),
      const SizedBox(height: 20),
      const Text('Bedrooms', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate(delay: 100.ms).fadeIn(),
      const SizedBox(height: 10),
      Row(children: [null, 1, 2, 3, 4, 5].map((n) {
        final sel = _bedrooms == n;
        return Expanded(child: GestureDetector(
          onTap: () => setState(() => _bedrooms = n),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
            child: Center(child: Text(n == null ? 'Any' : (n == 5 ? '5+' : '$n'), style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13))),
          ),
        ));
      }).toList()).animate(delay: 150.ms).fadeIn(),
      const SizedBox(height: 20),
      const Text('Property Types', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate(delay: 200.ms).fadeIn(),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: _propTypes.asMap().entries.map((e) {
        final t = e.value; final sel = _types.contains(t);
        return GestureDetector(
          onTap: () => setState(() { if (sel) {
            _types.remove(t);
          } else {
            _types.add(t);
          } }),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusCircle), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
            child: Text(t[0].toUpperCase() + t.substring(1), style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ).animate(delay: Duration(milliseconds: 220 + e.key * 40)).fadeIn();
      }).toList()),
      const SizedBox(height: 32),
      AppButton(label: 'Save Preferences', onTap: _save, isLoading: _loading).animate(delay: 350.ms).fadeIn(),
    ]))),
  );
}
