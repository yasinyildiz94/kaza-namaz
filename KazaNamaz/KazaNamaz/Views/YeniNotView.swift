import SwiftUI
import SwiftData

struct YeniNotView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var baslik = ""
    @State private var icerik = ""
    @State private var vakit: Vakit?

    var body: some View {
        NavigationStack {
            Form {
                Section("Başlık") {
                    TextField("Örn. Bugünkü niyet", text: $baslik)
                }
                Section("Not") {
                    TextField("Yazmaya başla…", text: $icerik, axis: .vertical)
                        .lineLimit(5...12)
                }
                Section("İlgili vakit (isteğe bağlı)") {
                    Picker("Vakit", selection: $vakit) {
                        Text("Yok").tag(Optional<Vakit>.none)
                        ForEach(Vakit.allCases) { v in
                            Text(v.baslik).tag(Optional(v))
                        }
                    }
                }
            }
            .navigationTitle("Yeni Not")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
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
                    .disabled(baslik.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                              && icerik.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
