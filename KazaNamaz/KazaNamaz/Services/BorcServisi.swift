import Foundation
import SwiftData

@MainActor
enum BorcServisi {
    static func baslangicBorclariniOlustur(context: ModelContext, gunSayisi: Int) {
        for vakit in Vakit.allCases {
            let borc = KazaBorcu(vakit: vakit, kalan: gunSayisi, baslangic: gunSayisi)
            context.insert(borc)
        }
    }

    static func eksilt(
        borc: KazaBorcu,
        miktar: Int,
        context: ModelContext,
        aciklama: String = "Kılındı"
    ) {
        let dusulecek = min(miktar, borc.kalan)
        guard dusulecek > 0 else { return }
        borc.kalan -= dusulecek
        borc.guncellemeTarihi = .now
        context.insert(IslemKaydi(vakit: borc.vakit, miktar: -dusulecek, aciklama: aciklama))
    }

    static func ekle(
        borc: KazaBorcu,
        miktar: Int,
        context: ModelContext,
        aciklama: String = "Yeni kaza"
    ) {
        guard miktar > 0 else { return }
        borc.kalan += miktar
        borc.baslangic += miktar
        borc.guncellemeTarihi = .now
        context.insert(IslemKaydi(vakit: borc.vakit, miktar: miktar, aciklama: aciklama))
    }

    static func toplamKalan(_ borclar: [KazaBorcu]) -> Int {
        borclar.reduce(0) { $0 + $1.kalan }
    }

    static func toplamBaslangic(_ borclar: [KazaBorcu]) -> Int {
        borclar.reduce(0) { $0 + $1.baslangic }
    }

    static func ilerleme(_ borclar: [KazaBorcu]) -> Double {
        let baslangic = Double(toplamBaslangic(borclar))
        guard baslangic > 0 else { return 0 }
        let kalan = Double(toplamKalan(borclar))
        return (baslangic - kalan) / baslangic
    }

    /// Yanlış başlangıç girişi için defteri temizler; kurulum ekranına dönülür.
    static func defteriSifirla(context: ModelContext, notlariDaSil: Bool = true) {
        if let borclar = try? context.fetch(FetchDescriptor<KazaBorcu>()) {
            for borc in borclar { context.delete(borc) }
        }
        if let islemler = try? context.fetch(FetchDescriptor<IslemKaydi>()) {
            for islem in islemler { context.delete(islem) }
        }
        if notlariDaSil, let notlar = try? context.fetch(FetchDescriptor<NotKaydi>()) {
            for not in notlar { context.delete(not) }
        }
        HayizServisi.temizle(context: context)
        try? context.save()
    }
}
