class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String register = '/auth/register/';
  static const String registerBroker = '/auth/register/broker/';
  static const String login = '/auth/login/';
  static const String tokenRefresh = '/auth/token/refresh/';
  static const String verifyOtp = '/auth/verify-otp/';
  static const String logout = '/auth/logout/';
  static const String profile = '/auth/profile/';
  static const String preferences = '/auth/preferences/';

  // Properties
  static const String listings = '/properties/listings/';
  static String listingDetail(String id) => '/properties/listings/$id/';
  static const String favorites = '/properties/favorites/';
  static String favoriteDetail(String id) => '/properties/favorites/$id/';
  static const String visits = '/properties/visits/';

  // Brokers
  static const String brokerProfile = '/brokers/profile/';
  static const String brokerDashboard = '/brokers/profile/dashboard/';
  static const String brokerLeads = '/brokers/leads/';
  static String leadStatus(String id) => '/brokers/leads/$id/status/';
  static const String brokerListings = '/properties/listings/';

  // AI
  static const String aiChat = '/ai/chat/';
  static String trackSuggestion(String id) => '/ai/suggestions/$id/track/';

  // Payments
  static const String initiatePayment = '/payments/initiate/';

  // Notifications
  static const String notifications = '/notifications/';
  static String markRead(String id) => '/notifications/$id/mark_read/';
  static const String markAllRead = '/notifications/mark_all_read/';
  static const String unreadCount = '/notifications/unread_count/';
}
