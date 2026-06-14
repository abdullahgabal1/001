import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/screens/splash_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/broker_register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/home/screens/main_shell.dart';
import '../../features/property/screens/property_detail_screen.dart';
import '../../features/property/screens/search_screen.dart';
import '../../features/property/screens/map_view_screen.dart';
import '../../features/property/screens/book_visit_screen.dart';
import '../../features/property/screens/filter_screen.dart';
import '../../features/ai_chat/screens/ai_chat_screen.dart';
import '../../features/saved/screens/saved_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/preferences_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/payment/screens/payment_screen.dart';
import '../../features/broker/screens/broker_dashboard_screen.dart';
import '../../features/broker/screens/broker_listings_screen.dart';
import '../../features/broker/screens/broker_leads_screen.dart';
import '../../features/broker/screens/broker_profile_screen.dart';
import '../../features/broker/screens/add_listing_screen.dart';
import '../../features/broker/screens/lead_purchase_screen.dart';
import '../../features/broker/screens/broker_analytics_screen.dart';
import '../../features/broker/screens/subscription_screen.dart';
import '../../features/broker/screens/broker_main_shell.dart';
import '../../features/auth/controllers/auth_controller.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const brokerRegister = '/register/broker';
  static const otp = '/otp';
  static const home = '/home';
  static const search = '/search';
  static const filter = '/filter';
  static const propertyDetail = '/property/:id';
  static const mapView = '/map';
  static const bookVisit = '/book-visit/:propertyId';
  static const aiChat = '/ai-chat';
  static const saved = '/saved';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const preferences = '/preferences';
  static const notifications = '/notifications';
  static const payment = '/payment';
  static const brokerDashboard = '/broker/dashboard';
  static const brokerListings = '/broker/listings';
  static const brokerLeads = '/broker/leads';
  static const brokerProfile = '/broker/profile';
  static const addListing = '/broker/add-listing';
  static const leadPurchase = '/broker/lead-purchase/:propertyId';
  static const brokerAnalytics = '/broker/analytics';
  static const subscription = '/broker/subscription';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: !const bool.fromEnvironment('dart.vm.product'),
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isBroker = authState.isBroker;
      final path = state.uri.path;

      // Allow splash and onboarding always
      if (path == AppRoutes.splash || path == AppRoutes.onboarding) return null;

      // Auth pages: redirect to home if already logged in
      final authPages = [AppRoutes.login, AppRoutes.register, AppRoutes.brokerRegister];
      if (!isLoggedIn && !authPages.contains(path)) {
        return AppRoutes.login;
      }
      if (isLoggedIn && authPages.contains(path)) {
        return isBroker ? AppRoutes.brokerDashboard : AppRoutes.home;
      }

      // Broker-only routes
      if (path.startsWith('/broker') && !isBroker) return AppRoutes.home;

      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: AppRoutes.brokerRegister, builder: (_, __) => const BrokerRegisterScreen()),
      GoRoute(path: AppRoutes.otp, builder: (_, state) {
        final email = state.uri.queryParameters['email'] ?? '';
        return OtpScreen(email: email);
      }),

      // User shell (bottom nav)
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
          GoRoute(path: AppRoutes.search, builder: (_, __) => const SearchScreen()),
          GoRoute(path: AppRoutes.saved, builder: (_, __) => const SavedScreen()),
          GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Standalone screens
      GoRoute(path: AppRoutes.filter, builder: (_, __) => const FilterScreen()),
      GoRoute(path: AppRoutes.propertyDetail, builder: (_, state) {
        return PropertyDetailScreen(propertyId: state.pathParameters['id']!);
      }),
      GoRoute(path: AppRoutes.mapView, builder: (_, __) => const MapViewScreen()),
      GoRoute(path: AppRoutes.bookVisit, builder: (_, state) {
        return BookVisitScreen(propertyId: state.pathParameters['propertyId']!);
      }),
      GoRoute(path: AppRoutes.aiChat, builder: (_, __) => const AiChatScreen()),
      GoRoute(path: AppRoutes.editProfile, builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: AppRoutes.preferences, builder: (_, __) => const PreferencesScreen()),
      GoRoute(path: AppRoutes.notifications, builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: AppRoutes.payment, builder: (_, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return PaymentScreen(paymentData: extra ?? {});
      }),

      // Broker shell (bottom nav)
      ShellRoute(
        builder: (context, state, child) => BrokerMainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.brokerDashboard, builder: (_, __) => const BrokerDashboardScreen()),
          GoRoute(path: AppRoutes.brokerListings, builder: (_, __) => const BrokerListingsScreen()),
          GoRoute(path: AppRoutes.brokerLeads, builder: (_, __) => const BrokerLeadsScreen()),
          GoRoute(path: AppRoutes.brokerProfile, builder: (_, __) => const BrokerProfileScreen()),
        ],
      ),
      GoRoute(path: AppRoutes.addListing, builder: (_, __) => const AddListingScreen()),
      GoRoute(path: AppRoutes.leadPurchase, builder: (_, state) {
        return LeadPurchaseScreen(propertyId: state.pathParameters['propertyId']!);
      }),
      GoRoute(path: AppRoutes.brokerAnalytics, builder: (_, __) => const BrokerAnalyticsScreen()),
      GoRoute(path: AppRoutes.subscription, builder: (_, __) => const SubscriptionScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});
