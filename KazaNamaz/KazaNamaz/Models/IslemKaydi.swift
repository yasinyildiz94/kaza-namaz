import Foundation
import SwiftData

@Model
final class IslemKaydi {
    var id: UUID
    var vakitHam: String
    var miktar: Int
    var tarih: Date
    var aciklama: String

    var vakit: Vakit {
        get { Vakit(rawValue: vakitHam) ?? .sabah }
        set { vakitHam = newValue.rawValue }
    }

    init(vakit: Vakit, miktar: Int, aciklama: String = "", tarih: Date = .now) {
        self.id = UUID()
        self.vakitHam = vakit.rawValue
        self.miktar = miktar
        self.tarih = tarih
        self.aciklama = aciklama
    }
}
