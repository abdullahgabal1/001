import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/connectivity_service.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Lock portrait
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Status bar
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
    ));

    // Load env
    await dotenv.load(fileName: '.env').catchError((_) {});

    // Flutter framework error handler
    FlutterError.onError = (details) {
      // In production: Sentry.captureException(details.exception, stackTrace: details.stack)
      FlutterError.dumpErrorToConsole(details);
    };

    runApp(const ProviderScope(child: AqarApp()));
  }, (error, stack) {
    // Dart async errors
    debugPrint('[UNHANDLED ERROR] $error\n$stack');
    // In production: Sentry.captureException(error, stackTrace: stack)
  });
}

class AqarApp extends ConsumerWidget {
  const AqarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Aqar AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          // Cap font scaling to avoid layout breakage
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.textScalerOf(context).clamp(minScaleFactor: 0.8, maxScaleFactor: 1.2),
          ),
          // Global connectivity banner
          child: ConnectivityWrapper(child: child!),
        );
      },
    );
  }
}
