import UIKit
import Flutter
import FirebaseCore
import FirebaseMessaging
import firebase_messaging

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    // UIScene registers plugins after launch, too late for firebase_messaging to become the
    // notification-center delegate on its own: taps on pushes never reached Dart and
    // getInitialMessage() never resolved. Apple requires this before launch returns.
    FLTFirebaseMessagingPlugin.configureNotificationCenterDelegate()
    // With the implicit engine (UIScene lifecycle) plugins register after launch, so
    // firebase_messaging no longer asks iOS for the APNs token at startup. Request it here,
    // otherwise there is no APNs token, no FCM token and no push notifications.
    application.registerForRemoteNotifications()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    // Hand the APNs token to Firebase explicitly (don't rely only on method swizzling).
    Messaging.messaging().apnsToken = deviceToken
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
