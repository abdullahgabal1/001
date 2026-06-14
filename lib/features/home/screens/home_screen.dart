import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../auth/controllers/auth_controller.dart';

// ─── Data Models ───────────────────────────────────────────────────────────
class PropertyModel {
  final String id, title, areaName, city;
  final int price, matchScore, viewsCount;
  final bool isFeatured;
  final String? badge;
  PropertyModel({required this.id, required this.title, required this.areaName, required this.city, required this.price, this.matchScore = 0, this.viewsCount = 0, this.isFeatured = false, this.badge});
  factory PropertyModel.fromJson(Map<String, dynamic> j) => PropertyModel(
    id: j['id']?.toString() ?? '',
    title: j['title'] as String? ?? '',
    areaName: j['area_name'] as String? ?? '',
    city: j['city'] as String? ?? '',
    price: (j['price'] as num?)?.toInt() ?? 0,
    matchScore: (j['match_score'] as num?)?.toInt() ?? 0,
    viewsCount: (j['views_count'] as num?)?.toInt() ?? 0,
    isFeatured: j['is_featured'] as bool? ?? false,
    badge: j['is_featured'] == true ? 'NEW' : null,
  );
  String get priceFormatted {
    if (price >= 1000000) return '${(price / 1000000).toStringAsFixed(1)}M';
    if (price >= 1000) return '${(price / 1000).toStringAsFixed(0)}K';
    return '$price';
  }
}

class HomeData {
  final List<PropertyModel> featured, recommended, recentlyViewed;
  HomeData({required this.featured, required this.recommended, required this.recentlyViewed});
}

final homeDataProvider = FutureProvider.autoDispose<HomeData>((ref) async {
  final api = ref.watch(apiClientProvider);
  final results = await Future.wait([
    api.dio.get(ApiEndpoints.listings, queryParameters: {'is_featured': true, 'page_size': 5}),
    api.dio.get(ApiEndpoints.listings, queryParameters: {'ordering': '-created_at', 'page_size': 10}),
    api.dio.get(ApiEndpoints.favorites, queryParameters: {'page_size': 5}),
  ]);
  final featuredList = (results[0].data['data']?['results'] as List? ?? []).map((e) => PropertyModel.fromJson(e as Map<String, dynamic>)).toList();
  final recommendedList = (results[1].data['data']?['results'] as List? ?? []).map((e) => PropertyModel.fromJson(e as Map<String, dynamic>)).toList();
  final savedList = (results[2].data['data']?['results'] as List? ?? []).map((e) {
    final prop = e['property'] as Map<String, dynamic>? ?? e as Map<String, dynamic>;
    return PropertyModel.fromJson(prop);
  }).toList();
  return HomeData(featured: featuredList, recommended: recommendedList, recentlyViewed: savedList);
});

final unreadNotifProvider = FutureProvider.autoDispose<int>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.unreadCount);
    return r.data['data']?['count'] as int? ?? 0;
  } catch (_) { return 0; }
});

