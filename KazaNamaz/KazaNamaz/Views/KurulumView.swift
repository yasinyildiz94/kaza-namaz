import SwiftUI
import SwiftData

struct KurulumView: View {
    @Environment(\.modelContext) private var context
    @Binding var kurulumTamam: Bool

    @State private var yil: Int = 10
    @State private var manuelGun: String = ""
    @State private var manuelMod = false
    @State private var animasyon = false

    private var hesaplananGun: Int {
        if manuelMod {
            return max(0, Int(manuelGun) ?? 0)
        }
        return yil * 365
    }

    var body: some View {
        ZStack {
            ArkaPlanGradient()

            ScrollView {
                VStack(alignment: .leading, spacing: Tema.Bosluk.xl) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Kaza Namazı Defteri")
                            .font(Tema.baslikFont)
                            .foregroundStyle(Tema.metin)
                            .opacity(animasyon ? 1 : 0)
                            .offset(y: animasyon ? 0 : 12)

                        Text("Kağıt defterdeki gibi her vakit için borcunu kaydet, kıldıkça eksilt, yeni kaza olunca ekle.")
                            .font(Tema.govdeFont)
                            .foregroundStyle(Tema.metinIkincil)
                            .opacity(animasyon ? 1 : 0)
                            .offset(y: animasyon ? 0 : 8)
                    }
                    .padding(.top, Tema.Bosluk.xl)

                    VStack(alignment: .leading, spacing: Tema.Bosluk.md) {
                        Text(manuelMod ? "Toplam gün sayısı" : "Kaç yıllık borç?")
                            .font(Tema.altBaslikFont)
                            .foregroundStyle(Tema.metin)

                        if manuelMod {
                            TemaMetinAlani(placeholder: "Örn. 3650", metin: $manuelGun, klavye: .numberPad)
                        } else {
                            TemaStepperSatiri(etiket: "\(yil) yıl", deger: $yil, aralik: 1...40)
                        }

                        TemaToggleSatiri(baslik: "Günü elle gir", acik: $manuelMod)

                        Text("Her vakit için \(hesaplananGun.formatted()) adet kaza kaydedilecek (Sabah, Öğle, İkindi, Akşam, Yatsı, Vitir).")
                            .font(Tema.dipnotFont)
                            .foregroundStyle(Tema.metinIkincil)
                    }
                    .temaKart()

                    TemaAnaButon(baslik: "Defteri Başlat", devreDisi: hesaplananGun <= 0) {
                        guard hesaplananGun > 0 else { return }
                        BorcServisi.baslangicBorclariniOlustur(context: context, gunSayisi: hesaplananGun)
                        kurulumTamam = true
                    }
                }
                .padding(Tema.Bosluk.xl)
            }
        }
        .temaNavigasyon()
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                animasyon = true
            }
        }
    }
}
