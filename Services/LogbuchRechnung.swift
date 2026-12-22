//
//  LogbuchRechnung.swift
//  Hippominder
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 22. Dezember 2026
//
//  Beschreibung: Abstaende, Durchschnitt und CSV fuers Logbuch.
//  Absichtlich ohne SwiftData und SwiftUI - so laesst es sich ueberall testen.
//

import Foundation

enum LogbuchRechnung {

    /// Bis zu so vielen Tagen gilt ein von Hand gewaehltes spaeteres Datum
    /// als Korrektur ("er war doch erst am Dienstag da"), nicht als neuer
    /// Besuch.
    static let korrekturTage = 6

    /// Jeder Tag einmal, aelteste zuerst. Zwei Geraete koennen denselben
    /// Besuch eintragen, iCloud fuehrt beide Eintraege nebeneinander.
    static func tage(_ daten: [Date]) -> [Date] {
        Array(Set(daten.map { Calendar.current.startOfDay(for: $0) })).sorted()
    }

    /// Ganze Kalendertage, unabhaengig von Uhrzeit und Sommerzeit
    static func abstand(von: Date, bis: Date) -> Int {
        let k = Calendar.current
        return k.dateComponents([.day], from: k.startOfDay(for: von), to: k.startOfDay(for: bis)).day ?? 0
    }

    /// Durchschnittlicher Abstand in Tagen; nil bei weniger als zwei Besuchen
    static func schnitt(_ daten: [Date]) -> Int? {
        let t = tage(daten)
        guard t.count >= 2, let erster = t.first, let letzter = t.last else { return nil }
        return Int((Double(abstand(von: erster, bis: letzter)) / Double(t.count - 1)).rounded())
    }

    struct Zeile: Identifiable, Equatable {
        let tag: Date
        /// Tage seit dem Besuch davor; nil beim ersten
        let seitVorigem: Int?
        var id: Date { tag }
    }

    /// Besuche mit Abstand zum vorigen, neueste zuerst
    static func zeilen(_ daten: [Date]) -> [Zeile] {
        let t = tage(daten)
        return t.enumerated().map { i, tag in
            Zeile(tag: tag, seitVorigem: i == 0 ? nil : abstand(von: t[i - 1], bis: tag))
        }.reversed()
    }

    /// Hat der Nutzer mit der Datumsauswahl den letzten Termin berichtigt
    /// (true) oder einen neuen Besuch nachgetragen (false)?
    static func istKorrektur(vorher: Date, neu: Date) -> Bool {
        abstand(von: vorher, bis: neu) <= korrekturTage
    }

    // MARK: - Datei

    /// CSV mit Semikolon und BOM: so oeffnet Excel sie auf Deutsch richtig.
    static func csv(pferd: String, kopf: [String], gruppen: [(termin: String, daten: [Date])]) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        var zeilen = [kopf.map(feld).joined(separator: ";")]
        for gruppe in gruppen {
            for z in self.zeilen(gruppe.daten) {
                zeilen.append([feld(pferd), feld(gruppe.termin), f.string(from: z.tag),
                               z.seitVorigem.map(String.init) ?? ""].joined(separator: ";"))
            }
        }
        return "\u{FEFF}" + zeilen.joined(separator: "\r\n") + "\r\n"
    }

    private static func feld(_ text: String) -> String {
        guard text.contains(where: { $0 == ";" || $0 == "\"" || $0.isNewline }) else { return text }
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Pferdename als Dateiname: ohne Zeichen, die Pfade zerlegen
    static func dateiname(pferd: String) -> String {
        let sauber = pferd.components(separatedBy: CharacterSet(charactersIn: "/\\:?%*|\"<>\n\r"))
            .joined(separator: "-")
        return "Hippominder-\(sauber.prefix(60)).csv"
    }
}