// ─── Screen ────────────────────────────────────────────────────────────────
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;
    final homeData = ref.watch(homeDataProvider);
    final unread = ref.watch(unreadNotifProvider).asData?.value ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(homeDataProvider);
          ref.invalidate(unreadNotifProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ── Dark Header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.primary,
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_greeting(), style: const TextStyle(color: Colors.white60, fontSize: 13)),
                      Text(user?.fullName.split(' ').first ?? 'Guest', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                    ]).animate().fadeIn().slideX(begin: -0.1),
                    Row(children: [
                      // Notifications
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.notifications),
                        child: Stack(children: [
                          Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.primaryLight.withValues(alpha: 0.5), shape: BoxShape.circle), child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22)),
                          if (unread > 0)
                            Positioned(top: 4, right: 4, child: Container(width: 16, height: 16, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle), child: Center(child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))))),
                        ]),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => context.go(AppRoutes.profile),
                        child: CircleAvatar(
                          radius: 21, backgroundColor: AppColors.accent,
                          child: Text(user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
                        ),
                      ),
                    ]).animate().fadeIn(),
                  ]),

                  const SizedBox(height: 20),

                  // Featured cards
                  homeData.when(
                    loading: () => SizedBox(height: 110, child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, __) => ShimmerCard(width: 130, height: 110, borderRadius: BorderRadius.circular(12)),
                    )),
                    error: (_, __) => const SizedBox(height: 110),
                    data: (data) => data.featured.isEmpty
                        ? const SizedBox(height: 110, child: Center(child: Text('No featured properties', style: TextStyle(color: Colors.white54, fontSize: 13))))
                        : SizedBox(
                            height: 110,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: data.featured.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (_, i) => _FeaturedCard(prop: data.featured[i], onTap: () => context.push('/property/${data.featured[i].id}')),
                            ),
                          ),
                  ),
                ]),
              ),
            ),

            // ── Search bar ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: GestureDetector(
                  onTap: () => context.go(AppRoutes.search),
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.radiusMd), border: Border.all(color: AppColors.border), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
                    child: Row(children: [
                      const SizedBox(width: 14),
                      const Icon(Icons.search, color: AppColors.textHint, size: 20),
                      const SizedBox(width: 10),
                      const Expanded(child: Text('Search properties...', style: TextStyle(color: AppColors.textHint, fontSize: 14))),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.mapView),
                        child: Container(margin: const EdgeInsets.all(6), padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.map_outlined, color: Colors.white, size: 16)),
                      ),
                    ]),
                  ),
                ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ── Recommended ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Recommended for you', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  GestureDetector(onTap: () => context.go(AppRoutes.search), child: const Text('See all', style: TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
              ).animate(delay: 150.ms).fadeIn(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            SliverToBoxAdapter(
              child: homeData.when(
                loading: () => SizedBox(height: 210, child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, __) => ShimmerCard(width: 160, height: 210, borderRadius: BorderRadius.circular(AppSizes.cardRadius)),
                )),
                error: (_, __) => const SizedBox(),
                data: (data) => data.recommended.isEmpty
                    ? const SizedBox(height: 80, child: Center(child: Text('No recommendations yet', style: TextStyle(color: AppColors.textSecondary))))
                    : SizedBox(
                        height: 210,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: data.recommended.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (_, i) => _RecommendedCard(prop: data.recommended[i], onTap: () => context.push('/property/${data.recommended[i].id}')),
                        ),
                      ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ── Recently Saved ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Recently Saved', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  GestureDetector(onTap: () => context.go(AppRoutes.saved), child: const Text('See all', style: TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
              ).animate(delay: 200.ms).fadeIn(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            homeData.when(
              loading: () => SliverList(delegate: SliverChildBuilderDelegate(
                (_, __) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: ShimmerCard(height: 72, borderRadius: BorderRadius.circular(AppSizes.cardRadius))),
                childCount: 3,
              )),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
              data: (data) => data.recentlyViewed.isEmpty
                  ? SliverToBoxAdapter(child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                        child: const Column(children: [
                          Icon(Icons.bookmark_outline, color: AppColors.textHint, size: 36),
                          SizedBox(height: 8),
                          Text('No saved properties yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ]),
                      ),
                    ))
                  : SliverList(delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final p = data.recentlyViewed[i];
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                          child: GestureDetector(
                            onTap: () => context.push('/property/${p.id}'),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
                              child: Row(children: [
                                Container(width: 50, height: 50, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.home_outlined, color: AppColors.primary)),
                                const SizedBox(width: 12),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(p.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text('${p.areaName} · EGP ${p.priceFormatted}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                ])),
                                const Text('View →', style: TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w600)),
                              ]),
                            ).animate(delay: Duration(milliseconds: i * 50)).fadeIn().slideX(begin: 0.04),
                          ),
                        );
                      },
                      childCount: data.recentlyViewed.length,
                    )),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),

      // AI Chat FAB
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.aiChat),
        backgroundColor: AppColors.primary,
        elevation: 4,
        child: const Icon(Icons.auto_awesome, color: Colors.white),
      ).animate(delay: 500.ms).scale(curve: Curves.elasticOut),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning ☀️';
    if (h < 18) return 'Good afternoon 🌤️';
    return 'Good evening 🌙';
  }
}

// ─── Widgets ───────────────────────────────────────────────────────────────
class _FeaturedCard extends StatelessWidget {
  final PropertyModel prop;
  final VoidCallback onTap;
  const _FeaturedCard({required this.prop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(20)), child: Text(prop.badge ?? 'NEW', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(prop.title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('${prop.areaName}, ${prop.city}', style: const TextStyle(color: Colors.white60, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('From EGP ${prop.priceFormatted}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  final PropertyModel prop;
  final VoidCallback onTap;
  const _RecommendedCard({required this.prop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 164,
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.cardRadius), border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Container(height: 110, decoration: const BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.cardRadius))), child: const Center(child: Icon(Icons.home_outlined, color: AppColors.primary, size: 44))),
            if (prop.matchScore > 0)
              Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.aiBadge, borderRadius: BorderRadius.circular(20)), child: Text('${prop.matchScore}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)))),
            if (prop.isFeatured)
              Positioned(top: 8, right: 8, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle), child: const Icon(Icons.star, color: Colors.white, size: 10))),
          ]),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(prop.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(prop.areaName, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              Text('EGP ${prop.priceFormatted}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
              if (prop.viewsCount > 0) ...[
                const SizedBox(height: 4),
                Text('${prop.viewsCount} views', style: const TextStyle(fontSize: 10, color: AppColors.textHint)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

// Import ShimmerCard here
class ShimmerCard extends StatefulWidget {
  final double height, width;
  final BorderRadius? borderRadius;
  const ShimmerCard({super.key, this.height = 80, this.width = double.infinity, this.borderRadius});
  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}
class _ShimmerCardState extends State<ShimmerCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  @override
  void initState() { super.initState(); _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(); _anim = Tween<double>(begin: -1, end: 2).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut)); }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, __) => Container(
      width: widget.width, height: widget.height,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(AppSizes.cardRadius),
        gradient: LinearGradient(
          begin: Alignment.centerLeft, end: Alignment.centerRight,
          stops: [(_anim.value - 0.5).clamp(0.0, 1.0), _anim.value.clamp(0.0, 1.0), (_anim.value + 0.5).clamp(0.0, 1.0)],
          colors: const [AppColors.border, AppColors.surfaceSecondary, AppColors.border],
        ),
      ),
    ),
  );
}
