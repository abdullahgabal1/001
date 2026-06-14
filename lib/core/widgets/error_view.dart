import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;
  const ErrorView({super.key, required this.message, this.onRetry, this.icon = Icons.error_outline});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(width: 72, height: 72, decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(icon, size: 36, color: AppColors.error)),
    const SizedBox(height: 16),
    Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.5)),
    if (onRetry != null) ...[const SizedBox(height: 20), ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh, size: 18), label: const Text('Try Again'), style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))],
  ])));
}

class EmptyView extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyView({super.key, required this.title, required this.subtitle, this.icon = Icons.inbox_outlined, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(width: 80, height: 80, decoration: const BoxDecoration(color: AppColors.surfaceSecondary, shape: BoxShape.circle), child: Icon(icon, size: 40, color: AppColors.textHint)),
    const SizedBox(height: 16),
    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
    const SizedBox(height: 6),
    Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
    if (actionLabel != null && onAction != null) ...[const SizedBox(height: 20), ElevatedButton(onPressed: onAction, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text(actionLabel!))],
  ])));
}

class LoadingView extends StatelessWidget {
  final String? message;
  const LoadingView({super.key, this.message});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5),
    if (message != null) ...[const SizedBox(height: 16), Text(message!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14))],
  ]));
}
