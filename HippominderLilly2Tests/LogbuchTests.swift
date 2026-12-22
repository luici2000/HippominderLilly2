//
//  LogbuchTests.swift
//  HippominderLilly2Tests
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 22. Dezember 2026
//

import XCTest
import SwiftData
@testable import Hippominder

final class LogbuchTests: XCTestCase {

    private func tag(_ j: Int, _ m: Int, _ t: Int, _ h: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: j, month: m, day: t, hour: h))!
    }

    private func speicher() throws -> ModelContext {
        let schema = Schema([Horse.self, LogbuchEintrag.self])
        return ModelContext(try ModelContainer(
            for: schema,
            configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true,
                                                cloudKitDatabase: .none)]))
    }

    /// Hufschmied echt, Impfung und Wurmkur an anderen Tagen
    private func bina(_ context: ModelContext) -> Horse {
        let p = Horse(name: "Bina", letzterHufschmiedTermin: tag(2026, 3, 2),
                      letzterImpfungTermin: tag(2026, 1, 10), letzterWurmkurTermin: tag(2026, 2, 5))
        context.insert(p)
        return p
    }

    private func tage(_ p: Horse, _ c: ModelContext) -> [Date] {
        LogbuchRechnung.tage(Logbuch.eintraege(fuer: p.id, in: c)
            .filter { $0.typRaw == Horse.EventType.hufschmied.rawValue }.map(\.datum))
    }

    // MARK: - Rechnen

    func testSchnittUeberSommerzeitUndDoppelteTage() {
        // 49 und 53 Tage, dazwischen beginnt die Sommerzeit
        let d = [tag(2026, 3, 2), tag(2026, 4, 20, 8), tag(2026, 4, 20, 19), tag(2026, 6, 12)]
        XCTAssertEqual(LogbuchRechnung.schnitt(d), 51)
        XCTAssertEqual(LogbuchRechnung.zeilen(d).map(\.seitVorigem), [53, 49, nil])
        XCTAssertNil(LogbuchRechnung.schnitt([tag(2026, 3, 2)]))
    }

    func testCSVSchuetztSonderzeichen() {
        let csv = LogbuchRechnung.csv(pferd: "Bina; \"B\"", kopf: ["Pferd", "Termin", "Datum", "Abstand"],
                                      gruppen: [("Hufschmied", [tag(2026, 3, 2), tag(2026, 4, 20)])])
        XCTAssertTrue(csv.contains("\"Bina; \"\"B\"\"\";Hufschmied;2026-04-20;49\r\n"))
        XCTAssertEqual(LogbuchRechnung.dateiname(pferd: "A/B"), "Hippominder-A-B.csv")
    }

    // MARK: - Mitschreiben

    func testWarDaNimmtDenVorigenTerminMit() throws {
        let c = try speicher(), p = bina(c)
        Logbuch.warDa(p, typ: .hufschmied, am: tag(2026, 4, 20), in: c)
        XCTAssertEqual(tage(p, c).count, 2)
        XCTAssertEqual(LogbuchRechnung.schnitt(tage(p, c)), 49)
    }

    func testVorgabeBeimAnlegenIstKeinBesuch() throws {
        let c = try speicher(), jetzt = tag(2026, 3, 2)
        let p = Horse(name: "Neu", letzterHufschmiedTermin: jetzt, letzterImpfungTermin: jetzt,
                      letzterWurmkurTermin: jetzt)
        c.insert(p)
        Logbuch.warDa(p, typ: .hufschmied, am: tag(2026, 3, 12), in: c)
        XCTAssertEqual(tage(p, c).count, 1)
    }

    func testKorrekturErsetztNeuerBesuchKommtDazu() throws {
        let c = try speicher(), p = bina(c)
        Logbuch.warDa(p, typ: .hufschmied, am: tag(2026, 4, 20), in: c)
        p.setzeTermin(tag(2026, 4, 18), fuer: .hufschmied)
        Logbuch.datumGewaehlt(p, typ: .hufschmied, vorher: tag(2026, 4, 20), in: c)
        XCTAssertEqual(LogbuchRechnung.schnitt(tage(p, c)), 47)

        p.setzeTermin(tag(2026, 6, 12), fuer: .hufschmied)
        Logbuch.datumGewaehlt(p, typ: .hufschmied, vorher: tag(2026, 4, 18), in: c)
        XCTAssertEqual(tage(p, c).count, 3)
    }

    func testLoeschenLaesstAndereInRuhe() throws {
        let c = try speicher(), p = bina(c), q = bina(c)
        Logbuch.warDa(p, typ: .hufschmied, am: tag(2026, 4, 20), in: c)
        Logbuch.warDa(q, typ: .hufschmied, am: tag(2026, 4, 20), in: c)
        Logbuch.loescheAlles(fuer: p.id, in: c)
        try c.save()
        XCTAssertEqual(tage(p, c).count, 0)
        XCTAssertEqual(tage(q, c).count, 2)
    }

    func testSicherungNimmtDasLogbuchMit() throws {
        let c = try speicher(), p = bina(c)
        Logbuch.warDa(p, typ: .hufschmied, am: tag(2026, 4, 20), in: c)
        try c.save()
        let daten = try HorseBackupService.exportieren(from: c)
        let ziel = try speicher()
        try HorseBackupService.importieren(daten, into: ziel)
        try HorseBackupService.importieren(daten, into: ziel)
        XCTAssertEqual(Logbuch.eintraege(fuer: p.id, in: ziel).count, 2, "Zweimal einlesen verdoppelt nichts")
    }
}
