// ─── Brand Colors (extracted from Figma screens) ──────────────────────────
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const Color primary = Color(0xFF0D4F6C);      // Dark teal
  static const Color primaryLight = Color(0xFF1A6E8E);
  static const Color primaryDark = Color(0xFF083A52);

  // Accent
  static const Color accent = Color(0xFFF97316);       // Orange
  static const Color accentLight = Color(0xFFFFEDD5);

  // AI badge green
  static const Color aiBadge = Color(0xFF22C55E);

  // Background
  static const Color background = Color(0xFFF0F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFE8F4F8);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Lead badges
  static const Color leadHot = Color(0xFFEF4444);
  static const Color leadWarm = Color(0xFFF59E0B);
  static const Color leadCold = Color(0xFF94A3B8);
  static const Color leadNew = Color(0xFF22C55E);

  // Cards (property tag colors from Figma)
  static const Color cardNew = Color(0xFF0D4F6C);
  static const Color cardHot = Color(0xFF1A6E8E);
  static const Color cardSave = Color(0xFFC2410C);

  // Border
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderFocused = Color(0xFF0D4F6C);

  // Splash gradient
  static const List<Color> splashGradient = [
    Color(0xFF083A52),
    Color(0xFF0D4F6C),
    Color(0xFF1A6E8E),
  ];
}

class AppSizes {
  AppSizes._();
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusCircle = 100;

  static const double paddingSm = 8;
  static const double paddingMd = 16;
  static const double paddingLg = 24;
  static const double paddingXl = 32;

  static const double iconSm = 16;
  static const double iconMd = 24;
  static const double iconLg = 32;

  static const double buttonHeight = 54;
  static const double inputHeight = 56;
  static const double cardRadius = 16;
  static const double appBarHeight = 60;

  static const double bottomNavHeight = 72;
}

class AppStrings {
  AppStrings._();

  static const String appName = 'Aqar AI';
  static const String tagline = 'Real Estate Intelligence';
  static const String splashSub = 'Find your perfect home\npowered by AI.';

  // Auth
  static const String welcomeBack = 'Welcome back 👋';
  static const String signInSubtitle = 'Sign in to find your perfect property';
  static const String emailAddress = 'EMAIL ADDRESS';
  static const String password = 'PASSWORD';
  static const String forgotPassword = 'Forgot password?';
  static const String signIn = 'Sign In';
  static const String loginAsBroker = 'Login as  BROKER';
  static const String justBrowsing = 'Just browsing?';
  static const String skip = 'Skip →';
  static const String newHere = 'New here?';
  static const String createAccount = 'Create account';
  static const String getStarted = 'Get Started →';
  static const String alreadyHaveAccount = 'Already have account? Sign in';

  // Nav
  static const String home = 'Home';
  static const String search = 'Search';
  static const String saved = 'Saved';
  static const String profile = 'Profile';
  static const String dashboard = 'Dashboard';
  static const String listings = 'Listings';
  static const String leads = 'Leads';

  // AI
  static const String aiAssistant = 'Aqar AI Assistant';
  static const String aiOnline = 'Online — Ready to help';
  static const String askAnything = 'Ask me anything...';
}
