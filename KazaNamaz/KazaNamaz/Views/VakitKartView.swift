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
                        .foregroundStyle(Tema.soluk)
                }

                Text(borc.kalan.formatted())
                    .font(.system(size: 32, weight: .semibold, design: .rounded))
                    .foregroundStyle(borc.vakit.renk)
                    .contentTransition(.numericText())

                Text(borc.vakit.aciklama)
                    .font(.caption)
                    .foregroundStyle(Tema.soluk)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
            .background(Tema.kart, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: borc.vakit.renk.opacity(0.12), radius: 12, y: 6)
        }
        .buttonStyle(.plain)
    }
}
