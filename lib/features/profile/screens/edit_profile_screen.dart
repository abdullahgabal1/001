import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/utils/validators.dart';
import '../../auth/controllers/auth_controller.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _ageCtrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider).user;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _ageCtrl = TextEditingController(text: user?.age?.toString() ?? '');
  }

  @override void dispose() { _nameCtrl.dispose(); _phoneCtrl.dispose(); _ageCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      await api.dio.patch(ApiEndpoints.profile, data: {
        'full_name': _nameCtrl.text.trim(),
        if (_phoneCtrl.text.isNotEmpty) 'phone': _phoneCtrl.text.trim(),
        if (_ageCtrl.text.isNotEmpty) 'age': int.tryParse(_ageCtrl.text.trim()),
      });
      await ref.read(authStateProvider.notifier).refreshProfile();
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated ✅'), backgroundColor: AppColors.success)); context.pop(); }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Update failed'), backgroundColor: AppColors.error));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).user;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: AppColors.background, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()), title: const Text('Edit Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Form(key: _formKey, child: Column(children: [
        Center(child: Stack(children: [
          CircleAvatar(radius: 50, backgroundColor: AppColors.accent, child: Text(user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700))),
          Positioned(bottom: 0, right: 0, child: Container(width: 32, height: 32, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: const Icon(Icons.camera_alt, color: Colors.white, size: 16))),
        ])).animate().scale(curve: Curves.elasticOut, duration: 600.ms),
        const SizedBox(height: 28),
        AppTextField(controller: _nameCtrl, label: 'FULL NAME', hint: 'Your full name', validator: (v) => Validators.required(v, 'Name'), textInputAction: TextInputAction.next).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 12),
        AppTextField(controller: _phoneCtrl, label: 'PHONE NUMBER', hint: '+20 100 000 0000', keyboardType: TextInputType.phone, validator: Validators.phone, textInputAction: TextInputAction.next).animate(delay: 150.ms).fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 12),
        AppTextField(controller: _ageCtrl, label: 'AGE (optional)', hint: '25', keyboardType: TextInputType.number, validator: Validators.age, textInputAction: TextInputAction.done).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
          child: Row(children: [const Icon(Icons.lock_outline, size: 16, color: AppColors.textSecondary), const SizedBox(width: 8), Text('Email: ${user?.email ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)), const Spacer(), const Text('Cannot change', style: TextStyle(color: AppColors.textHint, fontSize: 11))])).animate(delay: 250.ms).fadeIn(),
        const SizedBox(height: 28),
        AppButton(label: 'Save Changes', onTap: _save, isLoading: _loading).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1),
      ])))),
    );
  }
}
