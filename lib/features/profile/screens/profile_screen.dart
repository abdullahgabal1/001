import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../auth/controllers/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: SingleChildScrollView(child: Column(children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          decoration: const BoxDecoration(color: AppColors.primary),
          child: Column(children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.accent,
              child: Text(user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
            Text(user?.fullName ?? 'Guest', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            Text(user?.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            if (user?.isVerified == true)
              Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.success.withValues(alpha: 0.5))),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.verified, size: 14, color: AppColors.success), SizedBox(width: 4), Text('Verified', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600))])),
          ]),
        ).animate().fadeIn(),
        const SizedBox(height: 16),
        // Menu items
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            _Section(title: 'Account', items: [
              _MenuItem(icon: Icons.person_outline, label: 'Edit Profile', onTap: () => context.push(AppRoutes.editProfile)),
              _MenuItem(icon: Icons.tune, label: 'Preferences', onTap: () => context.push(AppRoutes.preferences)),
              _MenuItem(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () => context.push(AppRoutes.notifications)),
            ]).animate(delay: 100.ms).fadeIn().slideY(begin: 0.05),
            const SizedBox(height: 12),
            _Section(title: 'Discovery', items: [
              _MenuItem(icon: Icons.bookmark_outline, label: 'Saved Properties', onTap: () => context.go(AppRoutes.saved)),
              _MenuItem(icon: Icons.history, label: 'Recently Viewed', onTap: () {}),
              _MenuItem(icon: Icons.auto_awesome, label: 'AI Chat History', onTap: () => context.push(AppRoutes.aiChat)),
            ]).animate(delay: 150.ms).fadeIn().slideY(begin: 0.05),
            const SizedBox(height: 12),
            _Section(title: 'Support', items: [
              _MenuItem(icon: Icons.help_outline, label: 'Help Center', onTap: () {}),
              _MenuItem(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy', onTap: () {}),
              _MenuItem(icon: Icons.description_outlined, label: 'Terms of Service', onTap: () {}),
            ]).animate(delay: 200.ms).fadeIn().slideY(begin: 0.05),
            const SizedBox(height: 16),
            // Logout
            GestureDetector(
              onTap: () async {
                await ref.read(authStateProvider.notifier).logout();
                if (context.mounted) context.go(AppRoutes.login);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.error.withValues(alpha: 0.2))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.logout, color: AppColors.error, size: 18),
                  SizedBox(width: 8),
                  Text('Sign Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600, fontSize: 15)),
                ]),
              ),
            ).animate(delay: 250.ms).fadeIn(),
            const SizedBox(height: 24),
            const Text('Aqar AI v1.0.0', style: TextStyle(color: AppColors.textHint, fontSize: 12)).animate(delay: 300.ms).fadeIn(),
            const SizedBox(height: 32),
          ]),
        ),
      ]))),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _Section({required this.title, required this.items});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textHint, letterSpacing: 0.8))),
    Container(decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)), child: Column(children: items.asMap().entries.map((e) => Column(children: [e.value, if (e.key < items.length - 1) const Divider(height: 1, indent: 52)])).toList())),
  ]);
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(9)), child: Icon(icon, size: 18, color: AppColors.primary)),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        const Icon(Icons.chevron_right, color: AppColors.textHint, size: 18),
      ]),
    ),
  );
}
