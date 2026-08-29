import Foundation
import SwiftData

@MainActor
enum HayizServisi {
    private static var takvim: Calendar {
        var c = Calendar.current
        c.locale = Locale(identifier: "tr_TR")
        return c
    }

    static func gunBaslangici(_ date: Date) -> Date {
        takvim.startOfDay(for: date)
    }

    /// Borç dönemi: bitiş bugün, başlangıç geriye grossGun
    static func borcDonemi(grossGun: Int, bitis: Date = .now) -> (baslangic: Date, bitis: Date) {
        let son = gunBaslangici(bitis)
        let baslangic = takvim.date(byAdding: .day, value: -max(0, grossGun - 1), to: son) ?? son
        return (baslangic, son)
    }

    static func donemdekiGunler(baslangic: Date, bitis: Date) -> [Date] {
        var gunler: [Date] = []
        var current = gunBaslangici(baslangic)
        let son = gunBaslangici(bitis)
        while current <= son {
            gunler.append(current)
            guard let next = takvim.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        return gunler
    }

    /// İşaretli hayız/nifas günlerini say (sadece dönem içinde)
    static func dusulecekGunSayisi(
        isaretler: [Date: GunTuru],
        baslangic: Date,
        bitis: Date
    ) -> Int {
        let donem = Set(donemdekiGunler(baslangic: baslangic, bitis: bitis))
        return isaretler.reduce(0) { sayac, pair in
            let (gun, tur) = pair
            guard donem.contains(gunBaslangici(gun)), tur.borctanDusulur else { return sayac }
            return sayac + 1
        }
    }

    /// Ayda `adetGun` gün, her ayın `baslangicGunu`ndan itibaren hayız işaretle
    static func duzenliAdetUygula(
        adetGun: Int,
        baslangicGunu: Int,
        donemBaslangic: Date,
        donemBitis: Date
    ) -> [Date: GunTuru] {
        var sonuc: [Date: GunTuru] = [:]
        let adet = min(max(adetGun, 1), 10)
        let basGun = min(max(baslangicGunu, 1), 28)

        var ay = takvim.date(from: takvim.dateComponents([.year, .month], from: donemBaslangic)) ?? donemBaslangic
        let sonAy = takvim.date(from: takvim.dateComponents([.year, .month], from: donemBitis)) ?? donemBitis

        while ay <= sonAy {
            for offset in 0..<adet {
                var comps = takvim.dateComponents([.year, .month], from: ay)
                comps.day = basGun + offset
                if let gun = takvim.date(from: comps) {
                    let normalized = gunBaslangici(gun)
                    if normalized >= gunBaslangici(donemBaslangic), normalized <= gunBaslangici(donemBitis) {
                        sonuc[normalized] = .hayiz
                    }
                }
            }
            ay = takvim.date(byAdding: .month, value: 1, to: ay) ?? ay
            if ay > sonAy { break }
        }
        return sonuc
    }

    static func netBorcGunu(brutGun: Int, dusulecek: Int) -> Int {
        max(0, brutGun - dusulecek)
    }

    static func kaydetIsaretler(_ isaretler: [Date: GunTuru], context: ModelContext) {
        if let mevcut = try? context.fetch(FetchDescriptor<GunDurumu>()) {
            for kayit in mevcut { context.delete(kayit) }
        }
        for (gun, tur) in isaretler where tur.borctanDusulur {
            context.insert(GunDurumu(gun: gun, tur: tur))
        }
        try? context.save()
    }

    static func yukleIsaretler(context: ModelContext) -> [Date: GunTuru] {
        guard let kayitlar = try? context.fetch(FetchDescriptor<GunDurumu>()) else { return [:] }
        var map: [Date: GunTuru] = [:]
        for k in kayitlar {
            map[gunBaslangici(k.gun)] = k.tur
        }
        return map
    }

    static func temizle(context: ModelContext) {
        if let kayitlar = try? context.fetch(FetchDescriptor<GunDurumu>()) {
            for k in kayitlar { context.delete(k) }
        }
        try? context.save()
    }
}
