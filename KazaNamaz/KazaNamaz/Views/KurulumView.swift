import SwiftUI
import SwiftData

private enum KurulumAdim: Int, CaseIterable {
    case cinsiyet
    case borc
    case hayizTakvim

    var baslik: String {
        switch self {
        case .cinsiyet: "Senin için"
        case .borc: "Borç süresi"
        case .hayizTakvim: "Hayız takvimi"
        }
    }
}

struct KurulumView: View {
    @Environment(\.modelContext) private var context
    @Binding var kurulumTamam: Bool
    @AppStorage("cinsiyet") private var cinsiyetHam = ""

    @State private var adim: KurulumAdim = .cinsiyet
    @State private var secilenCinsiyet: Cinsiyet?
    @State private var yil = 10
    @State private var manuelGun = ""
    @State private var manuelMod = false
    @State private var isaretler: [Date: GunTuru] = [:]
    @State private var animasyon = false

    private var brutGun: Int {
        if manuelMod { return max(0, Int(manuelGun) ?? 0) }
        return yil * 365
    }

    private var donem: (baslangic: Date, bitis: Date) {
        HayizServisi.borcDonemi(grossGun: brutGun)
    }

    private var dusulecekGun: Int {
        guard secilenCinsiyet == .kadin else { return 0 }
        return HayizServisi.dusulecekGunSayisi(
            isaretler: isaretler,
            baslangic: donem.baslangic,
            bitis: donem.bitis
        )
    }

    private var netGun: Int {
        HayizServisi.netBorcGunu(brutGun: brutGun, dusulecek: dusulecekGun)
    }

    var body: some View {
        ZStack {
            ArkaPlanGradient()

            ScrollView {
                VStack(alignment: .leading, spacing: Tema.Bosluk.xl) {
                    ustBaslik
                    adimGostergesi

                    switch adim {
                    case .cinsiyet:
                        cinsiyetAdimi
                    case .borc:
                        borcAdimi
                    case .hayizTakvim:
                        hayizAdimi
                    }

                    altButonlar
                }
                .padding(Tema.Bosluk.xl)
            }
        }
        .temaNavigasyon()
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) { animasyon = true }
        }
    }

    private var ustBaslik: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Kaza Namazı Defteri")
                .font(Tema.baslikFont)
                .foregroundStyle(Tema.metin)
            Text("Adım \(adim.rawValue + 1)/\(toplamAdim): \(adim.baslik)")
                .font(Tema.etiketFont)
                .foregroundStyle(Tema.vurgu)
        }
        .opacity(animasyon ? 1 : 0)
    }

    private var toplamAdim: Int {
        secilenCinsiyet == .kadin ? 3 : 2
    }

    private var adimGostergesi: some View {
        HStack(spacing: 8) {
            ForEach(0..<toplamAdim, id: \.self) { i in
                Capsule()
                    .fill(i <= adim.rawValue ? Tema.vurgu : Tema.girisCerceve)
                    .frame(height: 4)
            }
        }
    }

    private var cinsiyetAdimi: some View {
        VStack(spacing: Tema.Bosluk.md) {
            Text("Hesaplama cinsiyetine göre değişir.")
                .font(Tema.govdeFont)
                .foregroundStyle(Tema.metinIkincil)

            ForEach(Cinsiyet.allCases) { c in
                Button {
                    secilenCinsiyet = c
                } label: {
                    HStack(spacing: Tema.Bosluk.md) {
                        Image(systemName: c.ikon)
                            .font(.title2)
                            .foregroundStyle(secilenCinsiyet == c ? Tema.vurgu : Tema.metinIkincil)
                            .frame(width: 44)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(c.baslik)
                                .font(Tema.altBaslikFont)
                                .foregroundStyle(Tema.metin)
                            Text(c.aciklama)
                                .font(Tema.dipnotFont)
                                .foregroundStyle(Tema.metinIkincil)
                        }
                        Spacer()
                        if secilenCinsiyet == c {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Tema.vurgu)
                        }
                    }
                    .padding(Tema.Bosluk.md)
                    .background(
                        secilenCinsiyet == c ? Tema.vurgu.opacity(0.08) : Tema.yuzey,
                        in: RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                            .strokeBorder(secilenCinsiyet == c ? Tema.vurgu : Tema.girisCerceve, lineWidth: 1.5)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var borcAdimi: some View {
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

            if secilenCinsiyet == .kadin {
                Text("Sonraki adımda hayız günlerini takvimde işaretleyeceksin; bunlar borçtan düşülecek.")
                    .font(Tema.dipnotFont)
                    .foregroundStyle(Tema.metinIkincil)
            } else {
                Text("Her vakit için \(brutGun.formatted()) adet kaza kaydedilecek.")
                    .font(Tema.dipnotFont)
                    .foregroundStyle(Tema.metinIkincil)
            }
        }
        .temaKart()
    }

    private var hayizAdimi: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.lg) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Brüt: \(brutGun.formatted()) gün · Düşülecek: \(dusulecekGun.formatted()) gün")
                    .font(Tema.govdeFont.weight(.medium))
                    .foregroundStyle(Tema.metin)
                Text("Net borç: \(netGun.formatted()) gün × 6 vakit")
                    .font(Tema.dipnotFont)
                    .foregroundStyle(Tema.vurgu)
            }
            .temaKart(padding: Tema.Bosluk.md)

            HayizTakvimView(
                isaretler: $isaretler,
                donemBaslangic: donem.baslangic,
                donemBitis: donem.bitis
            )

            Text("Bu hesap bilgilendirme amaçlıdır. Özel durumlar için güvendiğiniz bir alime danışın.")
                .font(.caption)
                .foregroundStyle(Tema.metinSoluk)
        }
    }

    private var altButonlar: some View {
        HStack(spacing: Tema.Bosluk.sm) {
            if adim != .cinsiyet {
                Button("Geri") { geri() }
                    .font(Tema.etiketFont)
                    .foregroundStyle(Tema.metinIkincil)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Tema.Bosluk.md)
            }

            TemaAnaButon(
                baslik: adim == .hayizTakvim || (adim == .borc && secilenCinsiyet == .erkek)
                    ? "Defteri Başlat"
                    : "Devam",
                devreDisi: !ilerleyebilir
            ) {
                ileri()
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var ilerleyebilir: Bool {
        switch adim {
        case .cinsiyet:
            return secilenCinsiyet != nil
        case .borc:
            return brutGun > 0
        case .hayizTakvim:
            return netGun > 0
        }
    }

    private func geri() {
        switch adim {
        case .borc: adim = .cinsiyet
        case .hayizTakvim: adim = .borc
        default: break
        }
    }

    private func ileri() {
        switch adim {
        case .cinsiyet:
            adim = .borc
        case .borc:
            if secilenCinsiyet == .kadin {
                if isaretler.isEmpty {
                    isaretler = HayizServisi.duzenliAdetUygula(
                        adetGun: 7,
                        baslangicGunu: 1,
                        donemBaslangic: donem.baslangic,
                        donemBitis: donem.bitis
                    )
                }
                adim = .hayizTakvim
            } else {
                tamamla()
            }
        case .hayizTakvim:
            tamamla()
        }
    }

    private func tamamla() {
        guard netGun > 0, let cinsiyet = secilenCinsiyet else { return }
        cinsiyetHam = cinsiyet.rawValue
        if cinsiyet == .kadin {
            HayizServisi.kaydetIsaretler(isaretler, context: context)
        }
        BorcServisi.baslangicBorclariniOlustur(context: context, gunSayisi: netGun)
        kurulumTamam = true
    }
}
