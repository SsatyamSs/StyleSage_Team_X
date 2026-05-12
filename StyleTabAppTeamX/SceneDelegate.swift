import UIKit
import FirebaseAuth

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)

        let storyboard = UIStoryboard(name: "Main", bundle: nil
        
        )

        // KEY LOGIC:
        // Auth.auth().currentUser is NOT nil if user already logged in.
        // Firebase saves the session automatically even after app is closed.
        if Auth.auth().currentUser != nil {
            // Already logged in — go straight to main app
            let mainVC = storyboard.instantiateViewController(
                withIdentifier: "MainTabBarController")
            window?.rootViewController = mainVC
        } else {
            // Not logged in — show the Sign In screen
            let loginVC = storyboard.instantiateViewController(

                withIdentifier: "SigninViewController")

            let nav = UINavigationController(rootViewController: loginVC)

            let appearance = UINavigationBarAppearance()

            appearance.configureWithTransparentBackground()

            appearance.shadowColor = .clear
            appearance.backgroundColor = .clear

            UINavigationBar.appearance().standardAppearance = appearance
            UINavigationBar.appearance().scrollEdgeAppearance = appearance
            UINavigationBar.appearance().compactAppearance = appearance

            UINavigationBar.appearance().tintColor = .white

            window?.rootViewController = nav
        }

        window?.makeKeyAndVisible()
    }

    
    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Save CoreData when app goes to background
        let app = UIApplication.shared.delegate as! AppDelegate
        let ctx = app.persistentContainer.viewContext
        if ctx.hasChanges { try? ctx.save() }
    }
}
