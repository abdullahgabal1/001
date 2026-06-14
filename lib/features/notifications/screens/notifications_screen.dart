import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/widgets/error_view.dart';

final notificationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final resp = await api.dio.get(ApiEndpoints.notifications);
  if (resp.data['success'] == true) {
    return List<Map<String, dynamic>>.from(resp.data['data']?['results'] ?? []);
  }
  return [];
});

final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.unreadCount);
    return r.data['data']?['count'] as int? ?? 0;
  } catch (_) {
    return 0;
  }
});

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadCountProvider).asData?.value ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          onPressed: () => context.pop(),
        ),
        title: Row(children: [
          const Text('Notifications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          if (unread > 0) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(20)),
              child: Text('$unread New', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ]),
        titleSpacing: 0,
        actions: [
          TextButton(
            onPressed: () async {
              final api = ref.read(apiClientProvider);
              await api.dio.post(ApiEndpoints.markAllRead);
              ref.invalidate(notificationsProvider);
              ref.invalidate(unreadCountProvider);
            },
            child: const Text('Mark all read', style: TextStyle(color: AppColors.accent, fontSize: 13)),
          ),
        ],
      ),
      body: data.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(notificationsProvider)),
        data: (notifs) {
          if (notifs.isEmpty) {
            return const EmptyView(
              title: 'No notifications yet',
              subtitle: 'You\'ll get notified about new matches,\nvisit confirmations, and price drops.',
              icon: Icons.notifications_outlined,
            );
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(notificationsProvider);
              ref.invalidate(unreadCountProvider);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final n = notifs[i];
                final isRead = n['is_read'] as bool? ?? true;
                final type = n['type'] as String? ?? '';
                return GestureDetector(
                  onTap: () async {
                    if (!isRead) {
                      final api = ref.read(apiClientProvider);
                      await api.dio.post(ApiEndpoints.markRead(n['id']?.toString() ?? ''));
                      ref.invalidate(notificationsProvider);
                      ref.invalidate(unreadCountProvider);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isRead ? AppColors.surface : AppColors.primary.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                      border: Border.all(color: isRead ? AppColors.border : AppColors.primary.withValues(alpha: 0.25)),
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: _iconBg(type), shape: BoxShape.circle),
                        child: Icon(_iconFor(type), color: _iconColor(type), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(n['title'] as String? ?? '', style: TextStyle(fontWeight: isRead ? FontWeight.w500 : FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
                        const SizedBox(height: 3),
                        Text(n['body'] as String? ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
                      ])),
                      const SizedBox(width: 8),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(_timeAgo(n['created_at'] as String?), style: const TextStyle(color: AppColors.textHint, fontSize: 11)),
                        if (!isRead) ...[
                          const SizedBox(height: 6),
                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)),
                        ],
                      ]),
                    ]),
                  ).animate(delay: Duration(milliseconds: i * 50)).fadeIn().slideX(begin: 0.04),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Color _iconBg(String type) {
    switch (type) {
      case 'new_match': return AppColors.accent.withValues(alpha: 0.1);
      case 'visit_confirmed': return AppColors.primary.withValues(alpha: 0.1);
      case 'price_drop': return AppColors.success.withValues(alpha: 0.1);
      case 'new_lead': return AppColors.leadHot.withValues(alpha: 0.1);
      default: return AppColors.surfaceSecondary;
    }
  }

  Color _iconColor(String type) {
    switch (type) {
      case 'new_match': return AppColors.accent;
      case 'price_drop': return AppColors.success;
      case 'new_lead': return AppColors.leadHot;
      default: return AppColors.primary;
    }
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'new_match': return Icons.home_outlined;
      case 'visit_confirmed': return Icons.event_available_outlined;
      case 'price_drop': return Icons.trending_down;
      case 'message': return Icons.message_outlined;
      case 'new_lead': return Icons.people_outline;
      default: return Icons.notifications_outlined;
    }
  }

  String _timeAgo(String? iso) {
    if (iso == null) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${dt.day}/${dt.month}';
    } catch (_) {
      return '';
    }
  }
}
