
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {



//    unused
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        // Firebase removed - using local storage instead
        print("🚀 AR-Mapper launched with local storage")
        
        // Initialize default users (admin and testuser)
        LocalStorageManager.shared.initializeDefaultUsers()
        
        // Clean up expired photos 2 days after posting
        LocalStorageManager.shared.deleteExpiredPhotos()
        
        return true
    }

    // MARK: UISceneSession Lifecycle
    //    unused

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    //    unused
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }


}

