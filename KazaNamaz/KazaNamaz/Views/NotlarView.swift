import SwiftUI
import SwiftData

struct NotlarView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \NotKaydi.tarih, order: .reverse) private var notlar: [NotKaydi]
    @State private var yeniNotAcik = false

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                Group {
                    if notlar.isEmpty {
                        ContentUnavailableView(
                            "Henüz not yok",
                            systemImage: "square.and.pencil",
                            description: Text("Kaza sürecine dair düşüncelerini, niyetlerini veya günlük notlarını buraya yazabilirsin.")
                        )
                    } else {
                        List {
                            ForEach(notlar, id: \.id) { not in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(not.baslik.isEmpty ? "Not" : not.baslik)
                                            .font(.headline)
                                            .foregroundStyle(Tema.metin)
                                        Spacer()
                                        if let vakit = not.vakit {
                                            Text(vakit.baslik)
                                                .font(.caption.weight(.semibold))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(vakit.renk.opacity(0.18), in: Capsule())
                                        }
                                    }
                                    if !not.icerik.isEmpty {
                                        Text(not.icerik)
                                            .font(.body)
                                            .foregroundStyle(Tema.metinIkincil)
                                    }
                                    Text(not.tarih.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(Tema.metinSoluk)
                                }
                                .padding(.vertical, 4)
                                .listRowBackground(Tema.kart)
                            }
                            .onDelete(perform: sil)
                        }
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("Notlar")
            .temaNavigasyon()
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        yeniNotAcik = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(Tema.vurgu)
                    }
                }
            }
            .sheet(isPresented: $yeniNotAcik) {
                YeniNotView()
                    .temaSheet()
            }
        }
    }

    private func sil(at offsets: IndexSet) {
        for index in offsets {
            context.delete(notlar[index])
        }
    }
}
