import Foundation

enum Cinsiyet: String, CaseIterable, Identifiable, Codable {
    case erkek
    case kadin

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .erkek: "Erkek"
        case .kadin: "Kadın"
        }
    }

    var aciklama: String {
        switch self {
        case .erkek: "Standart kaza hesabı"
        case .kadin: "Hayız günleri borca dahil edilmez"
        }
    }

    var ikon: String {
        switch self {
        case .erkek: "person.fill"
        case .kadin: "person.fill"
        }
    }
}
