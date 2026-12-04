//
//  licht-messen.swift
//  Hippominder — Werkzeuge
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 30. November 2026
//
//  Misst auf einem Foto der laufenden App, in welche Richtung die zwölf
//  Blütenblätter ihren Schatten werfen. Licht kommt aus −45°, von oben
//  links; alle Schatten müssen also nach unten rechts fallen.
//
//  Warum ein Werkzeug und nicht hinsehen: Bis zum 28.11.2026 warfen die
//  Blätter ihre Schatten in zwölf verschiedene Richtungen, das auf 6 Uhr
//  sogar nach oben — und über Monate ist es niemandem aufgefallen. Mit
//  Augenmaß sieht eine Blume schnell „irgendwie richtig“ aus.
//
//  Aufruf:
//    swift werkzeuge/licht-messen.swift <foto.png> <mitteX> <mitteY> <blumenbreite>
//
//  Die drei Zahlen in Bildpunkten des Fotos. Am genauesten über den
//  Glasstempel in der Mitte: Er ist 0,298 Blumenbreiten groß, seine
//  Kanten lassen sich im Helligkeitsverlauf scharf ablesen.
//  iPhone 17 im Simulator, Detailseite, Glas: Mitten bei x = 254,5 /
//  602,5 / 950,5, y = 1562, Breite 336.
//
//  Wie gemessen wird (Fassung vom 30.11.2026, am ersten echten Foto
//  korrigiert): nur ein schmales Band dicht um jedes Blatt, ohne die
//  Nachbarblätter und ohne den Stempel. Die erste Fassung suchte in einem
//  Umkreis von einer ganzen Blattlänge — dort liegen aber die leeren
//  Nachbarblätter (10 % Schwarz, also dunkler als der Grund) und der weiche
//  Schatten des Stempels. Sie meldete darum für das Blatt auf 6 Uhr
//  „nach oben“ (286°), obwohl der Schatten sichtbar unten rechts lag.
//
//  Gegenprobe: Der Stempel dreht nicht mit, sein Schatten steht fest auf
//  (1,6 | 1,6), also genau 45°. Weicht die Messung dort ab, stimmen Mitte
//  oder Breite nicht — dann ist auch der Rest nicht zu glauben.
//

import Foundation
import CoreGraphics
import ImageIO

// MARK: - Bild laden

func bildLaden(_ pfad: String) -> (breite: Int, hoehe: Int, grau: [Double])? {
    let url = URL(fileURLWithPath: pfad)
    guard let quelle = CGImageSourceCreateWithURL(url as CFURL, nil),
          let bild = CGImageSourceCreateImageAtIndex(quelle, 0, nil) else { return nil }

    let b = bild.width, h = bild.height
    var roh = [UInt8](repeating: 0, count: b * h * 4)
    guard let kontext = CGContext(
        data: &roh, width: b, height: h, bitsPerComponent: 8, bytesPerRow: b * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }
    kontext.draw(bild, in: CGRect(x: 0, y: 0, width: b, height: h))

    var grau = [Double](repeating: 0, count: b * h)
    for i in 0..<(b * h) {
        // Wahrgenommene Helligkeit, nicht der blanke Mittelwert
        grau[i] = (0.2126 * Double(roh[i*4]) + 0.7152 * Double(roh[i*4+1])
                   + 0.0722 * Double(roh[i*4+2])) / 255.0
    }
    return (b, h, grau)
}

// MARK: - Geometrie, wie in Models/FlowerGeometry.swift

let anteilBlattbreite = 0.117
let anteilBlattlaenge = 0.255
let anteilRadius      = 0.363
let anteilStempel     = 0.298
let blaetter          = 12

// Messband: Der Schatten ist 1 pt versetzt und 1,5 pt weich, das sind auf
// einer 112-pt-Blume etwa 0,6 % und 2,7 % der Breite. Innen bleibt Abstand
// zur hellen Kante, aussen endet das Band, bevor der Nachbar beginnt.
let anteilBandInnen   = 0.006
let anteilBandAussen  = 0.027

// MARK: - Messung

