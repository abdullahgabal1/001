import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

class Prop {
  final String id, title, areaName, price;
  final int matchScore;
  final String? badge;
  Prop({required this.id, required this.title, required this.areaName, required this.price, this.matchScore = 0, this.badge});
  factory Prop.fromJson(Map<String, dynamic> j) => Prop(
    id: j['id'] ?? '', title: j['title'] ?? '', areaName: j['area_name'] ?? '',
    price: j['price']?.toString() ?? '', matchScore: j['match_score'] ?? 0, badge: j['badge'],
  );
}

class HomeData {
  final List<Prop> featured, recommended, recentlyViewed;
  HomeData({required this.featured, required this.recommended, required this.recentlyViewed});
}

final homeControllerProvider = FutureProvider<HomeData>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final resp = await api.dio.get(ApiEndpoints.listings, queryParameters: {'page_size': 10});
    final results = (resp.data['data']?['results'] as List? ?? []);
    final props = results.map((e) => Prop.fromJson(e as Map<String, dynamic>)).toList();
    return HomeData(
      featured: props.where((p) => p.badge != null).take(3).toList(),
      recommended: props,
      recentlyViewed: props.take(3).toList(),
    );
  } catch (_) {
    return HomeData(featured: [], recommended: [], recentlyViewed: []);
  }
});
