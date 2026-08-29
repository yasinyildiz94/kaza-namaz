import SwiftUI

enum Tema {
    static let zeminUst = Color(red: 0.96, green: 0.97, blue: 0.95)
    static let zeminAlt = Color(red: 0.90, green: 0.93, blue: 0.90)
    static let kart = Color.white.opacity(0.82)
    static let metin = Color(red: 0.18, green: 0.24, blue: 0.22)
    static let soluk = Color(red: 0.42, green: 0.48, blue: 0.45)
    static let vurgu = Color(red: 0.28, green: 0.52, blue: 0.42)
    static let gül = Color(red: 0.72, green: 0.48, blue: 0.52)
    static let altin = Color(red: 0.72, green: 0.60, blue: 0.34)

    static let baslikFont = Font.system(.largeTitle, design: .serif).weight(.semibold)
    static let altBaslikFont = Font.system(.title2, design: .serif).weight(.medium)
    static let govdeFont = Font.system(.body, design: .rounded)
}

struct ArkaPlanGradient: View {
    var body: some View {
        LinearGradient(
            colors: [Tema.zeminUst, Tema.zeminAlt, Color(red: 0.93, green: 0.91, blue: 0.94)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .overlay {
            GeometryReader { geo in
                Circle()
                    .fill(Tema.gül.opacity(0.08))
                    .frame(width: geo.size.width * 0.7)
                    .blur(radius: 40)
                    .offset(x: -geo.size.width * 0.2, y: -40)
                Circle()
                    .fill(Tema.vurgu.opacity(0.10))
                    .frame(width: geo.size.width * 0.8)
                    .blur(radius: 50)
                    .offset(x: geo.size.width * 0.35, y: geo.size.height * 0.45)
            }
            .allowsHitTesting(false)
        }
    }
}
