import SwiftUI
import SwiftData

struct AyarlarView: View {
    @Environment(\.modelContext) private var context
    @AppStorage("kurulumTamam") private var kurulumTamam = false
    @Query private var borclar: [KazaBorcu]

    @State private var sifirlaOnay = false
    @State private var notlariDaSil = true

    private var baslangicToplam: Int { BorcServisi.toplamBaslangic(borclar) }
    private var kalanToplam: Int { BorcServisi.toplamKalan(borclar) }

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                ScrollView {
                    VStack(alignment: .leading, spacing: Tema.Bosluk.lg) {
                        ozetKart
                        sifirlaKart
                    }
                    .padding(Tema.Bosluk.lg)
                }
            }
            .navigationTitle("Ayarlar")
            .temaNavigasyon()
            .confirmationDialog(
                "Defteri sıfırla?",
                isPresented: $sifirlaOnay,
                titleVisibility: .visible
            ) {
                Button("Sıfırla ve yeniden başla", role: .destructive) {
                    BorcServisi.defteriSifirla(context: context, notlariDaSil: notlariDaSil)
                    kurulumTamam = false
                }
                Button("Vazgeç", role: .cancel) {}
            } message: {
                Text(
                    notlariDaSil
                    ? "Tüm borçlar, işlem geçmişi ve notlar silinir. Yıl/gün girişini baştan yapabilirsin."
                    : "Borçlar ve işlem geçmişi silinir; notların kalır. Yıl/gün girişini baştan yapabilirsin."
                )
            }
        }
    }

    private var ozetKart: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            TemaBolumBasligi(baslik: "Mevcut defter")
            HStack {
                Text("Başlangıç")
                    .font(Tema.govdeFont)
                    .foregroundStyle(Tema.metinIkincil)
                Spacer()
                Text(baslangicToplam.formatted())
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(Tema.metin)
            }
            HStack {
                Text("Kalan")
                    .font(Tema.govdeFont)
                    .foregroundStyle(Tema.metinIkincil)
                Spacer()
                Text(kalanToplam.formatted())
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(Tema.metin)
            }
            Text("Yanlış yıl veya gün girdiysen aşağıdan sıfırlayıp yeniden başlayabilirsin.")
                .font(Tema.dipnotFont)
                .foregroundStyle(Tema.metinIkincil)
                .padding(.top, 4)
        }
        .temaKart(padding: Tema.Bosluk.lg)
    }

    private var sifirlaKart: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.md) {
            TemaBolumBasligi(
                baslik: "Yeniden başla",
                alt: "Kurulum ekranına dönülür; doğru yıl veya günü girebilirsin."
            )

            TemaToggleSatiri(baslik: "Notları da sil", acik: $notlariDaSil)

            Button {
                sifirlaOnay = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Defteri sıfırla")
                        .font(.system(.headline, design: .rounded))
                }
                .foregroundStyle(Tema.gul)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Tema.Bosluk.md)
                .background(Tema.gul.opacity(0.12), in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous)
                        .strokeBorder(Tema.gul.opacity(0.35), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
        .temaKart(padding: Tema.Bosluk.lg)
    }
}