/// Abstand eines Punktes zum Rand einer Kapsel (negativ: im Blatt).
/// Die Kapsel liegt radial, ihre Achse zeigt von der Blumenmitte weg.
func kapselAbstand(_ x: Double, _ y: Double,
                   mx: Double, my: Double, winkel: Double,
                   bw: Double, bl: Double) -> Double {
    let r = winkel * .pi / 180
    let dx = x - mx, dy = y - my
    let quer   = dx * cos(r) + dy * sin(r)
    let laengs = dx * sin(r) - dy * cos(r)
    let ueberstand = max(0, abs(laengs) - (bl / 2 - bw / 2))
    return (quer * quer + ueberstand * ueberstand).squareRoot() - bw / 2
}

/// Schwerpunkt der Abdunklung in einer Punktmenge, bezogen auf (ox, oy).
/// Grund ist der Median der Punkte selbst — so stört ein Verlauf im
/// Hintergrund nicht, und es braucht keinen Wert von ausserhalb.
func dunkelSchwerpunkt(_ punkte: [(x: Double, y: Double, wert: Double)],
                       ox: Double, oy: Double) -> Double? {
    guard !punkte.isEmpty else { return nil }
    let sortiert = punkte.map(\.wert).sorted()
    let grund = sortiert[sortiert.count / 2]
    var sx = 0.0, sy = 0.0, masse = 0.0
    for p in punkte where p.wert < grund {
        let gewicht = grund - p.wert
        sx += gewicht * (p.x - ox)
        sy += gewicht * (p.y - oy)
        masse += gewicht
    }
    guard masse > 0 else { return nil }
    var richtung = atan2(sy, sx) * 180 / .pi
    if richtung < 0 { richtung += 360 }
    return richtung
}

// MARK: - Hauptteil

let args = CommandLine.arguments
guard args.count == 5,
      let mitteX = Double(args[2]), let mitteY = Double(args[3]),
      let groesse = Double(args[4]) else {
    print("""
    Aufruf: swift werkzeuge/licht-messen.swift <foto.png> <mitteX> <mitteY> <blumenbreite>

    Alle Zahlen in Bildpunkten des Fotos. Der Stempel in der Mitte ist
    0,298 Blumenbreiten gross - seine Kanten ergeben Mitte und Breite.
    """)
    exit(2)
}

guard let bild = bildLaden(args[1]) else {
    print("Bild liess sich nicht lesen: \(args[1])")
    exit(1)
}

let bw = groesse * anteilBlattbreite
let bl = groesse * anteilBlattlaenge
let rad = groesse * anteilRadius
let stempelRadius = groesse * anteilStempel / 2
let bandInnen = max(1.5, groesse * anteilBandInnen)
let bandAussen = max(bandInnen + 3, groesse * anteilBandAussen)

func blattMitte(_ i: Int) -> (x: Double, y: Double, winkel: Double) {
    let winkel = Double(i + 1) * 30      // Index 0 liegt auf 1 Uhr
    let r = winkel * .pi / 180
    return (mitteX + rad * sin(r), mitteY - rad * cos(r), winkel)
}

func wert(_ x: Int, _ y: Int) -> Double? {
    guard x >= 0, y >= 0, x < bild.breite, y < bild.hoehe else { return nil }
    return bild.grau[y * bild.breite + x]
}

print("Licht aus -45 Grad: jeder Schatten muss bei 45 Grad liegen (unten rechts).")
print(String(format: "Messband %.1f bis %.1f Bildpunkte um jedes Blatt.\n", bandInnen, bandAussen))
print(String(format: "%5@ %8@ %12@ %10@", "Blatt" as NSString, "Winkel" as NSString,
             "Schatten" as NSString, "Abweichung" as NSString))

