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
                        .foregroundStyle(Tema.metinIkincil)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Tema.metinSoluk)
            }
            .padding(Tema.Bosluk.md)
            .background(Tema.yuzey, in: RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                    .strokeBorder(renk.opacity(0.25), lineWidth: 1)
            }
            .shadow(color: renk.opacity(0.06), radius: 8, y: 3)
        }
        .buttonStyle(.plain)
    }
}
