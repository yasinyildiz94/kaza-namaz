import Foundation
import SwiftUI

enum GunTuru: String, CaseIterable, Identifiable, Codable {
    case hayiz
    case temiz
    case nifas

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .hayiz: "Hayız"
        case .temiz: "Temiz"
        case .nifas: "Nifas"
        }
    }

    var renk: Color {
        switch self {
        case .hayiz: Tema.hayiz
        case .temiz: Tema.temiz
        case .nifas: Tema.nifas
        }
    }

    /// Kaza borcundan düşülen gün türleri
    var borctanDusulur: Bool {
        switch self {
        case .hayiz, .nifas: true
        case .temiz: false
        }
    }
}
