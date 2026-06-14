import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─── Keys stored in secure storage ────────────────────────────────────────
const _kAccessToken = 'access_token';
const _kRefreshToken = 'refresh_token';

class SecureTokenStorage {
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  Future<void> saveTokens(String access, String refresh) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: access),
      _storage.write(key: _kRefreshToken, value: refresh),
    ]);
  }

  Future<String?> getAccessToken() => _storage.read(key: _kAccessToken);
  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}

// ─── Main API Client ───────────────────────────────────────────────────────
class ApiClient {
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.aqar.ai/api/v1',
  );

  // Max retry attempts for failed requests before giving up
  static const int _maxRetries = 3;

  final SecureTokenStorage _tokenStorage;
  late final Dio _dio;

  ApiClient(this._tokenStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // Security: prevent MIME sniffing
          'X-Content-Type-Options': 'nosniff',
        },
        // Never follow redirects automatically — prevents open redirect attacks
        followRedirects: false,
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    _setupSSLPinning();
    _addInterceptors();
  }

  // ── SSL / Certificate Pinning ──────────────────────────────────────────
  void _setupSSLPinning() {
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      
      client.badCertificateCallback = (X509Certificate cert, String host, int port) {
        if (!const bool.fromEnvironment('dart.vm.product')) {
          return true; // Lenient in debug
        }
        
        // In production: verify cert fingerprint to prevent MITM attacks
        final expectedFingerprint = dotenv.env['SSL_CERT_FINGERPRINT'];
        if (expectedFingerprint == null || expectedFingerprint.isEmpty) {
          return false; // Reject if fingerprint is missing in production
        }

        final certBytes = cert.der;
        final fingerprint = sha256.convert(certBytes).toString();
        
        return fingerprint.toLowerCase() == expectedFingerprint.toLowerCase();
      };
      return client;
    };
  }

  // ── Interceptors: Auth + Refresh + Logging ─────────────────────────────
  void _addInterceptors() {
    _dio.interceptors.addAll([
      // 1. Attach Bearer token to every request
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),

      // 2. Auto-refresh token on 401
      InterceptorsWrapper(
        onError: (DioException err, handler) async {
          if (err.response?.statusCode == 401) {
            final refreshed = await _refreshAccessToken();
            if (refreshed) {
              // Retry original request with new token
              final token = await _tokenStorage.getAccessToken();
              err.requestOptions.headers['Authorization'] = 'Bearer $token';
              final retryResponse = await _dio.fetch(err.requestOptions);
              return handler.resolve(retryResponse);
            } else {
              // Refresh failed — clear tokens (user must re-login)
              await _tokenStorage.clearAll();
            }
          }
          return handler.next(err);
        },
      ),

      // 3. Retry on network errors (max 3 times with exponential backoff)
      InterceptorsWrapper(
        onError: (DioException err, handler) async {
          if (_isNetworkError(err)) {
            int retryCount = err.requestOptions.extra['retryCount'] ?? 0;
            if (retryCount < _maxRetries) {
              err.requestOptions.extra['retryCount'] = retryCount + 1;
              // Exponential backoff: 1s, 2s, 4s
              await Future.delayed(Duration(seconds: 1 << retryCount));
              try {
                final response = await _dio.fetch(err.requestOptions);
                return handler.resolve(response);
              } catch (e) {
                // Will fall through to error handler
              }
            }
          }
          return handler.next(err);
        },
      ),

      // 4. Log requests in debug mode only
      if (!const bool.fromEnvironment('dart.vm.product'))
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => debugPrint('[API] $obj'),
        ),
    ]);
  }

  bool _isNetworkError(DioException err) =>
      err.type == DioExceptionType.connectionTimeout ||
      err.type == DioExceptionType.receiveTimeout ||
      err.type == DioExceptionType.connectionError;

  Future<bool> _refreshAccessToken() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) return false;

      // Use a clean Dio instance (no auth interceptor) to avoid infinite loop
      final refreshDio = Dio(BaseOptions(baseUrl: _baseUrl));
      final response = await refreshDio.post(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccess = response.data['data']['access'] as String?;
        if (newAccess != null) {
          await _tokenStorage.saveTokens(newAccess, refreshToken);
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Dio get dio => _dio;
}

// ─── Generic API Response wrapper ─────────────────────────────────────────
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : null,
      errors: json['errors'] as Map<String, dynamic>?,
    );
  }
}

// ─── Providers ────────────────────────────────────────────────────────────
final secureTokenStorageProvider = Provider<SecureTokenStorage>(
  (_) => SecureTokenStorage(),
);

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(secureTokenStorageProvider);
  return ApiClient(storage);
});

// Helper to print in debug
void debugPrint(String msg) {
  assert(() {
    // ignore: avoid_print
    print(msg);
    return true;
  }());
}
