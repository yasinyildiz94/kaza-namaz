import SwiftUI
import SwiftData

struct AnaSayfaView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \KazaBorcu.vakitHam) private var borclar: [KazaBorcu]
    @State private var secilenVakit: Vakit?
    @State private var topluEkleAcik = false
    @State private var topluKildimAcik = false
    @State private var gorunen = false

    private var sirali: [KazaBorcu] {
        Vakit.allCases.compactMap { vakit in
            borclar.first { $0.vakit == vakit }
        }
    }

    private var toplam: Int { BorcServisi.toplamKalan(borclar) }
    private var ilerleme: Double { BorcServisi.ilerleme(borclar) }

    var body: some View {
        NavigationStack {
            ZStack {
                ArkaPlanGradient()

                ScrollView {
                    VStack(spacing: 22) {
                        ozetKart
                            .opacity(gorunen ? 1 : 0)
                            .offset(y: gorunen ? 0 : 16)

                        HizliAksiyonCubugu(
                            baslik: "Hepsini ekle",
                            altBaslik: "Bugünkü kazaları tek seferde kaydet",
                            ikon: "plus.rectangle.on.rectangle",
                            renk: Tema.gul
                        ) {
                            topluEkleAcik = true
                        }
                        .opacity(gorunen ? 1 : 0)
                        .offset(y: gorunen ? 0 : 12)

                        HizliAksiyonCubugu(
                            baslik: "Toplu kıldım",
                            altBaslik: "Gün sonu kıldığın vakitleri işaretle",
                            ikon: "checkmark.rectangle.stack",
                            renk: Tema.vurgu
                        ) {
                            topluKildimAcik = true
                        }
                        .opacity(gorunen ? 1 : 0)
                        .offset(y: gorunen ? 0 : 12)

                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)],
                            spacing: 14
                        ) {
                            ForEach(Array(sirali.enumerated()), id: \.element.vakitHam) { index, borc in
                                VakitKartView(borc: borc) {
                                    secilenVakit = borc.vakit
                                }
                                .opacity(gorunen ? 1 : 0)
                                .offset(y: gorunen ? 0 : 20)
                                .animation(.easeOut(duration: 0.45).delay(0.05 * Double(index)), value: gorunen)
                            }
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Kaza Defteri")
            .navigationBarTitleDisplayMode(.large)
            .temaNavigasyon()
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            topluKildimAcik = true
                        } label: {
                            Label("Toplu kıldım", systemImage: "checkmark.circle")
                        }
                        Button {
                            topluEkleAcik = true
                        } label: {
                            Label("Hepsini ekle", systemImage: "plus.circle")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(Tema.vurgu)
                    }
                    .accessibilityLabel("Hızlı işlemler")
                }
            }
            .sheet(item: $secilenVakit) { vakit in
                if let borc = borclar.first(where: { $0.vakit == vakit }) {
                    VakitDetayView(borc: borc)
                        .presentationDetents([.medium, .large])
                        .temaSheet()
                }
            }
            .sheet(isPresented: $topluEkleAcik) {
                TopluEkleView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .temaSheet()
            }
            .sheet(isPresented: $topluKildimAcik) {
                TopluKildimView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .temaSheet()
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.55)) {
                    gorunen = true
                }
            }
        }
    }

    private var ozetKart: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Kalan toplam")
                .font(Tema.etiketFont)
                .foregroundStyle(Tema.metinIkincil)

            Text(toplam.formatted())
                .font(.system(size: 44, weight: .semibold, design: .serif))
                .foregroundStyle(Tema.metin)
                .contentTransition(.numericText())

            ProgressView(value: ilerleme)
                .tint(Tema.vurgu)

            HStack {
                Text("%\(Int(ilerleme * 100)) tamamlandı")
                    .font(Tema.dipnotFont)
                    .foregroundStyle(Tema.metinIkincil)
                Spacer()
                Text("\(BorcServisi.toplamBaslangic(borclar).formatted()) başlangıç")
                    .font(Tema.dipnotFont)
                    .foregroundStyle(Tema.metinIkincil)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .temaKart(padding: 22, kose: Tema.Kose.xl)
        .overlay {
            RoundedRectangle(cornerRadius: Tema.Kose.xl, style: .continuous)
                .strokeBorder(Tema.altin.opacity(0.3), lineWidth: 1)
        }
    }
}
