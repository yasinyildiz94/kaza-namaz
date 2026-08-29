import SwiftUI
import SwiftData

@main
struct KazaNamazApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
                .tint(Tema.vurgu)
        }
        .modelContainer(for: [KazaBorcu.self, NotKaydi.self, IslemKaydi.self, GunDurumu.self])
    }
}
