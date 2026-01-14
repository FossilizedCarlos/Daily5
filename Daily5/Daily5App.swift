import SwiftUI

@main
struct Daily5App: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = TaskStore.shared
    @State private var baseDate = Date()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(baseDate: $baseDate)
                .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
                .environmentObject(store)
                .onAppear {
                    store.requestBadgeAuthorizationIfNeeded()
                    store.updateBadgeForToday()
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                    baseDate = Date()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                baseDate = Date()
                store.updateBadgeForToday()
            }
        }
    }
}
