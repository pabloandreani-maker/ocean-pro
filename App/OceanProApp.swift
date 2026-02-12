import SwiftUI
import FirebaseCore

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct OceanProApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    // TODO: remplacer par FirebaseAuth.currentUser.uid quand l’auth sera en place.
    private let currentUserId: String = "demo-user"
    private let sessionRepository: SessionRepository = FirebaseSessionRepository()
    private let spotRepository: SpotRepository = FirebaseSpotRepository()

    var body: some Scene {
        WindowGroup {
            DashboardView(
                userId: currentUserId,
                sessionRepository: sessionRepository,
                spotRepository: spotRepository
            )
        }
    }
}

