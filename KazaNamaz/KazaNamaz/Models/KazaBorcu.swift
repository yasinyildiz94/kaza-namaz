import Foundation
import SwiftData

@Model
final class KazaBorcu {
    var vakitHam: String
    var kalan: Int
    var baslangic: Int
    var guncellemeTarihi: Date

    var vakit: Vakit {
        get { Vakit(rawValue: vakitHam) ?? .sabah }
        set { vakitHam = newValue.rawValue }
    }

    init(vakit: Vakit, kalan: Int, baslangic: Int? = nil) {
        self.vakitHam = vakit.rawValue
        self.kalan = max(0, kalan)
        self.baslangic = max(0, baslangic ?? kalan)
        self.guncellemeTarihi = .now
    }
}
