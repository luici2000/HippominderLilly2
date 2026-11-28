//
//  LichtTests.swift
//  HippominderLilly2Tests
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 28. November 2026
//
//  Beschreibung: Prueft, dass das Licht aus einer Richtung kommt.
//
//  In CLAUDE.md steht seit Anfang an: Lichteinfall ueberall -45 Grad, von
//  oben links. Aufgeschrieben war aber nur die Regel fuer den Glanz, und
//  zwei andere lichtabhaengige Dinge hatten sie verloren - der Schattenwurf
//  und die helle Kante drehten mit dem Blatt mit. Beim Blatt auf 6 Uhr fiel
//  der Schatten dadurch nach *oben*.
//
//  Ob das Glas am Ende schoen aussieht, entscheidet das Geraet. Ob das
//  Licht aus einer Richtung kommt, entscheidet diese Datei - und zwar bei
//  jedem Build, nicht beim Hinsehen.
//

import XCTest
import SwiftUI
@testable import Hippominder

final class LichtTests: XCTestCase {

    /// -45 Grad, also von oben links. Der Schatten faellt entgegengesetzt:
    /// nach unten rechts. In Bildschirmkoordinaten zeigt y nach unten,
    /// beide Anteile sind darum positiv und gleich gross.
    private let weltX = CGFloat(cos(Double.pi / 4))
    private let weltY = CGFloat(sin(Double.pi / 4))

    /// Dreht einen Versatz vorwaerts, so wie es der Blumenkranz mit dem
    /// fertig gezeichneten Blatt tut.
    private func gedreht(_ x: CGFloat, _ y: CGFloat, um winkel: Double) -> (x: CGFloat, y: CGFloat) {
        let r = winkel * .pi / 180
        return (x * cos(r) - y * sin(r), x * sin(r) + y * cos(r))
    }

    // MARK: - Der eigentliche Beweis

    func testAlleZwoelfSchattenFallenInDieselbeRichtung() {
        for index in 0..<FlowerGeometry.petalCount {
            let winkel = FlowerGeometry.angle(for: index)

            // Was GlassPetal im Koordinatensystem des Blattes einsetzt ...
            let lokalX = GlassPetal.schattenX(winkel, laenge: 1)
            let lokalY = GlassPetal.schattenY(winkel, laenge: 1)

            // ... und was daraus wird, sobald der Kranz das Blatt dreht
            let welt = gedreht(lokalX, lokalY, um: winkel)

            XCTAssertEqual(welt.x, weltX, accuracy: 0.0001,
                           "Blatt \(index + 1) (\(Int(winkel))°) wirft seitlich in die falsche Richtung")
            XCTAssertEqual(welt.y, weltY, accuracy: 0.0001,
                           "Blatt \(index + 1) (\(Int(winkel))°) wirft senkrecht in die falsche Richtung")
        }
    }

    func testSchattenBleibtGleichLang() {
        // Die Drehung darf die Laenge nicht veraendern - sonst waere das
        // Blatt auf 3 Uhr naeher an der Lampe als das auf 12 Uhr.
        for laenge in [CGFloat(1), 1.6, 2.5] {
            for index in 0..<FlowerGeometry.petalCount {
                let winkel = FlowerGeometry.angle(for: index)
                let x = GlassPetal.schattenX(winkel, laenge: laenge)
                let y = GlassPetal.schattenY(winkel, laenge: laenge)
                XCTAssertEqual(sqrt(x * x + y * y), laenge, accuracy: 0.0001,
                               "Blatt \(index + 1) bei Laenge \(laenge)")
            }
        }
    }

    func testBlattAufSechsUhrSchiebtSeinenSchattenOertlichNachOben() {
        // Das ist die Stelle, an der es vorher kippte, und sie sieht im
        // Quelltext falsch aus: oertlich zeigt der Versatz nach oben links.
        // Genau deshalb landet er nach der 180-Grad-Drehung unten rechts.
        let winkel = 180.0
        XCTAssertLessThan(GlassPetal.schattenX(winkel, laenge: 1), 0)
        XCTAssertLessThan(GlassPetal.schattenY(winkel, laenge: 1), 0)

        let welt = gedreht(GlassPetal.schattenX(winkel, laenge: 1),
                           GlassPetal.schattenY(winkel, laenge: 1),
                           um: winkel)
        XCTAssertGreaterThan(welt.x, 0, "nach der Drehung muss er nach rechts zeigen")
        XCTAssertGreaterThan(welt.y, 0, "nach der Drehung muss er nach unten zeigen")
    }

    func testEinFesterVersatzWaereFalsch() {
        // Haelt fest, warum die Rechnung ueberhaupt noetig ist: der frueher
        // benutzte feste Versatz (0, 1) zeigt beim Blatt auf 6 Uhr nach oben.
        let welt = gedreht(0, 1, um: 180)
        XCTAssertLessThan(welt.y, 0, "Ein fester Versatz kippt - das war der Fehler")
    }

    // MARK: - Das Blatt auf 12 Uhr ist der Sonderfall

    func testUngedrehtesBlattNimmtDieWeltrichtungUnveraendert() {
        // Winkel 360 Grad ist dasselbe wie 0: hier muss oertlich und in der
        // Welt dasselbe herauskommen.
        let winkel = FlowerGeometry.angle(for: 11)
        XCTAssertEqual(winkel, 360)
        XCTAssertEqual(GlassPetal.schattenX(winkel, laenge: 1), weltX, accuracy: 0.0001)
        XCTAssertEqual(GlassPetal.schattenY(winkel, laenge: 1), weltY, accuracy: 0.0001)
    }
}