var abweichungen: [Double] = []
var sinSum = 0.0, cosSum = 0.0
for i in 0..<blaetter {
    let m = blattMitte(i)
    var punkte: [(x: Double, y: Double, wert: Double)] = []
    let reichweite = Int(bl / 2 + bandAussen + 2)
    for y in (Int(m.y) - reichweite)...(Int(m.y) + reichweite) {
        for x in (Int(m.x) - reichweite)...(Int(m.x) + reichweite) {
            let fx = Double(x), fy = Double(y)
            let d = kapselAbstand(fx, fy, mx: m.x, my: m.y, winkel: m.winkel, bw: bw, bl: bl)
            guard d >= bandInnen, d <= bandAussen else { continue }
            // Nachbarblätter samt ihrem eigenen Schattensaum aussparen
            var frei = true
            for j in 0..<blaetter where j != i {
                let n = blattMitte(j)
                if kapselAbstand(fx, fy, mx: n.x, my: n.y, winkel: n.winkel, bw: bw, bl: bl)
                    < bandAussen + 2 { frei = false; break }
            }
            // Den weichen Hof des Stempels ebenso
            let zurMitte = ((fx - mitteX) * (fx - mitteX) + (fy - mitteY) * (fy - mitteY)).squareRoot()
            if zurMitte < stempelRadius + 6 * bandInnen { frei = false }
            if frei, let w = wert(x, y) { punkte.append((fx, fy, w)) }
        }
    }
    guard let richtung = dunkelSchwerpunkt(punkte, ox: m.x, oy: m.y) else {
        print(String(format: "%5d %7.0f°  kein Schatten messbar", i + 1, m.winkel))
        continue
    }
    var abw = abs((richtung - 45).truncatingRemainder(dividingBy: 360))
    if abw > 180 { abw = 360 - abw }
    abweichungen.append(abw)
    sinSum += sin(richtung * .pi / 180)
    cosSum += cos(richtung * .pi / 180)
    print(String(format: "%5d %7.0f° %11.0f° %9.0f°", i + 1, m.winkel, richtung, abw))
}

guard !abweichungen.isEmpty else {
    print("\nNichts messbar. Stimmen Mitte und Breite?")
    exit(1)
}

// Gegenprobe am Stempel: Ring knapp ausserhalb, fester Schatten bei 45°
var ring: [(x: Double, y: Double, wert: Double)] = []
let r0 = stempelRadius + bandInnen, r1 = stempelRadius + 2 * bandAussen
for y in Int(mitteY - r1)...Int(mitteY + r1) {
    for x in Int(mitteX - r1)...Int(mitteX + r1) {
        let fx = Double(x), fy = Double(y)
        let r = ((fx - mitteX) * (fx - mitteX) + (fy - mitteY) * (fy - mitteY)).squareRoot()
        if r >= r0, r <= r1, let w = wert(x, y) { ring.append((fx, fy, w)) }
    }
}
let stempelRichtung = dunkelSchwerpunkt(ring, ox: mitteX, oy: mitteY)

let mittel = abweichungen.reduce(0, +) / Double(abweichungen.count)
let schlechteste = abweichungen.max() ?? 0
let laenge = (sinSum * sinSum + cosSum * cosSum).squareRoot() / Double(abweichungen.count)
let streuung = laenge > 0 ? (-2 * log(laenge)).squareRoot() * 180 / .pi : 360
var mittelRichtung = atan2(sinSum, cosSum) * 180 / .pi
if mittelRichtung < 0 { mittelRichtung += 360 }

print(String(format: "\nMittlere Richtung %.0f Grad (Soll 45).", mittelRichtung))
print(String(format: "Mittlere Abweichung %.0f Grad, schlechteste %.0f Grad.", mittel, schlechteste))
print(String(format: "Streuung der Richtungen: %.0f Grad.", streuung))
if let s = stempelRichtung {
    print(String(format: "Gegenprobe Stempel (fest 45 Grad): gemessen %.0f Grad.", s))
}
print("""

Zur Einordnung, aus der Nachstellung vom 28.11.2026:
  vorher  Streuung 127 Grad  - das Licht wanderte mit jedem Blatt mit
  nachher Streuung   9 Grad  - eine Lampe
Mathias' eigene Icon-Composer-Vorlage liegt bei 24 Grad.
Erstes echtes Simulatorfoto (30.11.2026): Streuung 10 bis 12 Grad.
""")

var stempelStimmt = true
if let s = stempelRichtung {
    var d = abs(s - 45); if d > 180 { d = 360 - d }
    stempelStimmt = d <= 15
}
if !stempelStimmt {
    print("Urteil: Nicht verwertbar - schon der Stempel misst daneben. Mitte und Breite pruefen.")
} else if streuung <= 40 {
    print("Urteil: Eine Lampe. Das Licht kommt aus einer Richtung.")
} else if streuung <= 80 {
    print("Urteil: Uneinheitlich. Bitte genauer hinsehen.")
} else {
    print("Urteil: Das Licht wandert mit den Blaettern. So sah es vor der Korrektur aus.")
}
