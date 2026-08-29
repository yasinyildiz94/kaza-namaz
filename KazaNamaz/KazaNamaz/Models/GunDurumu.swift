import Foundation
import SwiftData

@Model
final class GunDurumu {
    /// Günün başlangıcı (saat 00:00)
    var gun: Date
    var turHam: String

    var tur: GunTuru {
        get { GunTuru(rawValue: turHam) ?? .hayiz }
        set { turHam = newValue.rawValue }
    }

    init(gun: Date, tur: GunTuru) {
        self.gun = Calendar.current.startOfDay(for: gun)
        self.turHam = tur.rawValue
    }
}
