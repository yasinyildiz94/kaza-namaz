import SwiftUI
import SwiftData

struct AyarlarView: View {
    @Environment(\.modelContext) private var context
    @AppStorage("kurulumTamam") private var kurulumTamam = false
    @AppStorage("cinsiyet") private var cinsiyetHam = ""
    @Query private var borclar: [KazaBorcu]

    @State private var sifirlaOnay = false
    @State private var notlariDaSil = true
    @State private var hayizTakvimAcik = false

    private var cinsiyet: Cinsiyet? { Cinsiyet(rawValue: cinsiyetHam) }
    private var baslangicToplam: Int { BorcServisi.toplamBaslangic(borclar) }
    private var kalanToplam: Int { BorcServisi.toplamKalan(borclar) }

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                ScrollView {
                    VStack(alignment: .leading, spacing: Tema.Bosluk.lg) {
                        ozetKart
                        if cinsiyet == .kadin {
                            hayizKart
                        }
                        sifirlaKart
                    }
                    .padding(Tema.Bosluk.lg)
                }
            }
            .navigationTitle("Ayarlar")
            .temaNavigasyon()
            .sheet(isPresented: $hayizTakvimAcik) {
                HayizTakvimDuzenleView()
                    .temaSheet()
            }
            .confirmationDialog(
                "Defteri sıfırla?",
                isPresented: $sifirlaOnay,
                titleVisibility: .visible
            ) {
                Button("Sıfırla ve yeniden başla", role: .destructive) {
                    BorcServisi.defteriSifirla(context: context, notlariDaSil: notlariDaSil)
                    cinsiyetHam = ""
                    kurulumTamam = false
                }
                Button("Vazgeç", role: .cancel) {}
            } message: {
                Text(
                    notlariDaSil
                    ? "Tüm borçlar, işlem geçmişi, hayız kayıtları ve notlar silinir."
                    : "Borçlar, işlem geçmişi ve hayız kayıtları silinir; notların kalır."
                )
            }
        }
    }

    private var ozetKart: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            TemaBolumBasligi(baslik: "Mevcut defter")
            if let cinsiyet {
                HStack {
                    Text("Cinsiyet")
                        .font(Tema.govdeFont)
                        .foregroundStyle(Tema.metinIkincil)
                    Spacer()
                    Text(cinsiyet.baslik)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Tema.metin)
                }
            }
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
            Text("Yanlış yıl, gün veya hayız işaretlemesi varsa sıfırlayıp yeniden başlayabilirsin.")
                .font(Tema.dipnotFont)
                .foregroundStyle(Tema.metinIkincil)
                .padding(.top, 4)
        }
        .temaKart(padding: Tema.Bosluk.lg)
    }

    private var hayizKart: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.md) {
            TemaBolumBasligi(
                baslik: "Hayız takvimi",
                alt: "Kırmızı: hayız · Mavi: temiz · Mor: nifas"
            )
            Button {
                hayizTakvimAcik = true
            } label: {
                Label("Takvimi düzenle", systemImage: "calendar")
                    .font(.headline)
                    .foregroundStyle(Tema.vurgu)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Tema.Bosluk.md)
                    .background(Tema.vurgu.opacity(0.1), in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .temaKart(padding: Tema.Bosluk.lg)
    }

    private var sifirlaKart: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.md) {
            TemaBolumBasligi(
                baslik: "Yeniden başla",
                alt: "Kurulum ekranına dönülür."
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

struct HayizTakvimDuzenleView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var isaretler: [Date: GunTuru] = [:]

    private var donem: (baslangic: Date, bitis: Date) {
        let bitis = Date.now
        let baslangic = Calendar.current.date(byAdding: .month, value: -12, to: bitis) ?? bitis
        return (baslangic, bitis)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()
                ScrollView {
                    HayizTakvimView(
                        isaretler: $isaretler,
                        donemBaslangic: donem.baslangic,
                        donemBitis: donem.bitis
                    )
                    .padding(Tema.Bosluk.lg)
                }
            }
            .navigationTitle("Hayız Takvimi")
            .navigationBarTitleDisplayMode(.inline)
            .temaNavigasyon()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                        .foregroundStyle(Tema.vurgu)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        HayizServisi.kaydetIsaretler(isaretler, context: context)
                        dismiss()
                    }
                    .foregroundStyle(Tema.vurgu)
                }
            }
            .onAppear {
                isaretler = HayizServisi.yukleIsaretler(context: context)
            }
        }
    }
}
