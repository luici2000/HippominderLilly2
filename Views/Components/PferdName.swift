//
//  PferdName.swift
//  Hippominder
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 22. Dezember 2026
//
//  Beschreibung: Pferdename mit Stift zum Umbenennen (iPhone, iPad, Mac)
//

#if !os(watchOS)
import SwiftUI
import SwiftData

/// Der Name auf der Detailseite. Antippen oeffnet das Umbenennen.
///
/// Bis zum 22.12.2026 liess sich der Name nur beim Anlegen eingeben,
/// danach nirgends mehr - weder am iPhone noch am Mac.
struct PferdName: View {
    @Bindable var horse: Horse
    /// Nach dem Umbenennen: Meldungen, Kalender und Uhr tragen den Namen
    let nachUmbenennen: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var zeigtEingabe = false
    @State private var eingabe = ""

    var body: some View {
        Button {
            eingabe = horse.name
            zeigtEingabe = true
        } label: {
            HStack(spacing: 8) {
                Text(horse.name)
                    .font(.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)
                Image(systemName: "pencil")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            // Gegengewicht zum Stift, damit der Name mittig stehen bleibt
            .padding(.leading, 25)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(horse.name))
        .accessibilityHint(Text("Name ändern"))
        .accessibilityIdentifier("renameHorse")
        .alert("Name ändern", isPresented: $zeigtEingabe) {
            TextField("Pferdename", text: $eingabe)
            Button("Abbrechen", role: .cancel) { }
            Button("Speichern") { speichern() }
        }
    }

    private func speichern() {
        guard let neu = Horse.bereinigterName(eingabe), neu != horse.name else { return }
        horse.name = neu
        try? modelContext.save()
        nachUmbenennen()
    }
}
#endif
