import SwiftUI

// MARK: - Bölüm başlığı

struct TemaBolumBasligi: View {
    let baslik: String
    var alt: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(baslik.uppercased())
                .font(Tema.etiketFont)
                .foregroundStyle(Tema.metinIkincil)
                .tracking(0.6)
            if let alt {
                Text(alt)
                    .font(Tema.dipnotFont)
                    .foregroundStyle(Tema.metinSoluk)
            }
        }
    }
}

// MARK: - Metin alanı

struct TemaMetinAlani: View {
    let placeholder: String
    @Binding var metin: String
    var cokSatir = false
    var klavye: UIKeyboardType = .default

    var body: some View {
        Group {
            if cokSatir {
                TextField(placeholder, text: $metin, axis: .vertical)
                    .lineLimit(3...8)
            } else {
                TextField(placeholder, text: $metin)
            }
        }
        .keyboardType(klavye)
        .temaMetinGiris()
    }
}

// MARK: - Birincil / ikincil buton

struct TemaAnaButon: View {
    let baslik: String
    var renk: Color = Tema.vurgu
    var devreDisi = false
    let aksiyon: () -> Void

    var body: some View {
        Button(action: aksiyon) {
            Text(baslik)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(Tema.metinUzeriVurgu)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Tema.Bosluk.md)
                .background(devreDisi ? Tema.metinSoluk : renk, in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
        }
        .disabled(devreDisi)
        .buttonStyle(.plain)
    }
}

struct TemaIslemSatiri: View {
    let baslik: String
    let ikon: String
    let renk: Color
    var devreDisi = false
    let aksiyon: () -> Void

    var body: some View {
        Button(action: aksiyon) {
            HStack(spacing: Tema.Bosluk.sm) {
                Image(systemName: ikon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(renk)
                    .frame(width: 28)
                Text(baslik)
                    .font(Tema.govdeFont.weight(.medium))
                    .foregroundStyle(Tema.metin)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Tema.metinSoluk)
            }
            .padding(Tema.Bosluk.md)
            .background(Tema.yuzeyIkincil, in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous)
                    .strokeBorder(Tema.girisCerceve.opacity(0.5), lineWidth: 1)
            }
        }
        .disabled(devreDisi)
        .opacity(devreDisi ? 0.45 : 1)
        .buttonStyle(.plain)
    }
}

// MARK: - Stepper satırı

struct TemaStepperSatiri: View {
    let etiket: String
    @Binding var deger: Int
    var aralik: ClosedRange<Int> = 1...100

    var body: some View {
        HStack {
            Text(etiket)
                .font(Tema.govdeFont)
                .foregroundStyle(Tema.metin)
            Spacer()
            HStack(spacing: Tema.Bosluk.sm) {
                stepButon("minus", etkin: deger > aralik.lowerBound) {
                    deger = max(aralik.lowerBound, deger - 1)
                }
                Text("\(deger)")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(Tema.metin)
                    .frame(minWidth: 36)
                    .contentTransition(.numericText())
                stepButon("plus", etkin: deger < aralik.upperBound) {
                    deger = min(aralik.upperBound, deger + 1)
                }
            }
        }
        .padding(Tema.Bosluk.md)
        .background(Tema.girisArkaPlan, in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous)
                .strokeBorder(Tema.girisCerceve, lineWidth: 1)
        }
    }

    private func stepButon(_ ikon: String, etkin: Bool, aksiyon: @escaping () -> Void) -> some View {
        Button(action: aksiyon) {
            Image(systemName: ikon)
                .font(.body.weight(.bold))
                .foregroundStyle(etkin ? Tema.metin : Tema.metinSoluk)
                .frame(width: 36, height: 36)
                .background(Tema.yuzey, in: Circle())
                .overlay(Circle().strokeBorder(Tema.girisCerceve, lineWidth: 1))
        }
        .disabled(!etkin)
        .buttonStyle(.plain)
    }
}

// MARK: - Vakit seçim chip'i

struct VakitSecimChip: View {
    let vakit: Vakit
    let secili: Bool
    var altMetin: String?
    var devreDisi = false
    let aksiyon: () -> Void

    var body: some View {
        Button(action: aksiyon) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(secili ? vakit.renk : vakit.renk.opacity(0.2))
                        .frame(width: 28, height: 28)
                    if secili {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(vakit.baslik)
                        .font(.system(.subheadline, design: .serif).weight(.semibold))
                        .foregroundStyle(devreDisi ? Tema.metinSoluk : Tema.metin)
                    Text(altMetin ?? vakit.aciklama)
                        .font(.caption2)
                        .foregroundStyle(Tema.metinIkincil)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(
                secili ? vakit.renk.opacity(0.12) : Tema.girisArkaPlan,
                in: RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: Tema.Kose.md, style: .continuous)
                    .strokeBorder(secili ? vakit.renk.opacity(0.5) : Tema.girisCerceve, lineWidth: 1.5)
            }
        }
        .disabled(devreDisi)
        .opacity(devreDisi ? 0.45 : 1)
        .buttonStyle(.plain)
        .accessibilityLabel("\(vakit.baslik)\(secili ? ", seçili" : "")")
    }
}

// MARK: - Toggle satırı

struct TemaToggleSatiri: View {
    let baslik: String
    @Binding var acik: Bool

    var body: some View {
        Toggle(isOn: $acik) {
            Text(baslik)
                .font(Tema.govdeFont)
                .foregroundStyle(Tema.metin)
        }
        .tint(Tema.vurgu)
    }
}
