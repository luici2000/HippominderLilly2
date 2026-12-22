//
//  LogbuchView.swift
//  Hippominder
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 22. Dezember 2026
//
//  Beschreibung: Das Logbuch eines Pferdes (Pro) - alle Besuche und wie
//  viele Tage im Schnitt dazwischen lagen. iPhone, iPad und Mac.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct LogbuchView: View {
    let horse: Horse
    @Environment(\.modelContext) private var modelContext
    @ObservedObject private var storeManager = StoreManager.shared
    @Query private var eintraege: [LogbuchEintrag]

    /// Ein Blatt fuer alles - mehrere .sheet nebeneinander blockieren sich
    private enum Blatt: String, Identifiable {
        case kaufen, nachtragen
        var id: String { rawValue }
    }
    @State private var blatt: Blatt?

    init(horse: Horse) {
        self.horse = horse
        let id = horse.id
        _eintraege = Query(filter: #Predicate<LogbuchEintrag> { $0.pferdID == id })
    }

    var body: some View {
        Group {
            if storeManager.hatPro {
                liste
            } else {
                werbung
            }
        }
        .navigationTitle("Logbuch")
        .sheet(item: $blatt) { blatt in
            switch blatt {
            case .kaufen:
                PaywallView()
                    #if os(macOS)
                    .frame(width: 400, height: 500)
                    #endif
            case .nachtragen:
                LogbuchNachtragView(horse: horse)
                    #if os(macOS)
                    .frame(width: 360, height: 460)
                    #endif
            }
        }
    }

    private func daten(_ typ: Horse.EventType) -> [Date] {
        eintraege.filter { $0.typRaw == typ.rawValue }.map(\.datum)
    }

    // MARK: - Pro

    private var liste: some View {
        List {
            ForEach(Horse.EventType.allCases, id: \.self) { typ in
                let alle = daten(typ)
                let zeilen = LogbuchRechnung.zeilen(alle)
                Section {
                    zusammenfassung(typ, schnitt: LogbuchRechnung.schnitt(alle))
                    ForEach(zeilen) { zeile in
                        HStack {
                            Text(zeile.tag, format: .dateTime.day().month().year())
                                .monospacedDigit()
                            Spacer()
                            if let tage = zeile.seitVorigem {
                                Text("nach \(tage) Tagen")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .contextMenu {
                            Button("Eintrag löschen", systemImage: "trash", role: .destructive) {
                                loesche(typ, zeile.tag)
                            }
                        }
                    }
                    .onDelete { stellen in
                        for i in stellen { loesche(typ, zeilen[i].tag) }
                    }
                } header: {
                    HStack(spacing: 6) {
                        Image(typ.symbol)
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 18, height: 18)
                        Text(typ.localizedName)
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Früheren Termin nachtragen", systemImage: "plus") { blatt = .nachtragen }
            }
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: datei, preview: SharePreview(datei.name))
                    .disabled(eintraege.isEmpty)
            }
        }
    }

    private func zusammenfassung(_ typ: Horse.EventType, schnitt: Int?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if let schnitt {
                Text("Im Schnitt alle \(schnitt) Tage")
                    .font(.headline)
            } else {
                Text("Ab zwei Terminen steht hier der Schnitt.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Text("Geplant: alle \(horse.holeIntervall(fuer: typ)) Tage")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private func loesche(_ typ: Horse.EventType, _ tag: Date) {
        Logbuch.loesche(horse.id, typ: typ, tag: tag, in: modelContext)
        try? modelContext.save()
    }

    private var datei: LogbuchDatei {
        LogbuchDatei(
            name: LogbuchRechnung.dateiname(pferd: horse.name),
            inhalt: LogbuchRechnung.csv(
                pferd: horse.name,
                kopf: [String(localized: "Pferd"), String(localized: "Termin"),
                       String(localized: "Datum"), String(localized: "Abstand in Tagen")],
                gruppen: Horse.EventType.allCases.map { ($0.localizedName, daten($0)) }
            )
        )
    }

    // MARK: - Ohne Pro

    private var werbung: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 44))
                .foregroundStyle(.orange)
            Text("Logbuch für jedes Pferd")
                .font(.title3.bold())
            Text("Sieh nach, wann Hufschmied, Impfung und Wurmkur wirklich dran waren und wie viele Tage im Schnitt dazwischen lagen.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Text("Deine Termine werden schon jetzt mitgeschrieben.")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Hippominder Pro ansehen") { blatt = .kaufen }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
        }
        .padding(32)
        .frame(maxWidth: 440, maxHeight: .infinity)
    }
}

// MARK: - Nachtragen

/// Fuer Besuche aus der Zeit vor dem Logbuch. Nur bis zum letzten Termin:
/// alles danach gehoert auf die Pferdeseite, dort laeuft die Uhr mit.
struct LogbuchNachtragView: View {
    let horse: Horse
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var typ: Horse.EventType = .hufschmied
    @State private var datum = Date()

    private var spaetestens: Date { min(Date(), horse.holeTermin(fuer: typ)) }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Termin", selection: $typ) {
                    ForEach(Horse.EventType.allCases, id: \.self) { Text($0.localizedName).tag($0) }
                }
                DatePicker("Datum", selection: $datum, in: ...spaetestens, displayedComponents: .date)
                    .datePickerStyle(.graphical)
            }
            .navigationTitle("Früheren Termin nachtragen")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        Logbuch.fuegeEin(horse.id, typ: typ, datum: min(datum, spaetestens), in: modelContext)
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
        .onAppear { datum = spaetestens }
        .onChange(of: typ) { _, _ in datum = min(datum, spaetestens) }
    }
}

// MARK: - Datei zum Teilen

/// Entsteht erst beim Teilen, nicht bei jedem Neuzeichnen
struct LogbuchDatei: Transferable {
    let name: String
    let inhalt: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { datei in
            let ziel = FileManager.default.temporaryDirectory.appendingPathComponent(datei.name)
            try Data(datei.inhalt.utf8).write(to: ziel, options: .atomic)
            return SentTransferredFile(ziel)
        }
    }
}
