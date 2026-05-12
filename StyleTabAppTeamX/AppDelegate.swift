import UIKit
import CoreData
import FirebaseCore

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    // MARK: - CoreData Stack
    // Using NSPersistentContainer (without CloudKit — add CloudKit later when Apple Developer account is ready)
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "Wardrobe")
        container.loadPersistentStores { description, error in
            if let error = error {
                // If this crashes, check Wardrobe.xcdatamodeld exists (Step 4)
                fatalError("CoreData failed: \(error)")
            }
        }
        // This makes data merge properly when saved
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()

    // Shortcut — use this anywhere to access the database
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }

    // MARK: - App Launch
    func application(_ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
        [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Firebase MUST be configured before anything else
        FirebaseApp.configure()
        return true
    }

    // Save database when app closes
    func applicationWillTerminate(_ application: UIApplication) {
        let ctx = persistentContainer.viewContext
        if ctx.hasChanges { try? ctx.save() }
    }

    func application(_ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration",
            sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {}
}
