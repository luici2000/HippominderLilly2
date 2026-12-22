//
//  Horse.swift
//  Hippominder
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 24. Januar 2026
//  Geaendert: 12. Februar 2026, 22:00 Uhr
//  Version: 2.0.0
//
//  Beschreibung: Datenmodell fuer Pferde mit Timer-Funktionen
//

import Foundation
import SwiftData
import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Hinweis zu iCloud: Jede nicht-optionale Eigenschaft braucht einen
/// Standardwert, sonst laesst sich der Speicher nicht mit iCloud abgleichen -
/// CloudKit kann Datensaetze anlegen, in denen ein Feld noch fehlt.
/// Die Werte hier entsprechen denen im `init`.
@Model
class Horse {
    var id: UUID = UUID()
    var name: String = ""
    /// Profilbild - rund zugeschnitten fuer den Avatar
    var imageData: Data?
    /// Hintergrundfoto fuer die Glasblumen - voll, unbeschnitten.
    /// Bewusst getrennt vom Avatar: der ist kreisrund und nur 280px gross.
    @Attribute(.externalStorage) var backgroundImageData: Data?

    // Intervalle in Tagen
    var hufschmiedIntervall: Int = 42
    var impfungIntervall: Int = 180
    var wurmkurIntervall: Int = 90

    // Letzte Termine
    var letzterHufschmiedTermin: Date = Date()
    var letzterImpfungTermin: Date = Date()
    var letzterWurmkurTermin: Date = Date()

    // Benachrichtigung Tage vorher
    var benachrichtigungTageVorher: Int = 3

    // Benachrichtigungs-Flags (pro Pferd, Kontaktdaten global in ContactSettings)
    var notifyApotheker: Bool = false
    var notifyBesitzer: Bool = false
    var notifyHufschmied: Bool = false
    var notifyStallbesitzer: Bool = false
    var notifyTierarzt: Bool = false

    init(
        name: String,
        imageData: Data? = nil,
        hufschmiedIntervall: Int = 42,
        impfungIntervall: Int = 180,
        wurmkurIntervall: Int = 90,
        letzterHufschmiedTermin: Date = Date(),
        letzterImpfungTermin: Date = Date(),
        letzterWurmkurTermin: Date = Date(),
        benachrichtigungTageVorher: Int = 3
    ) {
        self.id = UUID()
        self.name = name
        self.imageData = imageData
        self.hufschmiedIntervall = hufschmiedIntervall
        self.impfungIntervall = impfungIntervall
        self.wurmkurIntervall = wurmkurIntervall
        self.letzterHufschmiedTermin = letzterHufschmiedTermin
        self.letzterImpfungTermin = letzterImpfungTermin
        self.letzterWurmkurTermin = letzterWurmkurTermin
        self.benachrichtigungTageVorher = benachrichtigungTageVorher
    }

    // MARK: - Name

    /// Eingetippter Name ohne Leerzeichen am Rand; nil, wenn nichts uebrig
    /// bleibt - ein Pferd ohne Namen waere in Liste und Meldungen unsichtbar.
    static func bereinigterName(_ eingabe: String) -> String? {
        let name = eingabe.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
    }

    // MARK: - Berechnete Eigenschaften

    /// Plattformuebergreifende Bild-Property
    var image: Image? {
        Self.makeImage(from: imageData)
    }

    /// Hintergrundfoto fuer die Glasblumen; faellt auf den Avatar zurueck
    var backgroundImage: Image? {
        Self.makeImage(from: backgroundImageData) ?? image
    }

    private static func makeImage(from data: Data?) -> Image? {
        guard let data else { return nil }
        #if canImport(UIKit)
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
        #elseif canImport(AppKit)
        guard let nsImage = NSImage(data: data) else { return nil }
        return Image(nsImage: nsImage)
        #endif
    }

    // Aktuelles Datum (nutzt Debug-Offset wenn aktiv)
    private var currentDate: Date {
        #if os(watchOS)
        Date()
        #else
        DebugSettings.shared.simulatedDate
        #endif
    }

