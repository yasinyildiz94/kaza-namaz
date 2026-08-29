import SwiftUI

struct AnaTabView: View {
    var body: some View {
        TabView {
            AnaSayfaView()
                .tabItem {
                    Label("Defter", systemImage: "book.closed.fill")
                }

            NotlarView()
                .tabItem {
                    Label("Notlar", systemImage: "square.and.pencil")
                }

            GecmisView()
                .tabItem {
                    Label("Geçmiş", systemImage: "clock.arrow.circlepath")
                }

            AyarlarView()
                .tabItem {
                    Label("Ayarlar", systemImage: "gearshape.fill")
                }
        }
    }
}
