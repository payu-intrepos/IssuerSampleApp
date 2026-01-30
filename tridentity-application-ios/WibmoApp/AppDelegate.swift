//
//  AppDelegate.swift
//  WibmoApp
//
//  Created by mamatha YN on 21/01/21.
//

//
//  AppDelegate.swift
//  WibmoApp
//

import UIKit
import UserNotifications
import FirebaseCore
import FirebaseMessaging
import TridentitySDK
import CoreLocation
import LocalAuthentication

@main
class AppDelegate: UIResponder, UIApplicationDelegate, CLLocationManagerDelegate {
    var window: UIWindow?
    var fcmToken: String?
    var isNavigationAvailable: Bool = false
    lazy var appCtrl: AppCtrl = AppCtrl()
    
    // MARK: - UIApplicationDelegate
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        configureTridentitySDK()
        
        let locationManager = CLLocationManager()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        
        FirebaseApp.configure()
        
        let userDefault = UserDefaults.standard
        isNavigationAvailable = userDefault.bool(forKey: "TDYEnableAppNavigation")
        
        configWindow()
        
        Messaging.messaging().delegate = self
        
            let isbioMetricAvailable = LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
            let isBiometricPopupShown = UserDefaults.standard.value(forKey: "IsBiometricPopupShown") as? Bool ?? false
            if isbioMetricAvailable && !isBiometricPopupShown {
                LAContext().evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                           localizedReason: "Authenticate to open the app") { _, _ in
                    UserDefaults.standard.setValue(true, forKey: "IsBiometricPopupShown")
                }
            }
        
        registerAPNS(application)
        checkdidLaunchFromNotify(launchOptions)
        return true
    }
    
    // MARK: - Window/Root Setup
    private func configWindow() {
        let ctrl = appCtrl.screenCtrl
        window = UIWindow(frame: UIScreen.main.bounds)
        if isNavigationAvailable {
            window?.rootViewController = ctrl?.navController
            ctrl?.goHome()
        } else {
            guard let homeViewCtrl = HomeController.load(from: .parentClientAppStoryBoard) as? HomeController else { return }
            window?.rootViewController = homeViewCtrl
        }
        window?.makeKeyAndVisible()
    }
    
    // MARK: - URL Handling
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if url.host == "payment" {
            processToSdk(forURL: url)
        }
        return true
    }
    
    private func processToSdk(forURL url: URL) {
        let urlArray = url.absoluteString.components(separatedBy: "?")
        _ = base64Decoded(word: urlArray.last!)
    }
    
    func base64Decoded(word: String) -> String? {
        guard let base64Data = Data(base64Encoded: word) else { return nil }
        return String(data: base64Data, encoding: .utf8)
    }
}

// MARK: - Push Notification & SDK Configuration
extension AppDelegate {
    func selectedLocalEnviromentFromSetting() -> String {
        guard let userConfig = UserDefaults.standard.object(forKey: "SelectedEnvironmentConfiguration") as? [String],
              !userConfig.isEmpty,
              let environment = userConfig.first else {
            return "uat"
        }
        return environment
    }
    
    private func configureTridentitySDK() {
        _ = selectedLocalEnviromentFromSetting() // if you want to log/use later
        // Accessing shared triggers initializeSDK() in TridentitySDKInterface.init
        _ = TridentitySDKInterface.shared
    }
    
    private func checkdidLaunchFromNotify(_ launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        if let remoteNotification = launchOptions?[.remoteNotification] as? [AnyHashable: Any] {
            TridentityPushUtilityConstants.pushNotoficationAction = (true, remoteNotification)
        }
    }
    
    // MARK: Remote Notification Delegate Methods
    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Unable to register for remote notifications: \(error.localizedDescription)")
    }
    
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        print("APNS registration token: \(deviceToken)")
    }
}

// MARK: - Firebase Messaging Delegate
extension AppDelegate: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(String(describing: fcmToken))")
        self.fcmToken = fcmToken
        TridentitySDKInterface.shared.registerFCM(fcmToken: fcmToken ?? "", statusDelegate: self)
    }
}

// MARK: - Notification Center & SDK Delegate
@available(iOS 10, *)
extension AppDelegate: TridentSDKDelegate {
    func fetchStatus(data: [String: Any]) {
        print("fetchStatus \(data)")
    }
    
    func showCustomerStatus(message: String) {
        print("showCustomerStatus \(message)")
    }
    
    fileprivate var rootViewController: UIViewController? {
        return UIApplication.shared.windows.filter { $0.isKeyWindow }.first?.rootViewController
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {

    private func registerAPNS(_ appInstance: UIApplication) {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("APNS registration ERROR: \(error.localizedDescription)")
            } else {
                DispatchQueue.main.async {
                    appInstance.registerForRemoteNotifications()
                }
            }
        }
    }
    
    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        print("Notification received: \(userInfo)")
        completionHandler(.newData)
    }
    
    // 1. When notification arrives in the foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                               willPresent notification: UNNotification,
                               withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        guard let action = userInfo["action"] as? String, action != "NotifyClear" else {
            completionHandler([])
            return
        }

        if UIApplication.shared.applicationState == .active {
            self.processTransactionFromNotification(userInfo: userInfo)
            completionHandler([.sound])
        } else {
            if #available(iOS 14.0, *) {
                completionHandler([.sound, .banner])
            } else {
                completionHandler([.sound, .alert])
            }
        }
    }

    // 2. When notification is tapped (background/inactive)
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        self.processTransactionFromNotification(userInfo: userInfo)
        completionHandler()
    }

    // Helper: always process via TridentitySDK (Issuer UI)
    private func processTransactionFromNotification(userInfo: [AnyHashable: Any]) {
        let auth = TridentitySDKInterface.shared
        DispatchQueue.main.async { [weak self] in
            if let viewNavigation = self?.rootViewController {
                auth.processTransaction(notificationInfo: userInfo, presenter: viewNavigation)
            }
        }
    }
}
