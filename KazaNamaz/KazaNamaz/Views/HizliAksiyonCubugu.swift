import SwiftUI

struct HizliAksiyonCubugu: View {
    let baslik: String
    let altBaslik: String
    let ikon: String
    let renk: Color
    let aksiyon: () -> Void

    var body: some View {
        Button(action: aksiyon) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(renk.opacity(0.16))
                        .frame(width: 46, height: 46)
                    Image(systemName: ikon)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(renk)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(baslik)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(Tema.metin)
                    Text(altBaslik)
                        .font(.caption)
                        .foregroundStyle(Tema.soluk)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Tema.soluk)
            }
            .padding(16)
            .background(Tema.kart, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(renk.opacity(0.18), lineWidth: 1)
            }
            .shadow(color: renk.opacity(0.08), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
    }
}
