import SwiftUI
import SwiftData

@main
struct KazaNamazApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [KazaBorcu.self, NotKaydi.self, IslemKaydi.self])
    }
}
