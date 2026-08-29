import SwiftUI

struct VakitKartView: View {
    let borc: KazaBorcu
    let aksiyon: () -> Void

    var body: some View {
        Button(action: aksiyon) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Circle()
                        .fill(borc.vakit.renk.gradient)
                        .frame(width: 10, height: 10)
                    Text(borc.vakit.baslik)
                        .font(.system(.headline, design: .serif))
                        .foregroundStyle(Tema.metin)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Tema.metinIkincil)
                }

                Text(borc.kalan.formatted())
                    .font(.system(size: 32, weight: .semibold, design: .rounded))
                    .foregroundStyle(borc.vakit.renk)
                    .contentTransition(.numericText())

                Text(borc.vakit.aciklama)
                    .font(.caption)
                    .foregroundStyle(Tema.metinIkincil)
            }
            .padding(Tema.Bosluk.md)
            .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
            .background(Tema.yuzey, in: RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                    .strokeBorder(Tema.girisCerceve.opacity(0.6), lineWidth: 1)
            }
            .shadow(color: borc.vakit.renk.opacity(0.10), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}
