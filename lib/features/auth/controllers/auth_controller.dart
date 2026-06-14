import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_models.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

const _kUserKey = 'cached_user';

// ─── Auth State Notifier ───────────────────────────────────────────────────
class AuthController extends StateNotifier<AuthState> {
  final ApiClient _api;
  final SecureTokenStorage _tokenStorage;

  AuthController(this._api, this._tokenStorage) : super(const AuthState()) {
    _restoreSession();
  }

  // Restore saved session on app start
  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_kUserKey);
      final token = await _tokenStorage.getAccessToken();
      if (userJson != null && token != null) {
        final user = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        state = AuthState(user: user, isInitialized: true);
      } else {
        state = state.copyWith(isInitialized: true);
      }
    } catch (_) {
      state = state.copyWith(isInitialized: true);
    }
  }

  Future<void> _cacheUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserKey, jsonEncode(user.toJson()));
  }

  // ── Login ────────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await _api.dio.post(
        ApiEndpoints.login,
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );
      if (resp.statusCode == 200) {
        final tokens = resp.data['access'] != null ? resp.data : resp.data['data'];
        await _tokenStorage.saveTokens(
          tokens['access'] as String,
          tokens['refresh'] as String,
        );
        // Fetch profile
        await _fetchAndSetProfile();
        return true;
      }
      state = state.copyWith(isLoading: false, error: resp.data['detail'] ?? 'Login failed');
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Network error. Please try again.');
      return false;
    }
  }

  // ── Register (User) ──────────────────────────────────────────────────────
  Future<bool> register({
    required String email,
    required String fullName,
    required String password,
    String? phone,
    int? age,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await _api.dio.post(
        ApiEndpoints.register,
        data: {
          'email': email.trim().toLowerCase(),
          'full_name': fullName.trim(),
          'password': password,
          if (phone != null) 'phone': phone,
          if (age != null) 'age': age,
        },
      );
      if (resp.data['success'] == true) {
        final data = resp.data['data'] as Map<String, dynamic>;
        final tokens = data['tokens'] as Map<String, dynamic>;
        await _tokenStorage.saveTokens(
          tokens['access'] as String,
          tokens['refresh'] as String,
        );
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        state = AuthState(user: user);
        await _cacheUser(user);
        return true;
      }
      final errors = resp.data['errors'];
      state = state.copyWith(isLoading: false, error: errors?.toString() ?? 'Registration failed');
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Network error. Please try again.');
      return false;
    }
  }

  // ── Register (Broker) ────────────────────────────────────────────────────
  Future<bool> registerBroker({
    required String email,
    required String fullName,
    required String password,
    String? phone,
    int? age,
    String? companyName,
    String? licenseNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await _api.dio.post(
        ApiEndpoints.registerBroker,
        data: {
          'email': email.trim().toLowerCase(),
          'full_name': fullName.trim(),
          'password': password,
          if (phone != null) 'phone': phone,
          if (age != null) 'age': age,
          if (companyName != null) 'company_name': companyName,
          if (licenseNumber != null) 'license_number': licenseNumber,
        },
      );
      if (resp.data['success'] == true) {
        final data = resp.data['data'] as Map<String, dynamic>;
        final tokens = data['tokens'] as Map<String, dynamic>;
        await _tokenStorage.saveTokens(
          tokens['access'] as String,
          tokens['refresh'] as String,
        );
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        state = AuthState(user: user);
        await _cacheUser(user);
        return true;
      }
      state = state.copyWith(isLoading: false, error: 'Broker registration failed');
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Network error. Please try again.');
      return false;
    }
  }

  // ── Verify OTP ───────────────────────────────────────────────────────────
  Future<bool> verifyOtp(String otp) async {
    try {
      final resp = await _api.dio.post(
        ApiEndpoints.verifyOtp,
        data: {'otp': otp, 'channel': 'email'},
      );
      if (resp.data['success'] == true) {
        // Update local user verification status
        final updated = state.user?.copyWith(isVerified: true);
        if (updated != null) {
          state = state.copyWith(user: updated);
          await _cacheUser(updated);
        }
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      final refresh = await _tokenStorage.getRefreshToken();
      if (refresh != null) {
        await _api.dio.post(ApiEndpoints.logout, data: {'refresh': refresh});
      }
    } catch (_) {}
    await _tokenStorage.clearAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserKey);
    state = const AuthState();
  }

  // ── Fetch & cache profile ────────────────────────────────────────────────
  Future<void> _fetchAndSetProfile() async {
    try {
      final resp = await _api.dio.get(ApiEndpoints.profile);
      if (resp.data['success'] == true) {
        final user = UserModel.fromJson(
          resp.data['data'] as Map<String, dynamic>,
        );
        state = AuthState(user: user);
        await _cacheUser(user);
      }
    } catch (_) {}
  }

  Future<void> refreshProfile() => _fetchAndSetProfile();

  void clearError() => state = state.copyWith(error: null);
}

// ─── Providers ────────────────────────────────────────────────────────────
final authStateProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final api = ref.watch(apiClientProvider);
  final storage = ref.watch(secureTokenStorageProvider);
  return AuthController(api, storage);
});
