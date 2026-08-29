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
                        VStack(alignment: .leading, spacing: 22) {
                            baslik
                            tarihKarti
                            vakitSecimi
                            miktarKarti
                            ozetKarti
                            notAlani
                        }
                        .padding(20)
                        .padding(.bottom, 120)
                    }

                    altBar
                }
            }
            .navigationTitle("Hepsini Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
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
            Text("Seçtiğin vakitlere varsayılan 1’er eklenir. İstersen miktarı artır.")
                .font(Tema.govdeFont)
                .foregroundStyle(Tema.soluk)
        }
    }

    private var tarihKarti: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tarih")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Tema.soluk)

            DatePicker(
                "Tarih",
                selection: $tarih,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            .tint(Tema.vurgu)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.kart, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var vakitSecimi: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Vakitler")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Tema.soluk)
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
                .font(.subheadline.weight(.semibold))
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
        .padding(18)
        .background(Tema.kart, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var miktarKarti: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Her vakit için miktar")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Tema.soluk)

            HStack(spacing: 16) {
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
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Tema.soluk)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Tema.zeminAlt, in: Capsule())
            }
        }
        .padding(18)
        .background(Tema.kart, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var ozetKarti: some View {
        HStack(spacing: 14) {
            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(Tema.gül)

            VStack(alignment: .leading, spacing: 4) {
                Text("Toplam eklenecek")
                    .font(.subheadline)
                    .foregroundStyle(Tema.soluk)
                Text("\(toplamEklenecek) kaza · \(secilenler.count) vakit")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(Tema.metin)
                    .contentTransition(.numericText())
            }
            Spacer()
        }
        .padding(18)
        .background(
            Tema.gül.opacity(0.10),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Tema.gül.opacity(0.22), lineWidth: 1)
        }
    }

    private var notAlani: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Not (isteğe bağlı)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Tema.soluk)
            TextField("Örn. yolculuk nedeniyle", text: $notMetni, axis: .vertical)
                .lineLimit(2...4)
                .padding(14)
                .background(Tema.kart, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var altBar: some View {
        VStack(spacing: 0) {
            Divider().opacity(0.3)
            Button {
                kaydet()
            } label: {
                Text(ctaMetni)
                    .font(.system(.headline, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(Tema.gül)
            .disabled(secilenler.isEmpty)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 20)
            .background(.ultraThinMaterial)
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
                .foregroundStyle(etkin ? Tema.metin : Tema.soluk.opacity(0.4))
                .frame(width: 44, height: 44)
                .background(Tema.zeminAlt, in: Circle())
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

private struct VakitSecimChip: View {
    let vakit: Vakit
    let secili: Bool
    let aksiyon: () -> Void

    var body: some View {
        Button(action: aksiyon) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(secili ? vakit.renk : vakit.renk.opacity(0.2))
                        .frame(width: 28, height: 28)
                    if secili {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(vakit.baslik)
                        .font(.system(.subheadline, design: .serif).weight(.semibold))
                        .foregroundStyle(Tema.metin)
                    Text(vakit.aciklama)
                        .font(.caption2)
                        .foregroundStyle(Tema.soluk)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(
                (secili ? vakit.renk.opacity(0.12) : Color.white.opacity(0.55)),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(secili ? vakit.renk.opacity(0.45) : Color.clear, lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(vakit.baslik)\(secili ? ", seçili" : "")")
    }
}
