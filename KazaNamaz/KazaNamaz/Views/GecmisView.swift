import SwiftUI
import SwiftData

struct GecmisView: View {
    @Query(sort: \IslemKaydi.tarih, order: .reverse) private var islemler: [IslemKaydi]

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                Group {
                    if islemler.isEmpty {
                        ContentUnavailableView(
                            "Henüz işlem yok",
                            systemImage: "clock",
                            description: Text("Kıldıkça veya yeni kaza ekledikçe burada görünecek.")
                        )
                    } else {
                        List(islemler, id: \.id) { islem in
                            HStack(spacing: 14) {
                                Circle()
                                    .fill(islem.vakit.renk)
                                    .frame(width: 10, height: 10)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(islem.vakit.baslik) · \(islem.aciklama.isEmpty ? (islem.miktar > 0 ? "Eklendi" : "Kılındı") : islem.aciklama)")
                                        .font(.headline)
                                        .foregroundStyle(Tema.metin)
                                    Text(islem.tarih.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(Tema.metinIkincil)
                                }

                                Spacer()

                                Text(islem.miktar > 0 ? "+\(islem.miktar)" : "\(islem.miktar)")
                                    .font(.system(.title3, design: .rounded).weight(.bold))
                                    .foregroundStyle(islem.miktar > 0 ? Tema.gül : Tema.vurgu)
                            }
                            .listRowBackground(Tema.kart)
                        }
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("Geçmiş")
            .temaNavigasyon()
        }
    }
}