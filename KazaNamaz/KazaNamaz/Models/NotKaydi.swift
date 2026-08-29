import Foundation
import SwiftData

@Model
final class NotKaydi {
    var id: UUID
    var baslik: String
    var icerik: String
    var tarih: Date
    var vakitHam: String?

    var vakit: Vakit? {
        get {
            guard let vakitHam else { return nil }
            return Vakit(rawValue: vakitHam)
        }
        set { vakitHam = newValue?.rawValue }
    }

    init(baslik: String, icerik: String, vakit: Vakit? = nil, tarih: Date = .now) {
        self.id = UUID()
        self.baslik = baslik
        self.icerik = icerik
        self.tarih = tarih
        self.vakitHam = vakit?.rawValue
    }
}
