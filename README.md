# Aqar AI — Flutter App

Real Estate Intelligence mobile app for iOS and Android.

## Architecture
- **State Management**: Riverpod (StateNotifier + FutureProvider)
- **Navigation**: GoRouter with auth guards and shell routes
- **Network**: Dio with JWT interceptor, token refresh, SSL pinning, retry
- **Storage**: FlutterSecureStorage (tokens) + SharedPreferences (cache)
- **Payments**: Paymob via WebView iframe
- **Push Notifications**: Firebase FCM
- **AI Chat**: Real-time OpenAI chat via backend API

## Project Structure
```
lib/
├── core/
│   ├── api/          # Dio client, endpoints, interceptors, SSL pinning
│   ├── constants/    # Colors, sizes, strings
│   ├── router/       # GoRouter + auth guards
│   ├── theme/        # Material theme
│   ├── utils/        # Validators, formatters
│   └── widgets/      # AppTextField, AppButton, reusable UI
└── features/
    ├── splash/        # Animated splash screen
    ├── onboarding/    # 2-page onboarding
    ├── auth/          # Login, Register, Broker Register, OTP
    ├── home/          # Home feed with featured + recommended
    ├── property/      # Detail, Search (filters), Book Visit, Map
    ├── ai_chat/       # OpenAI-powered AI assistant chat
    ├── saved/         # Favorites list
    ├── profile/       # Profile, Edit, Preferences
    ├── notifications/ # FCM notifications list
    ├── payment/       # Paymob iframe + method selector
    └── broker/        # Dashboard, Listings, Leads, Analytics, Subscription
```

## Setup

### 1. Install dependencies
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### 2. Configure environment
```bash
cp .env .env.local
# Fill in API_BASE_URL and GOOGLE_MAPS_API_KEY
```

### 3. Firebase (FCM)
- Download `google-services.json` → `android/app/`
- Download `GoogleService-Info.plist` → `ios/Runner/`

### 4. Android certificate pinning
In `android/app/src/main/res/xml/network_security_config.xml`:
Replace `REPLACE_WITH_YOUR_CERT_SHA256_FINGERPRINT==` with your actual cert pin.

Get your pin:
```bash
openssl s_client -connect api.aqar.ai:443 | openssl x509 -pubkey -noout | \
  openssl pkey -pubin -outform DER | openssl dgst -sha256 -binary | base64
```

### 5. Run
```bash
flutter run                    # Debug
flutter run --release          # Release
flutter build apk --release    # Android APK
flutter build ios --release    # iOS
```

## Security Features
| Feature | Implementation |
|---|---|
| Token storage | `FlutterSecureStorage` (AES encrypted) |
| Auto token refresh | Dio interceptor on 401 |
| SSL pinning | `network_security_config.xml` (Android) |
| Certificate validation | Custom `HttpClient.badCertificateCallback` |
| Retry with backoff | Exponential backoff, max 3 retries |
| Input validation | `Validators` class on all forms |
| Screen lock | Portrait-only via `SystemChrome` |
| Text scale cap | Max 1.2× to prevent layout breaks |
| ProGuard | Strip debug logs + obfuscate in release |
| HTTPS only | `NSAppTransportSecurity` (iOS) + network_security_config (Android) |

## User Flows
- **User**: Register → OTP → Home → Search (filters) → Property Detail → Book Visit → Payment
- **User**: Home → AI Chat → Get Suggestions → Save → Leads auto-created for broker
- **Broker**: Register → OTP → Dashboard → Add Listing → Manage Leads → Buy Subscription
