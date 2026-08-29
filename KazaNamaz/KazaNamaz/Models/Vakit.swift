import Foundation
import SwiftUI

enum Vakit: String, CaseIterable, Identifiable, Codable {
    case sabah
    case ogle
    case ikindi
    case aksam
    case yatsi
    case vitir

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .sabah: "Sabah"
        case .ogle: "Öğle"
        case .ikindi: "İkindi"
        case .aksam: "Akşam"
        case .yatsi: "Yatsı"
        case .vitir: "Vitir"
        }
    }

    var rekat: Int {
        switch self {
        case .sabah: 2
        case .ogle, .ikindi, .yatsi: 4
        case .aksam, .vitir: 3
        }
    }

    var aciklama: String {
        "\(rekat) rekât"
    }

    var renk: Color {
        switch self {
        case .sabah: Color(red: 0.45, green: 0.62, blue: 0.72)
        case .ogle: Color(red: 0.55, green: 0.70, blue: 0.48)
        case .ikindi: Color(red: 0.82, green: 0.62, blue: 0.38)
        case .aksam: Color(red: 0.62, green: 0.42, blue: 0.58)
        case .yatsi: Color(red: 0.35, green: 0.42, blue: 0.62)
        case .vitir: Color(red: 0.48, green: 0.55, blue: 0.48)
        }
    }
}
