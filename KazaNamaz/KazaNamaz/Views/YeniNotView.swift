import SwiftUI
import SwiftData

struct YeniNotView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var baslik = ""
    @State private var icerik = ""
    @State private var vakit: Vakit?

    private var kaydedilebilir: Bool {
        !baslik.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        || !icerik.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                ScrollView {
                    VStack(alignment: .leading, spacing: Tema.Bosluk.lg) {
                        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
                            TemaBolumBasligi(baslik: "Başlık")
                            TemaMetinAlani(placeholder: "Örn. Bugünkü niyet", metin: $baslik)
                        }
                        .temaKart(padding: Tema.Bosluk.lg)

                        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
                            TemaBolumBasligi(baslik: "Not")
                            TemaMetinAlani(placeholder: "Yazmaya başla…", metin: $icerik, cokSatir: true)
                        }
                        .temaKart(padding: Tema.Bosluk.lg)

                        VStack(alignment: .leading, spacing: Tema.Bosluk.sm) {
                            TemaBolumBasligi(baslik: "İlgili vakit (isteğe bağlı)")
                            Picker("Vakit", selection: $vakit) {
                                Text("Yok").tag(Optional<Vakit>.none)
                                ForEach(Vakit.allCases) { v in
                                    Text(v.baslik).tag(Optional(v))
                                }
                            }
                            .pickerStyle(.menu)
                            .foregroundStyle(Tema.metin)
                            .tint(Tema.vurgu)
                        }
                        .temaKart(padding: Tema.Bosluk.lg)
                    }
                    .padding(Tema.Bosluk.lg)
                }
            }
            .navigationTitle("Yeni Not")
            .navigationBarTitleDisplayMode(.inline)
            .temaNavigasyon()
            .temaSheet()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                        .foregroundStyle(Tema.vurgu)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        let not = NotKaydi(
                            baslik: baslik.trimmingCharacters(in: .whitespacesAndNewlines),
                            icerik: icerik.trimmingCharacters(in: .whitespacesAndNewlines),
                            vakit: vakit
                        )
                        context.insert(not)
                        dismiss()
                    }
                    .foregroundStyle(kaydedilebilir ? Tema.vurgu : Tema.metinSoluk)
                    .disabled(!kaydedilebilir)
                }
            }
        }
    }
}
