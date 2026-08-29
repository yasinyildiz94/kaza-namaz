import SwiftUI
import SwiftData

struct TopluKildimView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \KazaBorcu.vakitHam) private var borclar: [KazaBorcu]

    @State private var tarih = Date()
    @State private var secilenler: Set<Vakit> = []
    @State private var miktar = 1
    @State private var notMetni = ""
    @State private var kaydedildi = false

    private var secilebilirVakitler: [Vakit] {
        Vakit.allCases.filter { vakit in
            (borclar.first { $0.vakit == vakit }?.kalan ?? 0) > 0
        }
    }

    private var toplamDusulecek: Int {
        secilenler.reduce(0) { toplam, vakit in
            guard let borc = borclar.first(where: { $0.vakit == vakit }) else { return toplam }
            return toplam + min(miktar, borc.kalan)
        }
    }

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
            .navigationTitle("Toplu Kıldım")
            .navigationBarTitleDisplayMode(.inline)
            .temaNavigasyon()
            .temaSheet()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                        .foregroundStyle(Tema.vurgu)
                }
            }
            .onAppear {
                if secilenler.isEmpty {
                    secilenler = Set(secilebilirVakitler)
                }
            }
            .sensoryFeedback(.success, trigger: kaydedildi)
        }
    }

    private var baslik: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bugün kıldıklarım")
                .font(Tema.altBaslikFont)
                .foregroundStyle(Tema.metin)
            Text("Gün sonunda kıldığın vakitleri seç; varsayılan 1'er düşülür.")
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
                if !secilebilirVakitler.isEmpty {
                    Button(secilenler.count == secilebilirVakitler.count ? "Temizle" : "Hepsini seç") {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            if secilenler.count == secilebilirVakitler.count {
                                secilenler.removeAll()
                            } else {
                                secilenler = Set(secilebilirVakitler)
                            }
                        }
                    }
                    .font(Tema.etiketFont)
                    .foregroundStyle(Tema.vurgu)
                }
            }

            if secilebilirVakitler.isEmpty {
                Text("Kılınacak kaza kalmadı.")
                    .font(Tema.govdeFont)
                    .foregroundStyle(Tema.metinIkincil)
            } else {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                    spacing: 10
                ) {
                    ForEach(Vakit.allCases) { vakit in
                        let borc = borclar.first { $0.vakit == vakit }
                        let kalan = borc?.kalan ?? 0
                        VakitSecimChip(
                            vakit: vakit,
                            secili: secilenler.contains(vakit),
                            altMetin: kalan > 0 ? "kalan \(kalan.formatted())" : "borç yok",
                            devreDisi: kalan == 0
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
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(Tema.basari)
            VStack(alignment: .leading, spacing: 4) {
                Text("Toplam düşülecek")
                    .font(Tema.etiketFont)
                    .foregroundStyle(Tema.metinIkincil)
                Text("\(toplamDusulecek) kaza · \(secilenler.count) vakit")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(Tema.metin)
                    .contentTransition(.numericText())
            }
            Spacer()
        }
        .temaKart(padding: Tema.Bosluk.lg)
        .background {
            RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                .fill(Tema.vurgu.opacity(0.08))
        }
    }

    private var notAlani: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            TemaBolumBasligi(baslik: "Not (isteğe bağlı)")
            TemaMetinAlani(placeholder: "Örn. akşam 3 sabah kaza kıldım", metin: $notMetni, cokSatir: true)
        }
    }

    private var altBar: some View {
        VStack(spacing: 0) {
            Divider().overlay(Tema.girisCerceve)
            TemaAnaButon(
                baslik: ctaMetni,
                renk: Tema.vurgu,
                devreDisi: secilenler.isEmpty || toplamDusulecek == 0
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
        if secilenler.count == secilebilirVakitler.count && !secilebilirVakitler.isEmpty {
            return "Hepsini kıldım (−\(toplamDusulecek))"
        }
        return "Seçilenleri kıldım (−\(toplamDusulecek))"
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
        let aciklama = "Toplu kılındı · \(tarihEtiketi)"

        for vakit in sirali {
            guard let borc = borclar.first(where: { $0.vakit == vakit }) else { continue }
            BorcServisi.eksilt(borc: borc, miktar: miktar, context: context, aciklama: aciklama)
        }

        let temizNot = notMetni.trimmingCharacters(in: .whitespacesAndNewlines)
        if !temizNot.isEmpty || !sirali.isEmpty {
            let baslik = "Toplu kılındı · \(tarihEtiketi)"
            let icerik = temizNot.isEmpty
                ? "\(sirali.map(\.baslik).joined(separator: ", ")) — her birinden −\(miktar)"
                : temizNot
            context.insert(NotKaydi(baslik: baslik, icerik: icerik))
        }

        kaydedildi.toggle()
        dismiss()
    }
}
