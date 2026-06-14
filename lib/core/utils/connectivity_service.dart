import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';

final connectivityProvider = StreamProvider<bool>((ref) async* {
  // Emit current state first
  final result = await Connectivity().checkConnectivity();
  yield !result.contains(ConnectivityResult.none);
  // Then stream changes
  yield* Connectivity().onConnectivityChanged.map((r) => !r.contains(ConnectivityResult.none));
});

/// Wrap any screen in this to automatically show a "No Internet" banner
class ConnectivityWrapper extends ConsumerWidget {
  final Widget child;
  const ConnectivityWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isConnected = ref.watch(connectivityProvider).asData?.value ?? true;
    return Stack(children: [
      child,
      if (!isConnected)
        Positioned(top: 0, left: 0, right: 0,
          child: SafeArea(bottom: false, child: Container(
            color: AppColors.error,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.wifi_off, color: Colors.white, size: 16),
              SizedBox(width: 8),
              Text('No internet connection', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          )),
        ),
    ]);
  }
}
