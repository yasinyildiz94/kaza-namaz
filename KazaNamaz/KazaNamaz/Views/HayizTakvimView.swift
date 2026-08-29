import SwiftUI

struct HayizTakvimView: View {
    @Binding var isaretler: [Date: GunTuru]
    let donemBaslangic: Date
    let donemBitis: Date

    @State private var gorunenAy: Date
    @State private var secimModu: GunTuru = .hayiz
    @State private var aralikBaslangic: Date?
    @State private var adetGun = 7
    @State private var adetBaslangicGunu = 1

    private var takvim: Calendar {
        var c = Calendar.current
        c.locale = Locale(identifier: "tr_TR")
        return c
    }

    init(
        isaretler: Binding<[Date: GunTuru]>,
        donemBaslangic: Date,
        donemBitis: Date
    ) {
        self._isaretler = isaretler
        self.donemBaslangic = donemBaslangic
        self.donemBitis = donemBitis
        _gorunenAy = State(initialValue: donemBitis)
    }

    private var hayizSayisi: Int {
        HayizServisi.dusulecekGunSayisi(
            isaretler: isaretler,
            baslangic: donemBaslangic,
            bitis: donemBitis
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.md) {
            aciklama
            hizliDuzen
            modSecici
            ayBasligi
            gunIzgarasi
            ozet
        }
    }