    /// Ganze Kalendertage zwischen zwei Zeitpunkten - Uhrzeiten werden ignoriert,
    /// sonst zeigt ein Termin von heute 10:12 um 10:13 schon einen Tag weniger an.
    private static func kalenderTage(von start: Date, bis ende: Date) -> Int {
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: ende)).day ?? 0
    }

    // Tage bis zum naechsten Termin (negativ = ueberfaellig)
    var tageBisHufschmied: Int {
        Self.kalenderTage(von: currentDate, bis: naechsterHufschmiedTermin)
    }

    var tageBisImpfung: Int {
        Self.kalenderTage(von: currentDate, bis: naechsterImpfungTermin)
    }

    var tageBisWurmkur: Int {
        Self.kalenderTage(von: currentDate, bis: naechsterWurmkurTermin)
    }

    // Naechste Termine
    var naechsterHufschmiedTermin: Date {
        Calendar.current.date(byAdding: .day, value: hufschmiedIntervall, to: letzterHufschmiedTermin)!
    }

    var naechsterImpfungTermin: Date {
        Calendar.current.date(byAdding: .day, value: impfungIntervall, to: letzterImpfungTermin)!
    }

    var naechsterWurmkurTermin: Date {
        Calendar.current.date(byAdding: .day, value: wurmkurIntervall, to: letzterWurmkurTermin)!
    }

    // Wie voll die Blume ist, rechnet FlowerGeometry.filledPetals - und
    // zwar als einzige Stelle. Hier stand frueher eine zweite Rechnung
    // (fortschritt / gefuellteBlaetter), die das Gegenteil herum rundete:
    // von 681 durchgerechneten Tagen zeigten 652 eine andere Blume, meist
    // ein Blatt daneben, und bei Intervall 0 sagte die eine "leer", die
    // andere "voll". Benutzt hat sie zuletzt niemand mehr. Entfernt, damit
    // niemand nach ihr greift, weil sie am Pferd so bequem zur Hand liegt.

    // MARK: - Termin-Typen

    enum EventType: String, CaseIterable {
        case hufschmied = "Hufschmied"
        case impfung = "Impfung"
        case wurmkur = "Wurmkur"

        var localizedName: String {
            switch self {
            case .hufschmied: return String(localized: "Hufschmied")
            case .impfung: return String(localized: "Impfung")
            case .wurmkur: return String(localized: "Wurmkur")
            }
        }

        var symbol: String {
            switch self {
            case .hufschmied: return "schmied"
            case .impfung: return "spritze"
            case .wurmkur: return "wurm"
            }
        }

        var systemSymbol: String {
            switch self {
            case .hufschmied: return "hammer.fill"
            case .impfung: return "syringe.fill"
            case .wurmkur: return "leaf.fill"
            }
        }
    }

    // MARK: - Termin aktualisieren

    func setzeTermin(_ date: Date, fuer typ: EventType) {
        switch typ {
        case .hufschmied: letzterHufschmiedTermin = date
        case .impfung: letzterImpfungTermin = date
        case .wurmkur: letzterWurmkurTermin = date
        }
    }

    func holeTermin(fuer typ: EventType) -> Date {
        switch typ {
        case .hufschmied: return letzterHufschmiedTermin
        case .impfung: return letzterImpfungTermin
        case .wurmkur: return letzterWurmkurTermin
        }
    }

    func holeIntervall(fuer typ: EventType) -> Int {
        switch typ {
        case .hufschmied: return hufschmiedIntervall
        case .impfung: return impfungIntervall
        case .wurmkur: return wurmkurIntervall
        }
    }

    func setzeIntervall(_ value: Int, fuer typ: EventType) {
        switch typ {
        case .hufschmied: hufschmiedIntervall = value
        case .impfung: impfungIntervall = value
        case .wurmkur: wurmkurIntervall = value
        }
    }

    func tageBis(fuer typ: EventType) -> Int {
        switch typ {
        case .hufschmied: return tageBisHufschmied
        case .impfung: return tageBisImpfung
        case .wurmkur: return tageBisWurmkur
        }
    }

    func naechsterTermin(fuer typ: EventType) -> Date {
        switch typ {
        case .hufschmied: return naechsterHufschmiedTermin
        case .impfung: return naechsterImpfungTermin
        case .wurmkur: return naechsterWurmkurTermin
        }
    }
}

// MARK: - Preview Helper

#if DEBUG
extension Horse {
    static var preview: Horse {
        Horse(
            name: "Luici",
            hufschmiedIntervall: 180,
            impfungIntervall: 49,
            wurmkurIntervall: 101,
            letzterHufschmiedTermin: Calendar.current.date(byAdding: .day, value: -29, to: Date())!,
            letzterImpfungTermin: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            letzterWurmkurTermin: Calendar.current.date(byAdding: .day, value: -90, to: Date())!
        )
    }
}
#endif
