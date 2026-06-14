import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

final mapPropertiesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final r = await api.dio.get(ApiEndpoints.listings, queryParameters: {'page_size': 50});
    return List<Map<String, dynamic>>.from(r.data['data']?['results'] ?? []);
  } catch (_) {
    return [];
  }
});

class MapViewScreen extends ConsumerStatefulWidget {
  const MapViewScreen({super.key});
  @override
  ConsumerState<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends ConsumerState<MapViewScreen> {
  GoogleMapController? _mapController;
  Map<String, dynamic>? _selectedProperty;
  Set<Marker> _markers = {};

  static const _cairo = CameraPosition(target: LatLng(30.0444, 31.2357), zoom: 11);

  void _buildMarkers(List<Map<String, dynamic>> props) {
    final markers = <Marker>{};
    for (final p in props) {
      final lat = (p['latitude'] as num?)?.toDouble();
      final lng = (p['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      markers.add(Marker(
        markerId: MarkerId(p['id']?.toString() ?? ''),
        position: LatLng(lat, lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          p['is_featured'] == true ? BitmapDescriptor.hueOrange : BitmapDescriptor.hueAzure,
        ),
        infoWindow: InfoWindow(title: p['title'] as String? ?? '', snippet: 'EGP ${p['price']}'),
        onTap: () => setState(() => _selectedProperty = p),
      ));
    }
    setState(() => _markers = markers);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(mapPropertiesProvider);
    data.whenData(_buildMarkers);

    return Scaffold(
      body: Stack(children: [
        // Map
        GoogleMap(
          initialCameraPosition: _cairo,
          markers: _markers,
          onMapCreated: (c) => _mapController = c,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          onTap: (_) => setState(() => _selectedProperty = null),
        ),

        // Back + search bar
        SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: Container(width: 42, height: 42, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]), child: const Icon(Icons.arrow_back_ios, size: 18, color: AppColors.textPrimary)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Container(
                height: 42, padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(21), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]),
                child: const Row(children: [Icon(Icons.search, color: AppColors.textHint, size: 18), SizedBox(width: 8), Text('Search on map...', style: TextStyle(color: AppColors.textHint, fontSize: 13))]),
              )),
              const SizedBox(width: 10),
              Container(
                width: 42, height: 42,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
                child: data.when(
                  loading: () => const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                  error: (_, __) => const Icon(Icons.error_outline, color: Colors.white, size: 18),
                  data: (items) => Center(child: Text('${items.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
                ),
              ),
            ]),
          ),
        ])),

        // My Location FAB
        Positioned(bottom: _selectedProperty != null ? 200 : 24, right: 16,
          child: Column(children: [
            GestureDetector(
              onTap: () => _mapController?.animateCamera(CameraUpdate.newCameraPosition(_cairo)),
              child: Container(width: 44, height: 44, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]), child: const Icon(Icons.my_location, color: AppColors.primary, size: 22)),
            ),
          ]),
        ),

        // Selected property bottom card
        if (_selectedProperty != null)
          Positioned(bottom: 0, left: 0, right: 0,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -4))]),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Drag handle
                Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 12),
                Row(children: [
                  Container(width: 80, height: 80, decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.home_outlined, color: AppColors.primary, size: 40)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_selectedProperty!['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${_selectedProperty!['area_name'] ?? ''}, ${_selectedProperty!['city'] ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text('EGP ${_selectedProperty!['price'] ?? ''}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 16)),
                  ])),
                  if ((_selectedProperty!['match_score'] ?? 0) > 0)
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: AppColors.aiBadge.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)), child: Text('${_selectedProperty!['match_score']}%', style: const TextStyle(color: AppColors.aiBadge, fontWeight: FontWeight.w700, fontSize: 13))),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: OutlinedButton(
                    onPressed: () => setState(() => _selectedProperty = null),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: const Text('Close', style: TextStyle(color: AppColors.textSecondary)),
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: ElevatedButton(
                    onPressed: () => context.push('/property/${_selectedProperty!['id']}'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: const Text('View Details', style: TextStyle(fontWeight: FontWeight.w600)),
                  )),
                ]),
              ]),
            ),
          ),
      ]),
    );
  }
}
