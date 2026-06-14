import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

class BookVisitScreen extends ConsumerStatefulWidget {
  final String propertyId;
  const BookVisitScreen({super.key, required this.propertyId});
  @override
  ConsumerState<BookVisitScreen> createState() => _BookVisitScreenState();
}

class _BookVisitScreenState extends ConsumerState<BookVisitScreen> {
  late DateTime _baseDate;
  late List<Map<String, dynamic>> _days;
  int _selectedDay = 2; // default Wednesday
  int _selectedTime = 0;
  String _visitType = 'in_person';
  bool _contactBroker = true;
  bool _loading = false;

  final _times = ['10:00 AM', '12:00 PM', '2:00 PM', '4:00 PM', '6:00 PM', '8:00 AM'];
  final _dayLabels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  void initState() {
    super.initState();
    // Always compute from today — never hardcoded
    _baseDate = DateTime.now();
    // Find next Sunday as start of displayed week
    final startOfWeek = _baseDate.subtract(Duration(days: _baseDate.weekday % 7));
    _days = List.generate(7, (i) {
      final day = startOfWeek.add(Duration(days: i));
      final isWeekend = day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
      final isPast = day.isBefore(DateTime.now().subtract(const Duration(days: 1)));
      return {
        'date': day,
        'label': _dayLabels[day.weekday % 7],
        'day': day.day.toString(),
        'avail': !isWeekend && !isPast,
      };
    });
    // Select first available day
    _selectedDay = _days.indexWhere((d) => d['avail'] == true);
    if (_selectedDay < 0) _selectedDay = 2;
  }

  String get _monthLabel {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[_baseDate.month - 1];
  }

  String get _selectedDateLabel {
    final d = _days[_selectedDay]['date'] as DateTime;
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${_dayLabels[d.weekday % 7]} ${d.day} ${months[d.month - 1]}';
  }

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      final selectedDate = _days[_selectedDay]['date'] as DateTime;
      final isoDate = '${selectedDate.year}-${selectedDate.month.toString().padLeft(2,'0')}-${selectedDate.day.toString().padLeft(2,'0')}';

      final resp = await api.dio.post(ApiEndpoints.visits, data: {
        'property': widget.propertyId,
        'visit_type': _visitType,
        'preferred_date': isoDate,
        'preferred_time': _times[_selectedTime],
        'contact_broker_before': _contactBroker,
      });

      if (!mounted) return;
      if (resp.data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visit booked successfully! ✅'), backgroundColor: AppColors.success),
        );
        context.pop();
      } else {
        final msg = resp.data['message'] as String? ?? 'Booking failed';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.error));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Network error. Please try again.'), backgroundColor: AppColors.error));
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
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Schedule a Visit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          Text('Select your preferred date & time', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ]),
        titleSpacing: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Date picker
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Select Date', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            Text('$_monthLabel ${_baseDate.year}', style: const TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 12),
          Row(children: List.generate(_days.length, (i) {
            final d = _days[i];
            final sel = i == _selectedDay;
            final avail = d['avail'] as bool;
            return Expanded(child: GestureDetector(
              onTap: avail ? () => setState(() => _selectedDay = i) : null,
              child: Column(children: [
                Text(d['label'] as String, style: TextStyle(fontSize: 11, color: avail ? AppColors.textSecondary : AppColors.textHint, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Container(
                  width: 38, height: 38, margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: avail && !sel ? Border.all(color: AppColors.border) : null,
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(d['day'] as String, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: sel ? Colors.white : (avail ? AppColors.textPrimary : AppColors.textHint))),
                    if (avail) Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 2), decoration: BoxDecoration(color: sel ? Colors.white : AppColors.accent, shape: BoxShape.circle)),
                  ]),
                ),
              ]),
            ));
          })).animate(delay: 80.ms).fadeIn(),

          const SizedBox(height: 24),
          const Text('Select Time', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 2.4,
            children: List.generate(_times.length, (i) {
              final sel = i == _selectedTime;
              return GestureDetector(
                onTap: () => setState(() => _selectedTime = i),
                child: Container(
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: sel ? AppColors.primary : AppColors.border),
                  ),
                  child: Center(child: Text(_times[i], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.textPrimary))),
                ),
              );
            }),
          ).animate(delay: 130.ms).fadeIn(),

          const SizedBox(height: 24),
          const Text('Visit Type', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => setState(() => _visitType = 'in_person'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: _visitType == 'in_person' ? AppColors.primary : AppColors.border, width: _visitType == 'in_person' ? 2 : 1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  color: _visitType == 'in_person' ? AppColors.surfaceSecondary : AppColors.surface,
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.person_outline, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  const Text('In-Person', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  if (_visitType == 'in_person') ...[const SizedBox(width: 6), const Icon(Icons.radio_button_checked, size: 16, color: AppColors.primary)],
                ]),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: GestureDetector(
              onTap: () => setState(() => _visitType = 'virtual'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: _visitType == 'virtual' ? AppColors.primary : AppColors.border, width: _visitType == 'virtual' ? 2 : 1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  color: _visitType == 'virtual' ? AppColors.surfaceSecondary : AppColors.surface,
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.videocam_outlined, size: 18, color: _visitType == 'virtual' ? AppColors.primary : AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text('Virtual Tour', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: _visitType == 'virtual' ? AppColors.textPrimary : AppColors.textSecondary)),
                ]),
              ),
            )),
          ]).animate(delay: 180.ms).fadeIn(),

          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Contact Broker Before Visit?', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text('Broker will confirm details before visit', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ])),
              Switch(value: _contactBroker, onChanged: (v) => setState(() => _contactBroker = v), activeThumbColor: AppColors.primary),
            ]),
          ).animate(delay: 220.ms).fadeIn(),

          const SizedBox(height: 80),
        ]),
      ),
      bottomNavigationBar: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: ElevatedButton(
          onPressed: _loading ? null : _confirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
            disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.5),
          ),
          child: _loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
              : Text('Confirm Visit — $_selectedDateLabel, ${_times[_selectedTime]}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
      )),
    );
  }
}
