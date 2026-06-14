import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';

class AddListingScreen extends ConsumerStatefulWidget {
  const AddListingScreen({super.key});
  @override
  ConsumerState<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends ConsumerState<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0;
  final _steps = ['Details', 'Rooms', 'Pricing', 'Publish'];

  // Step 0 - Details
  final _titleCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _areaNameCtrl = TextEditingController();
  final _floorCtrl = TextEditingController();
  final _areaSqmCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _type = 'apartment';
  String _finishing = 'super_lux';

  // Step 1 - Rooms
  int _bedrooms = 2, _bathrooms = 1, _living = 1, _kitchen = 1;

  // Step 2 - Pricing
  final _priceCtrl = TextEditingController();
  final _downPaymentCtrl = TextEditingController();
  final _yearsCtrl = TextEditingController();
  bool _hasPaymentPlan = false;

  // Step 3 - Amenities
  final Set<String> _amenities = {};
  String _publishFor = 'everyone'; // 'everyone' or 'first_visit'
  bool _loading = false;

  final _types = ['apartment', 'villa', 'duplex', 'studio', 'townhouse', 'penthouse'];
  final _finishings = {'super_lux': 'Super Lux', 'lux': 'Lux', 'semi_lux': 'Semi Lux', 'core_shell': 'Core & Shell', 'unfurnished': 'Unfurnished'};
  final _amenityList = ['Pool', 'Parking', 'Gym', 'Security', 'Garden', 'Elevator', 'Balcony', 'AC', 'Storage', 'Maid Room'];

