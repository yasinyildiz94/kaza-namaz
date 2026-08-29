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
            Form {
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(borc.vakit.baslik)
                                .font(Tema.altBaslikFont)
                            Text(borc.vakit.aciklama)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(borc.kalan.formatted())
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(borc.vakit.renk)
                            .contentTransition(.numericText())
                    }
                    .listRowBackground(borc.vakit.renk.opacity(0.08))
                } header: {
                    Text("Kalan borç")
                }

                Section {
                    Stepper(value: $miktar, in: 1...100) {
                        Text(miktar == 1 ? "1 vakit (varsayılan)" : "\(miktar) vakit")
                    }
                } header: {
                    Text("Miktar")
                } footer: {
                    Text("Yeni kaza ve kıldım işlemleri bu miktarı kullanır.")
                }

                Section("İşlem") {
                    Button {
                        isle(-miktar, aciklama: "Kılındı")
                    } label: {
                        Label(miktar == 1 ? "Kıldım" : "\(miktar) kıldım", systemImage: "checkmark.circle.fill")
                    }
                    .tint(Tema.vurgu)
                    .disabled(borc.kalan == 0)

                    Button {
                        isle(miktar, aciklama: "Yeni kaza")
                    } label: {
                        Label(miktar == 1 ? "Yeni kaza ekle" : "\(miktar) yeni kaza ekle", systemImage: "plus.circle.fill")
                    }
                    .tint(Tema.gül)
                }

                Section("Bu işleme not ekle (isteğe bağlı)") {
                    Toggle("Not kaydet", isOn: $notKaydet)
                    if notKaydet {
                        TextField("Örn. bugün 3 sabah kaza kıldım", text: $notMetni, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
            }
            .navigationTitle(borc.vakit.baslik)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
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
