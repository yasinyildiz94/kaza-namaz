import SwiftUI

// MARK: - Renk paleti (WCAG uyumlu, açık tema)

enum Tema {
    // Zemin
    static let zeminUst = Color(red: 0.97, green: 0.98, blue: 0.96)
    static let zeminAlt = Color(red: 0.92, green: 0.95, blue: 0.93)

    // Yüzeyler — opak, material yerine solid
    static let yuzey = Color.white
    static let yuzeyIkincil = Color(red: 0.98, green: 0.99, blue: 0.98)
    static let girisArkaPlan = Color(red: 0.96, green: 0.97, blue: 0.96)
    static let girisCerceve = Color(red: 0.82, green: 0.86, blue: 0.84)

    // Metin — yüksek kontrast
    static let metin = Color(red: 0.12, green: 0.16, blue: 0.14)
    static let metinIkincil = Color(red: 0.32, green: 0.38, blue: 0.35)
    static let metinSoluk = Color(red: 0.48, green: 0.53, blue: 0.50)
    static let metinUzeriVurgu = Color.white

    // Marka
    static let vurgu = Color(red: 0.22, green: 0.48, blue: 0.38)
    static let vurguKoyu = Color(red: 0.16, green: 0.36, blue: 0.28)
    static let gul = Color(red: 0.68, green: 0.38, blue: 0.44)
    static let altin = Color(red: 0.62, green: 0.52, blue: 0.30)
    static let basari = Color(red: 0.22, green: 0.48, blue: 0.38)
    static let uyari = Color(red: 0.68, green: 0.38, blue: 0.44)

    // Hayız takvimi
    static let hayiz = Color(red: 0.78, green: 0.28, blue: 0.32)
    static let temiz = Color(red: 0.28, green: 0.48, blue: 0.78)
    static let nifas = Color(red: 0.58, green: 0.32, blue: 0.62)

    // Eski isimler (geriye uyumluluk)
    static let kart = yuzey
    static let soluk = metinSoluk
    static let gül = gul

    // Tipografi
    static let baslikFont = Font.system(.largeTitle, design: .serif).weight(.semibold)
    static let altBaslikFont = Font.system(.title2, design: .serif).weight(.medium)
    static let govdeFont = Font.system(.body, design: .rounded)
    static let etiketFont = Font.system(.subheadline, design: .rounded).weight(.semibold)
    static let dipnotFont = Font.system(.footnote, design: .rounded)

    // Boşluk & köşe
    enum Bosluk {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
    }

    enum Kose {
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
        static let xl: CGFloat = 28
    }
}

// MARK: - Arka plan

struct ArkaPlanGradient: View {
    var body: some View {
        LinearGradient(
            colors: [Tema.zeminUst, Tema.zeminAlt, Color(red: 0.94, green: 0.93, blue: 0.96)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .overlay {
            GeometryReader { geo in
                Circle()
                    .fill(Tema.gul.opacity(0.06))
                    .frame(width: geo.size.width * 0.7)
                    .blur(radius: 40)
                    .offset(x: -geo.size.width * 0.2, y: -40)
                Circle()
                    .fill(Tema.vurgu.opacity(0.07))
                    .frame(width: geo.size.width * 0.8)
                    .blur(radius: 50)
                    .offset(x: geo.size.width * 0.35, y: geo.size.height * 0.45)
            }
            .allowsHitTesting(false)
        }
    }
}

// MARK: - View modifier'ları

struct TemaKartStili: ViewModifier {
    var padding: CGFloat = Tema.Bosluk.lg
    var kose: CGFloat = Tema.Kose.lg

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.yuzey, in: RoundedRectangle(cornerRadius: kose, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: kose, style: .continuous)
                    .strokeBorder(Tema.girisCerceve.opacity(0.6), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
    }
}

struct TemaMetinGirisStili: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(Tema.govdeFont)
            .foregroundStyle(Tema.metin)
            .tint(Tema.vurgu)
            .padding(Tema.Bosluk.md)
            .background(Tema.girisArkaPlan, in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous)
                    .strokeBorder(Tema.girisCerceve, lineWidth: 1)
            }
    }
}

struct TemaNavigasyonStili: ViewModifier {
    func body(content: Content) -> some View {
        content
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbarBackground(Tema.zeminUst.opacity(0.95), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}

struct TemaSheetStili: ViewModifier {
    func body(content: Content) -> some View {
        content
            .preferredColorScheme(.light)
            .tint(Tema.vurgu)
    }
}

extension View {
    func temaKart(padding: CGFloat = Tema.Bosluk.lg, kose: CGFloat = Tema.Kose.lg) -> some View {
        modifier(TemaKartStili(padding: padding, kose: kose))
    }

    func temaMetinGiris() -> some View {
        modifier(TemaMetinGirisStili())
    }

    func temaNavigasyon() -> some View {
        modifier(TemaNavigasyonStili())
    }

    func temaSheet() -> some View {
        modifier(TemaSheetStili())
    }
}