    private var aciklama: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Hayız günlerini kırmızı, temiz günleri mavi ile işaretle.")
                .font(Tema.govdeFont)
                .foregroundStyle(Tema.metinIkincil)
            Text("Hayız ve nifas günlerinde namaz kaza borcuna dahil edilmez.")
                .font(Tema.dipnotFont)
                .foregroundStyle(Tema.metinSoluk)
        }
    }

    private var hizliDuzen: some View {
        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
            TemaBolumBasligi(baslik: "Düzenli adet (âdet)", alt: "Her ay aynı düzeni otomatik uygular")
            TemaStepperSatiri(etiket: "Adet süresi: \(adetGun) gün", deger: $adetGun, aralik: 3...10)
            TemaStepperSatiri(etiket: "Ayın \(adetBaslangicGunu). gününden başla", deger: $adetBaslangicGunu, aralik: 1...28)
            Button {
                withAnimation {
                    isaretler = HayizServisi.duzenliAdetUygula(
                        adetGun: adetGun,
                        baslangicGunu: adetBaslangicGunu,
                        donemBaslangic: donemBaslangic,
                        donemBitis: donemBitis
                    )
                }
            } label: {
                Label("Düzenimi uygula", systemImage: "calendar.badge.clock")
                    .font(Tema.etiketFont)
                    .foregroundStyle(Tema.vurgu)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Tema.Bosluk.sm)
                    .background(Tema.vurgu.opacity(0.1), in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .temaKart(padding: Tema.Bosluk.md)
    }

    private var modSecici: some View {
        HStack(spacing: Tema.Bosluk.sm) {
            ForEach([GunTuru.hayiz, .temiz, .nifas]) { tur in
                Button {
                    secimModu = tur
                    aralikBaslangic = nil
                } label: {
                    HStack(spacing: 6) {
                        Circle().fill(tur.renk).frame(width: 10, height: 10)
                        Text(tur.baslik)
                            .font(.caption.weight(.semibold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        secimModu == tur ? tur.renk.opacity(0.15) : Tema.girisArkaPlan,
                        in: Capsule()
                    )
                    .overlay {
                        Capsule().strokeBorder(secimModu == tur ? tur.renk : Tema.girisCerceve, lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
                .foregroundStyle(Tema.metin)
            }
        }
    }

    private var ayBasligi: some View {
        HStack {
            Button {
                gorunenAy = takvim.date(byAdding: .month, value: -1, to: gorunenAy) ?? gorunenAy
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(Tema.metin)
            }
            Spacer()
            Text(gorunenAy.formatted(.dateTime.month(.wide).year()))
                .font(Tema.altBaslikFont)
                .foregroundStyle(Tema.metin)
            Spacer()
            Button {
                gorunenAy = takvim.date(byAdding: .month, value: 1, to: gorunenAy) ?? gorunenAy
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundStyle(Tema.metin)
            }
        }
        .padding(.horizontal, 4)
    }

    private var gunIzgarasi: some View {
        let gunler = ayGunleri(for: gorunenAy)
        return VStack(spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"], id: \.self) { gun in
                    Text(gun)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Tema.metinSoluk)
                }
                ForEach(gunler, id: \.self) { gun in
                    if let gun {
                        gunHucre(gun)
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .padding(Tema.Bosluk.md)
        .background(Tema.yuzey, in: RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                .strokeBorder(Tema.girisCerceve, lineWidth: 1)
        }
    }

    private func gunHucre(_ gun: Date) -> some View {
        let normalized = HayizServisi.gunBaslangici(gun)
        let donemde = normalized >= HayizServisi.gunBaslangici(donemBaslangic)
            && normalized <= HayizServisi.gunBaslangici(donemBitis)
        let tur = isaretler[normalized]
        let arkaPlan: Color = {
            guard donemde else { return Tema.girisArkaPlan.opacity(0.4) }
            if let tur { return tur.renk.opacity(0.35) }
            return Tema.yuzeyIkincil
        }()
        let seciliAralik = aralikBaslangic.map { HayizServisi.gunBaslangici($0) == normalized } ?? false

        return Button {
            guard donemde else { return }
            gunTikla(normalized)
        } label: {
            Text("\(takvim.component(.day, from: gun))")
                .font(.system(.body, design: .rounded).weight(tur != nil ? .bold : .regular))
                .foregroundStyle(donemde ? Tema.metin : Tema.metinSoluk)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(arkaPlan, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    if seciliAralik {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(Tema.vurgu, lineWidth: 2)
                    }
                }
        }
        .buttonStyle(.plain)
        .disabled(!donemde)
    }

    private func gunTikla(_ gun: Date) {
        if let baslangic = aralikBaslangic {
            let bas = min(HayizServisi.gunBaslangici(baslangic), gun)
            let bit = max(HayizServisi.gunBaslangici(baslangic), gun)
            var current = bas
            while current <= bit {
                isaretler[current] = secimModu
                guard let next = takvim.date(byAdding: .day, value: 1, to: current) else { break }
                current = next
            }
            aralikBaslangic = nil
        } else {
            aralikBaslangic = gun
            isaretler[gun] = secimModu
        }
    }

    private func ayGunleri(for ay: Date) -> [Date?] {
        guard let aralik = takvim.range(of: .day, in: .month, for: ay),
              let ayBasi = takvim.date(from: takvim.dateComponents([.year, .month], from: ay))
        else { return [] }

        let ilkHaftaGunu = takvim.component(.weekday, from: ayBasi)
        // Pazartesi=1 ... Pazar=7 (TR locale)
        let bosluk = (ilkHaftaGunu + 5) % 7

        var sonuc: [Date?] = Array(repeating: nil, count: bosluk)
        for gun in aralik {
            var comps = takvim.dateComponents([.year, .month], from: ay)
            comps.day = gun
            sonuc.append(takvim.date(from: comps))
        }
        return sonuc
    }

    private var ozet: some View {
        HStack(spacing: 16) {
            ozetBadge(renk: Tema.hayiz, baslik: "Hayız", deger: hayizSayisi)
            ozetBadge(
                renk: Tema.temiz,
                baslik: "İşaretli",
                deger: isaretler.count
            )
        }
    }

    private func ozetBadge(renk: Color, baslik: String, deger: Int) -> some View {
        HStack(spacing: 8) {
            Circle().fill(renk).frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text(baslik)
                    .font(.caption)
                    .foregroundStyle(Tema.metinIkincil)
                Text("\(deger) gün")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Tema.metin)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tema.Bosluk.sm)
        .background(renk.opacity(0.08), in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
    }
}
