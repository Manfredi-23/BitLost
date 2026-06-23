import SwiftUI
import SwiftData

@main
struct bitLostApp: App {
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([Block.self, Climb.self])
        let configuration = ModelConfiguration(schema: schema)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
        SeedData.seedIfNeeded(context: modelContainer.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            SplashScreen()
        }
        .modelContainer(modelContainer)
    }
}
