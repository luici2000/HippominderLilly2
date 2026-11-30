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
//  Die drei Zahlen in Bildpunkten des Fotos. Am einfachsten in der
//  Vorschau ablesen: Werkzeuge → Auswahl über die Blume ziehen, die
//  Infoleiste zeigt Ursprung und Größe.
//
//  Ausgabe: je Blatt die gemessene Schattenrichtung und die Abweichung
//  von 45°, dazu ein Urteil am Ende.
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
let blaetter          = 12

// MARK: - Messung

/// Schwerpunkt der dunklen Stellen rings um ein Blatt, ohne das Blatt selbst.
func schattenrichtung(grau: [Double], breite: Int, hoehe: Int,
                      mx: Double, my: Double, winkel: Double,
                      bw: Double, bl: Double, grund: Double) -> (richtung: Double, masse: Double) {
    let r = winkel * .pi / 180
    let suchRadius = max(bw, bl)          // großzügig: der Schatten hängt am Blatt
    var sx = 0.0, sy = 0.0, masse = 0.0

    let x0 = max(0, Int(mx - suchRadius)), x1 = min(breite - 1, Int(mx + suchRadius))
    let y0 = max(0, Int(my - suchRadius)), y1 = min(hoehe - 1, Int(my + suchRadius))
    guard x0 < x1, y0 < y1 else { return (0, 0) }

    for y in y0...y1 {
        for x in x0...x1 {
            let dx = Double(x) - mx, dy = Double(y) - my
            // In die Blattachse drehen: liegt der Punkt in der Kapsel?
            let lx = dx * cos(-r) - dy * sin(-r)
            let ly = dx * sin(-r) + dy * cos(-r)
            if abs(lx) <= bw / 2 + 1 && abs(ly) <= bl / 2 + 1 { continue }

            let wert = grau[y * breite + x]
            guard wert < grund - 0.02 else { continue }   // heller als der Grund: kein Schatten
            let gewicht = grund - wert
            sx += gewicht * dx
            sy += gewicht * dy
            masse += gewicht
        }
    }
    guard masse > 0 else { return (0, 0) }
    var richtung = atan2(sy / masse, sx / masse) * 180 / .pi
    if richtung < 0 { richtung += 360 }
    return (richtung, masse)
}

// MARK: - Hauptteil

let args = CommandLine.arguments
guard args.count == 5,
      let mitteX = Double(args[2]), let mitteY = Double(args[3]),
      let groesse = Double(args[4]) else {
    print("""
    Aufruf: swift werkzeuge/licht-messen.swift <foto.png> <mitteX> <mitteY> <blumenbreite>

    Alle Zahlen in Bildpunkten des Fotos. In der Vorschau ablesen:
    Auswahl über die Blume ziehen, die Infoleiste zeigt Ursprung und Groesse.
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

// Grundhelligkeit: der Ring knapp ausserhalb der Blume, median-artig
var umgebung: [Double] = []
for g in stride(from: 0.0, to: 360.0, by: 5.0) {
    let r = g * .pi / 180
    let x = Int(mitteX + (rad + bl * 0.9) * cos(r))
    let y = Int(mitteY + (rad + bl * 0.9) * sin(r))
    if x >= 0 && y >= 0 && x < bild.breite && y < bild.hoehe {
        umgebung.append(bild.grau[y * bild.breite + x])
    }
}
guard !umgebung.isEmpty else { print("Blume liegt ausserhalb des Bildes."); exit(1) }
umgebung.sort()
let grund = umgebung[umgebung.count / 2]

print("Licht aus -45 Grad: jeder Schatten muss bei 45 Grad liegen (unten rechts).")
print(String(format: "Grundhelligkeit um die Blume: %.3f\n", grund))
print(String(format: "%5@ %8@ %12@ %10@", "Blatt" as NSString, "Winkel" as NSString,
             "Schatten" as NSString, "Abweichung" as NSString))

var abweichungen: [Double] = []
var sinSum = 0.0, cosSum = 0.0
for i in 0..<blaetter {
    let winkel = Double(i + 1) * 30
    let r = winkel * .pi / 180
    let mx = mitteX + rad * sin(r)
    let my = mitteY - rad * cos(r)
    let (richtung, masse) = schattenrichtung(grau: bild.grau, breite: bild.breite,
                                             hoehe: bild.hoehe, mx: mx, my: my,
                                             winkel: winkel, bw: bw, bl: bl, grund: grund)
    if masse <= 0 {
        print(String(format: "%5d %7.0f°  kein Schatten messbar", i + 1, winkel))
        continue
    }
    var abw = abs((richtung - 45).truncatingRemainder(dividingBy: 360))
    if abw > 180 { abw = 360 - abw }
    abweichungen.append(abw)
    sinSum += sin(richtung * .pi / 180)
    cosSum += cos(richtung * .pi / 180)
    print(String(format: "%5d %7.0f° %11.0f° %9.0f°", i + 1, winkel, richtung, abw))
}

guard !abweichungen.isEmpty else {
    print("\nNichts messbar. Stimmen Mitte und Breite? Ist der Hintergrund zu unruhig?")
    exit(1)
}

let mittel = abweichungen.reduce(0, +) / Double(abweichungen.count)
let schlechteste = abweichungen.max() ?? 0
let laenge = (sinSum * sinSum + cosSum * cosSum).squareRoot() / Double(abweichungen.count)
let streuung = laenge > 0 ? (-2 * log(laenge)).squareRoot() * 180 / .pi : 360

print(String(format: "\nMittlere Abweichung %.0f Grad, schlechteste %.0f Grad.", mittel, schlechteste))
print(String(format: "Streuung der Richtungen: %.0f Grad.", streuung))
print("""

Zur Einordnung, aus der Nachstellung vom 28.11.2026:
  vorher  Streuung 127 Grad  - das Licht wanderte mit jedem Blatt mit
  nachher Streuung   9 Grad  - eine Lampe
Mathias' eigene Icon-Composer-Vorlage liegt bei 24 Grad.
""")

if streuung <= 40 {
    print("Urteil: Eine Lampe. Das Licht kommt aus einer Richtung.")
} else if streuung <= 80 {
    print("Urteil: Uneinheitlich. Bitte genauer hinsehen - Mitte und Breite richtig?")
} else {
    print("Urteil: Das Licht wandert mit den Blaettern. So sah es vor der Korrektur aus.")
}
