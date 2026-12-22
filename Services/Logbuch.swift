//
//  Logbuch.swift
//  Hippominder
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 22. Dezember 2026
//
//  Beschreibung: Merkt sich jeden Termin eines Pferdes. Das Pferd selbst
//  kennt nur den letzten; daraus laesst sich nicht ablesen, in welchem
//  Abstand der Hufschmied wirklich kam.
//
//  Mitgeschrieben wird fuer alle, angezeigt nur in Pro - wer spaeter
//  kauft, hat seine Geschichte schon.
//

import Foundation
import SwiftData

/// Ein Besuch. Eigener Datensatz statt einer Liste am Pferd: tragen zwei
/// Geraete gleichzeitig etwas ein, behaelt iCloud beides.
/// Alle Felder mit Vorgabewert, sonst verweigert CloudKit den Abgleich.
@Model
class LogbuchEintrag {
    var pferdID: UUID = UUID()
    var typRaw: String = ""
    var datum: Date = Date()

    init(pferdID: UUID, typ: Horse.EventType, datum: Date) {
        self.pferdID = pferdID
        self.typRaw = typ.rawValue
        self.datum = datum
    }
}

enum Logbuch {

    static func eintraege(fuer pferdID: UUID, in context: ModelContext) -> [LogbuchEintrag] {
        let suche = FetchDescriptor<LogbuchEintrag>(predicate: #Predicate { $0.pferdID == pferdID })
        return (try? context.fetch(suche)) ?? []
    }

    // MARK: - Mitschreiben

    /// "War heute da". VOR `setzeTermin` aufrufen - danach ist der vorige
    /// Termin verloren, und mit ihm der erste Abstand.
    static func warDa(_ pferd: Horse, typ: Horse.EventType, am datum: Date, in context: ModelContext) {
        uebernimmVorigen(pferd, typ: typ, vorher: pferd.holeTermin(fuer: typ), neu: datum, in: context)
        fuegeEin(pferd.id, typ: typ, datum: datum, in: context)
    }

    /// Nach dem Schliessen der Datumsauswahl. Nicht bei jeder Aenderung:
    /// die Auswahl schreibt schon beim Antippen jedes Tages.
    static func datumGewaehlt(_ pferd: Horse, typ: Horse.EventType, vorher: Date, in context: ModelContext) {
        let neu = pferd.holeTermin(fuer: typ)
        guard LogbuchRechnung.abstand(von: vorher, bis: neu) != 0 else { return }

        if LogbuchRechnung.istKorrektur(vorher: vorher, neu: neu) {
            loesche(pferd.id, typ: typ, tag: vorher, in: context)
        } else {
            uebernimmVorigen(pferd, typ: typ, vorher: vorher, neu: neu, in: context)
        }
        // Ein Datum in der Zukunft war noch kein Besuch
        if LogbuchRechnung.abstand(von: DebugSettings.shared.simulatedDate, bis: neu) <= 0 {
            fuegeEin(pferd.id, typ: typ, datum: neu, in: context)
        }
    }

    /// Doppelte Tage werden nicht angelegt
    static func fuegeEin(_ pferdID: UUID, typ: Horse.EventType, datum: Date, in context: ModelContext) {
        let schonDa = eintraege(fuer: pferdID, in: context).contains {
            $0.typRaw == typ.rawValue && LogbuchRechnung.abstand(von: $0.datum, bis: datum) == 0
        }
        if !schonDa { context.insert(LogbuchEintrag(pferdID: pferdID, typ: typ, datum: datum)) }
    }

    // MARK: - Loeschen

    static func loesche(_ pferdID: UUID, typ: Horse.EventType, tag: Date, in context: ModelContext) {
        for e in eintraege(fuer: pferdID, in: context)
        where e.typRaw == typ.rawValue && LogbuchRechnung.abstand(von: e.datum, bis: tag) == 0 {
            context.delete(e)
        }
    }

    /// Mit dem Pferd geht auch seine Geschichte
    static func loescheAlles(fuer pferdID: UUID, in context: ModelContext) {
        for e in eintraege(fuer: pferdID, in: context) { context.delete(e) }
    }

    // MARK: - Der Termin von vor dem Logbuch

    /// Beim ersten Eintrag den bisher letzten Termin mitnehmen, sonst
    /// faengt Binas Geschichte erst beim uebernaechsten Hufschmied an.
    private static func uebernimmVorigen(_ pferd: Horse, typ: Horse.EventType, vorher: Date,
                                         neu: Date, in context: ModelContext) {
        guard LogbuchRechnung.abstand(von: vorher, bis: neu) > 0,
              !istVorgabe(pferd, typ: typ, datum: vorher),
              !eintraege(fuer: pferd.id, in: context).contains(where: { $0.typRaw == typ.rawValue })
        else { return }
        fuegeEin(pferd.id, typ: typ, datum: vorher, in: context)
    }

    /// Ein neues Pferd bekommt fuer alle drei Termine den Augenblick des
    /// Anlegens - da war niemand da. Zu erkennen daran, dass ein anderer
    /// Termin auf dieselbe Sekunde faellt.
    private static func istVorgabe(_ pferd: Horse, typ: Horse.EventType, datum: Date) -> Bool {
        Horse.EventType.allCases.contains {
            $0 != typ && abs(pferd.holeTermin(fuer: $0).timeIntervalSince(datum)) < 2
        }
    }
}
