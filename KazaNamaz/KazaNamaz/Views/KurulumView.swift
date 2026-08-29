import SwiftUI
import SwiftData

struct KurulumView: View {
    @Environment(\.modelContext) private var context
    @Binding var kurulumTamam: Bool

    @State private var yil: Int = 10
    @State private var manuelGun: String = ""
    @State private var manuelMod = false
    @State private var animasyon = false

    private var hesaplananGun: Int {
        if manuelMod {
            return max(0, Int(manuelGun) ?? 0)
        }
        return yil * 365
    }

    var body: some View {
        ZStack {
            ArkaPlanGradient()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Kaza Namazı Defteri")
                            .font(Tema.baslikFont)
                            .foregroundStyle(Tema.metin)
                            .opacity(animasyon ? 1 : 0)
                            .offset(y: animasyon ? 0 : 12)

                        Text("Kağıt defterdeki gibi her vakit için borcunu kaydet, kıldıkça eksilt, yeni kaza olunca ekle.")
                            .font(Tema.govdeFont)
                            .foregroundStyle(Tema.soluk)
                            .opacity(animasyon ? 1 : 0)
                            .offset(y: animasyon ? 0 : 8)
                    }
                    .padding(.top, 24)

                    VStack(alignment: .leading, spacing: 16) {
                        Text(manuelMod ? "Toplam gün sayısı" : "Kaç yıllık borç?")
                            .font(Tema.altBaslikFont)
                            .foregroundStyle(Tema.metin)

                        if manuelMod {
                            TextField("Örn. 3650", text: $manuelGun)
                                .keyboardType(.numberPad)
                                .padding()
                                .background(Tema.kart, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        } else {
                            Stepper(value: $yil, in: 1...40) {
                                Text("\(yil) yıl")
                                    .font(.system(.title3, design: .rounded).weight(.semibold))
                                    .foregroundStyle(Tema.vurgu)
                            }
                            .padding()
                            .background(Tema.kart, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }

                        Toggle("Günü elle gir", isOn: $manuelMod)
                            .tint(Tema.vurgu)

                        Text("Her vakit için \(hesaplananGun.formatted()) adet kaza kaydedilecek (Sabah, Öğle, İkindi, Akşam, Yatsı, Vitir).")
                            .font(.footnote)
                            .foregroundStyle(Tema.soluk)
                    }
                    .padding(20)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))

                    Button {
                        guard hesaplananGun > 0 else { return }
                        BorcServisi.baslangicBorclariniOlustur(context: context, gunSayisi: hesaplananGun)
                        kurulumTamam = true
                    } label: {
                        Text("Defteri Başlat")
                            .font(.system(.headline, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Tema.vurgu)
                    .disabled(hesaplananGun <= 0)
                }
                .padding(24)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                animasyon = true
            }
        }
    }
}
