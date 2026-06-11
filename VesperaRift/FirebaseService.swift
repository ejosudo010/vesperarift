import FirebaseAnalytics
import FirebaseCore
import FirebaseMessaging
import UIKit
import UserNotifications

final class FirebaseAppDelegate: NSObject, UIApplicationDelegate, MessagingDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseRuntime.configureIfPossible()
        configurePushNotifications(for: application)
        FirebaseRuntime.logEvent("app_launch", parameters: ["surface": "vespera_rift"])
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("Firebase push registration failed: \(error.localizedDescription)")
    }

    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken else { return }
        print("Firebase FCM token: \(fcmToken)")
        FirebaseRuntime.logEvent("fcm_token_ready")
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .badge]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        FirebaseRuntime.logEvent(
            "push_open",
            parameters: [
                "action": response.actionIdentifier,
                "category": response.notification.request.content.categoryIdentifier
            ]
        )
    }

    private func configurePushNotifications(for application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error {
                print("Firebase notification authorization failed: \(error.localizedDescription)")
            }

            guard granted else {
                print("Firebase notification authorization denied")
                return
            }

            DispatchQueue.main.async {
                application.registerForRemoteNotifications()
            }
        }
    }
}

enum FirebaseRuntime {
    private(set) static var isConfigured = false

    static func configureIfPossible() {
        guard !isConfigured else { return }

        if FirebaseApp.app() != nil {
            isConfigured = true
            return
        }

        guard
            let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
            let options = FirebaseOptions(contentsOfFile: path)
        else {
            print("Firebase skipped: add GoogleService-Info.plist to the VesperaRift target.")
            return
        }

        FirebaseApp.configure(options: options)
        Analytics.setAnalyticsCollectionEnabled(true)
        isConfigured = true
    }

    static func logEvent(_ name: String, parameters: [String: Any]? = nil) {
        guard isConfigured else { return }
        Analytics.logEvent(name, parameters: parameters)
    }
}
