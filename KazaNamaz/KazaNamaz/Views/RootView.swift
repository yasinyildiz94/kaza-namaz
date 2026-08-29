import SwiftUI
import SwiftData

struct RootView: View {
    @Query private var borclar: [KazaBorcu]
    @AppStorage("kurulumTamam") private var kurulumTamam = false

    var body: some View {
        Group {
            if !kurulumTamam || borclar.isEmpty {
                KurulumView(kurulumTamam: $kurulumTamam)
            } else {
                AnaTabView()
            }
        }
        .tint(Tema.vurgu)
    }
}
