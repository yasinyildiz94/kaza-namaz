import SwiftUI
import SwiftData

struct TopluEkleView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \KazaBorcu.vakitHam) private var borclar: [KazaBorcu]

    @State private var tarih = Date()
    @State private var secilenler: Set<Vakit> = Set(Vakit.allCases)
    @State private var miktar = 1
    @State private var notMetni = ""
    @State private var kaydedildi = false

    private var toplamEklenecek: Int { secilenler.count * miktar }

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Tema.Bosluk.lg) {
                            baslik
                            tarihKarti
                            vakitSecimi
                            miktarKarti
                            ozetKarti
                            notAlani
                        }
                        .padding(Tema.Bosluk.lg)
                        .padding(.bottom, 120)
                    }

                    altBar
                }
            }
            .navigationTitle("Hepsini Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .temaNavigasyon()
            .temaSheet()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                        .foregroundStyle(Tema.vurgu)
                }
            }
            .sensoryFeedback(.success, trigger: kaydedildi)
        }
    }

    private var baslik: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bugün kazaya kalanlar")
                .font(Tema.altBaslikFont)
                .foregroundStyle(Tema.metin)
            Text("Seçtiğin vakitlere varsayılan 1'er eklenir. İstersen miktarı artır.")
                .font(Tema.govdeFont)
                .foregroundStyle(Tema.metinIkincil)
        }
    }

    private var tarihKarti: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            TemaBolumBasligi(baslik: "Tarih")
            HStack {
                Image(systemName: "calendar")
                    .foregroundStyle(Tema.vurgu)
                DatePicker(
                    "Tarih",
                    selection: $tarih,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.compact)
                .labelsHidden()
                .tint(Tema.vurgu)
                .environment(\.colorScheme, .light)
                Spacer(minLength: 0)
            }
            .padding(Tema.Bosluk.md)
            .background(Tema.girisArkaPlan, in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous)
                    .strokeBorder(Tema.girisCerceve, lineWidth: 1)
            }
        }
        .temaKart(padding: Tema.Bosluk.lg)
    }

    private var vakitSecimi: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            HStack {
                TemaBolumBasligi(baslik: "Vakitler")
                Spacer()
                Button(secilenler.count == Vakit.allCases.count ? "Temizle" : "Hepsini seç") {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        if secilenler.count == Vakit.allCases.count {
                            secilenler.removeAll()
                        } else {
                            secilenler = Set(Vakit.allCases)
                        }
                    }
                }
                .font(Tema.etiketFont)
                .foregroundStyle(Tema.vurgu)
            }

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                spacing: 10
            ) {
                ForEach(Vakit.allCases) { vakit in
                    VakitSecimChip(
                        vakit: vakit,
                        secili: secilenler.contains(vakit)
                    ) {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            if secilenler.contains(vakit) {
                                secilenler.remove(vakit)
                            } else {
                                secilenler.insert(vakit)
                            }
                        }
                    }
                }
            }
        }
        .temaKart(padding: Tema.Bosluk.lg)
    }

    private var miktarKarti: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            TemaBolumBasligi(baslik: "Her vakit için miktar")
            HStack(spacing: Tema.Bosluk.md) {
                miktarButon(sistemAdi: "minus", etkin: miktar > 1) {
                    miktar = max(1, miktar - 1)
                }
                Text("\(miktar)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(Tema.metin)
                    .frame(minWidth: 56)
                    .contentTransition(.numericText())
                miktarButon(sistemAdi: "plus", etkin: miktar < 30) {
                    miktar = min(30, miktar + 1)
                }
                Spacer()
                Text(miktar == 1 ? "varsayılan" : "özel")
                    .font(Tema.dipnotFont.weight(.medium))
                    .foregroundStyle(Tema.metinIkincil)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Tema.girisArkaPlan, in: Capsule())
                    .overlay(Capsule().strokeBorder(Tema.girisCerceve, lineWidth: 1))
            }
        }
        .temaKart(padding: Tema.Bosluk.lg)
    }

    private var ozetKarti: some View {
        HStack(spacing: 14) {
            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(Tema.gul)
            VStack(alignment: .leading, spacing: 4) {
                Text("Toplam eklenecek")
                    .font(Tema.etiketFont)
                    .foregroundStyle(Tema.metinIkincil)
                Text("\(toplamEklenecek) kaza · \(secilenler.count) vakit")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(Tema.metin)
                    .contentTransition(.numericText())
            }
            Spacer()
        }
        .temaKart(padding: Tema.Bosluk.lg)
        .background {
            RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                .fill(Tema.gul.opacity(0.08))
        }
    }

    private var notAlani: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            TemaBolumBasligi(baslik: "Not (isteğe bağlı)")
            TemaMetinAlani(placeholder: "Örn. yolculuk nedeniyle", metin: $notMetni, cokSatir: true)
        }
    }

    private var altBar: some View {
        VStack(spacing: 0) {
            Divider().overlay(Tema.girisCerceve)
            TemaAnaButon(
                baslik: ctaMetni,
                renk: Tema.gul,
                devreDisi: secilenler.isEmpty
            ) {
                kaydet()
            }
            .padding(.horizontal, Tema.Bosluk.lg)
            .padding(.top, Tema.Bosluk.sm)
            .padding(.bottom, Tema.Bosluk.lg)
            .background(Tema.yuzey)
        }
    }

    private var ctaMetni: String {
        if secilenler.isEmpty {
            return "En az bir vakit seç"
        }
        if secilenler.count == Vakit.allCases.count {
            return "Hepsini ekle (+\(toplamEklenecek))"
        }
        return "Seçilenleri ekle (+\(toplamEklenecek))"
    }

    private func miktarButon(sistemAdi: String, etkin: Bool, aksiyon: @escaping () -> Void) -> some View {
        Button(action: aksiyon) {
            Image(systemName: sistemAdi)
                .font(.body.weight(.bold))
                .foregroundStyle(etkin ? Tema.metin : Tema.metinSoluk)
                .frame(width: 44, height: 44)
                .background(Tema.yuzey, in: Circle())
                .overlay(Circle().strokeBorder(Tema.girisCerceve, lineWidth: 1))
        }
        .disabled(!etkin)
        .buttonStyle(.plain)
    }

    private func kaydet() {
        let sirali = Vakit.allCases.filter { secilenler.contains($0) }
        let tarihEtiketi = tarih.formatted(date: .abbreviated, time: .omitted)
        let aciklama = "Toplu ekleme · \(tarihEtiketi)"

        for vakit in sirali {
            guard let borc = borclar.first(where: { $0.vakit == vakit }) else { continue }
            BorcServisi.ekle(borc: borc, miktar: miktar, context: context, aciklama: aciklama)
        }

        let temizNot = notMetni.trimmingCharacters(in: .whitespacesAndNewlines)
        if !temizNot.isEmpty || !sirali.isEmpty {
            let baslik = "Toplu kaza · \(tarihEtiketi)"
            let icerik = temizNot.isEmpty
                ? "\(sirali.map(\.baslik).joined(separator: ", ")) — her birine +\(miktar)"
                : temizNot
            context.insert(NotKaydi(baslik: baslik, icerik: icerik))
        }

        kaydedildi.toggle()
        dismiss()
    }
}
