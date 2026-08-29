import SwiftUI
import SwiftData

struct VakitDetayView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var borc: KazaBorcu

    @State private var miktar: Int = 1
    @State private var notMetni = ""
    @State private var notKaydet = false

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                ScrollView {
                    VStack(alignment: .leading, spacing: Tema.Bosluk.lg) {
                        // Kalan borç
                        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
                            TemaBolumBasligi(baslik: "Kalan borç")
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(borc.vakit.baslik)
                                        .font(Tema.altBaslikFont)
                                        .foregroundStyle(Tema.metin)
                                    Text(borc.vakit.aciklama)
                                        .font(Tema.dipnotFont)
                                        .foregroundStyle(Tema.metinIkincil)
                                }
                                Spacer()
                                Text(borc.kalan.formatted())
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundStyle(borc.vakit.renk)
                                    .contentTransition(.numericText())
                            }
                        }
                        .temaKart()
                        .background {
                            RoundedRectangle(cornerRadius: Tema.Kose.lg, style: .continuous)
                                .fill(borc.vakit.renk.opacity(0.06))
                        }

                        // Miktar
                        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
                            TemaBolumBasligi(
                                baslik: "Miktar",
                                alt: "Yeni kaza ve kıldım işlemleri bu miktarı kullanır."
                            )
                            TemaStepperSatiri(
                                etiket: miktar == 1 ? "1 vakit (varsayılan)" : "\(miktar) vakit",
                                deger: $miktar,
                                aralik: 1...100
                            )
                        }
                        .temaKart(padding: Tema.Bosluk.lg)

                        // İşlemler
                        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
                            TemaBolumBasligi(baslik: "İşlem")
                            VStack(spacing: Tema.Bosluk.sm) {
                                TemaIslemSatiri(
                                    baslik: miktar == 1 ? "Kıldım" : "\(miktar) kıldım",
                                    ikon: "checkmark.circle.fill",
                                    renk: Tema.basari,
                                    devreDisi: borc.kalan == 0
                                ) {
                                    isle(-miktar, aciklama: "Kılındı")
                                }
                                TemaIslemSatiri(
                                    baslik: miktar == 1 ? "Yeni kaza ekle" : "\(miktar) yeni kaza ekle",
                                    ikon: "plus.circle.fill",
                                    renk: Tema.gul
                                ) {
                                    isle(miktar, aciklama: "Yeni kaza")
                                }
                            }
                        }
                        .temaKart(padding: Tema.Bosluk.lg)

                        // Not
                        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
                            TemaBolumBasligi(baslik: "Not (isteğe bağlı)")
                            TemaToggleSatiri(baslik: "Not kaydet", acik: $notKaydet)
                            if notKaydet {
                                TemaMetinAlani(
                                    placeholder: "Örn. bugün 3 sabah kaza kıldım",
                                    metin: $notMetni,
                                    cokSatir: true
                                )
                            }
                        }
                        .temaKart(padding: Tema.Bosluk.lg)
                    }
                    .padding(Tema.Bosluk.lg)
                }
            }
            .navigationTitle(borc.vakit.baslik)
            .navigationBarTitleDisplayMode(.inline)
            .temaNavigasyon()
            .temaSheet()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                        .foregroundStyle(Tema.vurgu)
                }
            }
        }
    }

    private func isle(_ delta: Int, aciklama: String) {
        if delta < 0 {
            BorcServisi.eksilt(borc: borc, miktar: abs(delta), context: context, aciklama: aciklama)
        } else {
            BorcServisi.ekle(borc: borc, miktar: delta, context: context, aciklama: aciklama)
        }

        if notKaydet, !notMetni.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let not = NotKaydi(
                baslik: "\(borc.vakit.baslik) · \(delta > 0 ? "+\(delta)" : "\(delta)")",
                icerik: notMetni,
                vakit: borc.vakit
            )
            context.insert(not)
        }

        dismiss()
    }
}