  @override
  void dispose() {
    for (final c in [_titleCtrl, _cityCtrl, _areaNameCtrl, _floorCtrl, _areaSqmCtrl, _descCtrl, _priceCtrl, _downPaymentCtrl, _yearsCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _validateCurrentStep() {
    if (_step == 0) {
      if (_titleCtrl.text.trim().isEmpty) { _showErr('Title is required'); return false; }
      if (_cityCtrl.text.trim().isEmpty) { _showErr('City is required'); return false; }
      if (_areaNameCtrl.text.trim().isEmpty) { _showErr('Area name is required'); return false; }
      if (_areaSqmCtrl.text.trim().isEmpty) { _showErr('Area (m²) is required'); return false; }
    }
    if (_step == 2) {
      if (_priceCtrl.text.trim().isEmpty) { _showErr('Price is required'); return false; }
      if (_hasPaymentPlan && _downPaymentCtrl.text.trim().isEmpty) { _showErr('Down payment % is required'); return false; }
    }
    return true;
  }

  void _showErr(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.error));

  Future<void> _submit() async {
    if (!_validateCurrentStep()) return;
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      final body = <String, dynamic>{
        'title': _titleCtrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'area_name': _areaNameCtrl.text.trim(),
        'property_type': _type,
        'finishing': _finishing,
        'floor': int.tryParse(_floorCtrl.text.trim()) ?? 1,
        'area': int.tryParse(_areaSqmCtrl.text.trim()) ?? 0,
        'price': int.tryParse(_priceCtrl.text.trim().replaceAll(',', '')) ?? 0,
        'description': _descCtrl.text.trim(),
        'bedrooms': _bedrooms,
        'bathrooms': _bathrooms,
        'amenities': _amenities.toList(),
        'status': 'active',
      };
      if (_hasPaymentPlan) {
        final down = int.tryParse(_downPaymentCtrl.text.trim()) ?? 10;
        final years = int.tryParse(_yearsCtrl.text.trim()) ?? 5;
        final totalPrice = int.tryParse(_priceCtrl.text.trim().replaceAll(',', '')) ?? 0;
        final monthly = ((totalPrice * (1 - down / 100)) / (years * 12)).round();
        body['payment_plan'] = {'down_payment_pct': down, 'years': years, 'monthly_installment': monthly};
      }
      final resp = await api.dio.post(ApiEndpoints.listings, data: body);
      if (!mounted) return;
      if (resp.data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Listing published successfully! 🎉'), backgroundColor: AppColors.success));
        context.pop();
      } else {
        final msg = resp.data['message'] as String? ?? 'Failed to publish';
        _showErr(msg);
      }
    } catch (e) {
      _showErr('Network error. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()),
        title: const Text('Add New Listing', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [
        // Step indicator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(children: _steps.asMap().entries.map((e) {
            final i = e.key; final s = e.value;
            final done = i < _step; final current = i == _step;
            return Expanded(child: Column(children: [
              Row(children: [
                if (i > 0) Expanded(child: Container(height: 2, color: i <= _step ? AppColors.primary : AppColors.border)),
                Container(
                  width: 26, height: 26,
                  decoration: BoxDecoration(color: done ? AppColors.success : (current ? AppColors.primary : AppColors.border), shape: BoxShape.circle),
                  child: Center(child: done
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                ),
                if (i < _steps.length - 1) Expanded(child: Container(height: 2, color: i < _step ? AppColors.primary : AppColors.border)),
              ]),
              const SizedBox(height: 4),
              Text(s, style: TextStyle(fontSize: 10, color: current ? AppColors.primary : AppColors.textHint, fontWeight: current ? FontWeight.w600 : FontWeight.w400)),
            ]));
          }).toList()),
        ),

        // Step content
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(key: _formKey, child: [
            _buildStep0(),
            _buildStep1(),
            _buildStep2(),
            _buildStep3(),
          ][_step]),
        )),

        // Navigation buttons
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Row(children: [
            if (_step > 0) ...[
              Expanded(child: OutlinedButton(
                onPressed: () => setState(() => _step--),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, AppSizes.buttonHeight), side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg))),
                child: const Text('Back', style: TextStyle(color: AppColors.textPrimary)),
              )),
              const SizedBox(width: 12),
            ],
            Expanded(child: ElevatedButton(
              onPressed: _loading ? null : () {
                if (!_validateCurrentStep()) return;
                if (_step < _steps.length - 1) {
                  setState(() => _step++);
                } else {
                  _submit();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _step == _steps.length - 1 ? AppColors.accent : AppColors.primary,
                minimumSize: const Size(0, AppSizes.buttonHeight),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
                disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
              ),
              child: _loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : Text(_step == _steps.length - 1 ? 'Publish Listing 🚀' : 'Next →', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
            )),
          ]),
        ),
      ]),
    );
  }

  Widget _buildStep0() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    // Photo area
    GestureDetector(
      onTap: () {},
      child: Container(
        width: double.infinity, height: 130,
        decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.primary, width: 1.5)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 22)),
          const SizedBox(height: 8),
          const Text('Upload Property Photos', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14)),
          const Text('Tap to add up to 20 photos', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ]),
      ),
    ).animate().fadeIn(),
    const SizedBox(height: 16),
    AppTextField(controller: _titleCtrl, label: 'PROPERTY TITLE *', hint: 'Zamalek Luxury Apartment, 3BR', validator: (v) => Validators.required(v, 'Title'), textInputAction: TextInputAction.next).animate(delay: 60.ms).fadeIn(),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: AppTextField(controller: _cityCtrl, label: 'CITY *', hint: 'Cairo', validator: (v) => Validators.required(v, 'City'), textInputAction: TextInputAction.next).animate(delay: 90.ms).fadeIn()),
      const SizedBox(width: 12),
      Expanded(child: AppTextField(controller: _areaNameCtrl, label: 'AREA *', hint: 'Zamalek', validator: (v) => Validators.required(v, 'Area'), textInputAction: TextInputAction.next).animate(delay: 110.ms).fadeIn()),
    ]),
    const SizedBox(height: 12),
    const Text('Property Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)).animate(delay: 130.ms).fadeIn(),
    const SizedBox(height: 8),
    Wrap(spacing: 8, runSpacing: 8, children: _types.map((t) {
      final sel = _type == t;
      return GestureDetector(
        onTap: () => setState(() => _type = t),
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.border)), child: Text(t[0].toUpperCase() + t.substring(1), style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500))),
      );
    }).toList()).animate(delay: 150.ms).fadeIn(),
    const SizedBox(height: 12),
    const Text('Finishing', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)).animate(delay: 180.ms).fadeIn(),
    const SizedBox(height: 8),
    Wrap(spacing: 8, runSpacing: 8, children: _finishings.entries.map((e) {
      final sel = _finishing == e.key;
      return GestureDetector(
        onTap: () => setState(() => _finishing = e.key),
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.border)), child: Text(e.value, style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500))),
      );
    }).toList()).animate(delay: 200.ms).fadeIn(),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: AppTextField(controller: _floorCtrl, label: 'FLOOR', hint: '5', keyboardType: TextInputType.number, textInputAction: TextInputAction.next).animate(delay: 220.ms).fadeIn()),
      const SizedBox(width: 12),
      Expanded(child: AppTextField(controller: _areaSqmCtrl, label: 'AREA (m²) *', hint: '180', keyboardType: TextInputType.number, validator: (v) => Validators.required(v, 'Area'), textInputAction: TextInputAction.next).animate(delay: 240.ms).fadeIn()),
    ]),
    const SizedBox(height: 12),
    AppTextField(controller: _descCtrl, label: 'DESCRIPTION', hint: 'Describe the property...', maxLines: 3, textInputAction: TextInputAction.done).animate(delay: 260.ms).fadeIn(),
  ]);

  Widget _buildStep1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Room Configuration', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate().fadeIn(),
    const SizedBox(height: 4),
    const Text('Set the number of each room type', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)).animate(delay: 40.ms).fadeIn(),
    const SizedBox(height: 20),
    GridView.count(
      crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 2.5,
      children: [
        _Counter('Bedrooms', _bedrooms, () => setState(() => _bedrooms = (_bedrooms - 1).clamp(0, 20)), () => setState(() => _bedrooms++)),
        _Counter('Bathrooms', _bathrooms, () => setState(() => _bathrooms = (_bathrooms - 1).clamp(0, 10)), () => setState(() => _bathrooms++)),
        _Counter('Living Rooms', _living, () => setState(() => _living = (_living - 1).clamp(0, 5)), () => setState(() => _living++)),
        _Counter('Kitchens', _kitchen, () => setState(() => _kitchen = (_kitchen - 1).clamp(0, 5)), () => setState(() => _kitchen++)),
      ],
    ).animate(delay: 80.ms).fadeIn(),
    const SizedBox(height: 24),
    const Text('Amenities', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)).animate(delay: 120.ms).fadeIn(),
    const SizedBox(height: 10),
    Wrap(spacing: 8, runSpacing: 8, children: _amenityList.asMap().entries.map((e) {
      final a = e.value; final sel = _amenities.contains(a);
      return GestureDetector(
        onTap: () => setState(() { if (sel) {
          _amenities.remove(a);
        } else {
          _amenities.add(a);
        } }),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (sel) const Icon(Icons.check, size: 13, color: Colors.white),
            if (sel) const SizedBox(width: 4),
            Text(a, style: TextStyle(color: sel ? Colors.white : AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
          ]),
        ),
      ).animate(delay: Duration(milliseconds: 140 + e.key * 30)).fadeIn();
    }).toList()),
  ]);

  Widget _buildStep2() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Pricing', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate().fadeIn(),
    const SizedBox(height: 4),
    const Text('Set your asking price and payment options', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)).animate(delay: 40.ms).fadeIn(),
    const SizedBox(height: 20),
    AppTextField(controller: _priceCtrl, label: 'ASKING PRICE (EGP) *', hint: '4,200,000', keyboardType: TextInputType.number, validator: Validators.price, textInputAction: TextInputAction.next).animate(delay: 80.ms).fadeIn(),
    const SizedBox(height: 20),
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Add Payment Plan?', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text('Allow installment payments', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ])),
        Switch(value: _hasPaymentPlan, onChanged: (v) => setState(() => _hasPaymentPlan = v), activeThumbColor: AppColors.primary),
      ]),
    ).animate(delay: 120.ms).fadeIn(),
    if (_hasPaymentPlan) ...[
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: AppTextField(controller: _downPaymentCtrl, label: 'DOWN PAYMENT %', hint: '10', keyboardType: TextInputType.number, textInputAction: TextInputAction.next).animate(delay: 150.ms).fadeIn()),
        const SizedBox(width: 12),
        Expanded(child: AppTextField(controller: _yearsCtrl, label: 'YEARS', hint: '7', keyboardType: TextInputType.number, textInputAction: TextInputAction.done).animate(delay: 170.ms).fadeIn()),
      ]),
      // Monthly installment preview
      if (_priceCtrl.text.isNotEmpty && _downPaymentCtrl.text.isNotEmpty && _yearsCtrl.text.isNotEmpty) ...[
        const SizedBox(height: 12),
        Builder(builder: (_) {
          final price = int.tryParse(_priceCtrl.text.replaceAll(',', '')) ?? 0;
          final down = int.tryParse(_downPaymentCtrl.text) ?? 10;
          final years = int.tryParse(_yearsCtrl.text) ?? 5;
          final monthly = ((price * (1 - down / 100)) / (years * 12)).round();
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(AppSizes.radiusMd), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Est. Monthly Installment', style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
              Text('EGP ${monthly.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}', style: const TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w800)),
            ]),
          );
        }),
      ],
    ],
  ]);

  Widget _buildStep3() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Publish Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)).animate().fadeIn(),
    const SizedBox(height: 4),
    const Text('Choose who sees your listing first', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)).animate(delay: 40.ms).fadeIn(),
    const SizedBox(height: 20),
    ...[
      ('everyone', 'Visible to Everyone', 'All users can see and contact you', Icons.public),
      ('first_visit', 'First Visit Priority', 'Show to users who book a visit first', Icons.star_outline),
    ].asMap().entries.map((e) {
      final i = e.key; final item = e.value;
      final sel = _publishFor == item.$1;
      return GestureDetector(
        onTap: () => setState(() => _publishFor = item.$1),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: sel ? AppColors.primary.withValues(alpha: 0.05) : AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: sel ? AppColors.primary : AppColors.border, width: sel ? 2 : 1)),
          child: Row(children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(color: sel ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surfaceSecondary, shape: BoxShape.circle), child: Icon(item.$4, color: sel ? AppColors.primary : AppColors.textSecondary, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.$2, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: sel ? AppColors.primary : AppColors.textPrimary)),
              Text(item.$3, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ])),
            Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: sel ? AppColors.primary : AppColors.border, width: 2)),
              child: sel ? Center(child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))) : null),
          ]),
        ).animate(delay: Duration(milliseconds: 60 + i * 80)).fadeIn().slideX(begin: 0.05),
      );
    }),
    const SizedBox(height: 20),
    // Summary card
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Listing Summary', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const Divider(height: 16),
        _SummaryRow('Title', _titleCtrl.text.isEmpty ? '—' : _titleCtrl.text),
        _SummaryRow('Location', '${_areaNameCtrl.text}, ${_cityCtrl.text}'),
        _SummaryRow('Type', _type[0].toUpperCase() + _type.substring(1)),
        _SummaryRow('Finishing', _finishings[_finishing] ?? _finishing),
        _SummaryRow('Bedrooms', '$_bedrooms bed / $_bathrooms bath'),
        _SummaryRow('Area', '${_areaSqmCtrl.text} m²'),
        _SummaryRow('Price', 'EGP ${_priceCtrl.text}'),
        if (_amenities.isNotEmpty) _SummaryRow('Amenities', _amenities.take(3).join(', ') + (_amenities.length > 3 ? ' +${_amenities.length - 3}' : '')),
      ]),
    ).animate(delay: 200.ms).fadeIn(),
  ]);
}

class _Counter extends StatelessWidget {
  final String label; final int value; final VoidCallback onDec, onInc;
  const _Counter(this.label, this.value, this.onDec, this.onInc);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd), border: Border.all(color: AppColors.border)),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
      Row(children: [
        GestureDetector(onTap: onDec, child: Container(width: 28, height: 28, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.remove, size: 16))),
        SizedBox(width: 24, child: Center(child: Text('$value', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)))),
        GestureDetector(onTap: onInc, child: Container(width: 28, height: 28, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.add, size: 16))),
      ]),
    ]),
  );
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  const _SummaryRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12), textAlign: TextAlign.right, overflow: TextOverflow.ellipsis)),
    ]),
  );
}
