package com.aqar.aqar_ai

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import com.aqar.ai.BuildConfig

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // ── Security: prevent screenshots & screen recording ──────────────
        // Remove FLAG_SECURE in DEBUG builds if needed for testing
        if (!BuildConfig.DEBUG) {
            window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE
            )
        }
    }
}
