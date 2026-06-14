# Keep Flutter engine
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep flutter_secure_storage (critical for auth token persistence)
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class androidx.security.crypto.** { *; }
-keep class androidx.security.** { *; }

# Keep shared_preferences (critical for user session cache)
-keep class io.flutter.plugins.sharedpreferences.** { *; }
-keep class android.content.SharedPreferences { *; }

# Suppress missing Play Core split-install classes (only needed for Play Store splits)
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# Keep Dio/OkHttp (networking)
-dontwarn okhttp3.**
-keep class okhttp3.** { *; }
-keepattributes Signature

# Keep Riverpod
-keep class dev.icerock.moko.** { *; }

# Keep Firebase Messaging
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Keep WebView (Paymob iframe)
-keep class android.webkit.** { *; }

# Strip logs in release
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}
