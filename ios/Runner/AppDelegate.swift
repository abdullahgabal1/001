import Flutter
import UIKit

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

        // ── Security: prevent screenshots (iOS) ─────────────────────────
        // Add a secure text field overlay to block screenshots
        // Note: iOS cannot fully prevent screenshots but can detect them
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenshotTaken),
            name: UIApplication.userDidTakeScreenshotNotification,
            object: nil
        )

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    @objc func screenshotTaken() {
        // Log the screenshot attempt — can be used for analytics/security alerts
        print("[SECURITY] Screenshot detected")
    }
}
