import SwiftData
import SwiftUI
import UIKit

@main
struct Daily5App: App {
    @State private var baseDate = Date()
    @Environment(\.scenePhase) private var scenePhase
    private let modelContainer = Self.makeModelContainer()

    var body: some Scene {
        WindowGroup {
            ContentView(baseDate: $baseDate)
                .id(Calendar.current.startOfDay(for: baseDate))
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                    baseDate = Date()
                }
        }
        .modelContainer(modelContainer)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                baseDate = Date()
            }
        }
    }

    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([DailyTask.self])
        let supportDirectory = URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(at: supportDirectory, withIntermediateDirectories: true)

        let storeURL = supportDirectory.appending(path: "Daily5.store")
        let configuration = ModelConfiguration(schema: schema, url: storeURL)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            resetStore(at: storeURL)
            do {
                return try ModelContainer(for: schema, configurations: [configuration])
            } catch {
                fatalError("Unable to create Daily5 SwiftData store: \(error)")
            }
        }
    }

    private static func resetStore(at storeURL: URL) {
        let fileManager = FileManager.default
        let relatedURLs = [
            storeURL,
            storeURL.appendingPathExtension("shm"),
            storeURL.appendingPathExtension("wal")
        ]

        for url in relatedURLs where fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }
    }
}
