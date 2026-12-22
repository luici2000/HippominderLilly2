//
//  FlowerTimerViewLCD.swift
//  Hippominder
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 31. Oktober 2026
//  Version: 1.0.0
//
//  Beschreibung: Classic-Modus - das LCD des Original-Geraets von 2006.
//
//  Gebaut nach docs/original_geraet/:
//  - fet430_1.c (Avisaro AG fuer Roboterwerk Hubrich, Rev 1.1):
//    Segment 1-12 sind die Rosenblaetter, "Rosen fangen bei 1 Uhr an".
//    Segment 13 setzt den Mittelpunkt, 14 loescht ihn. Beim Clear bleibt
//    der Kranz stehen (LCD[0] = 0x01), ist also immer sichtbar.
//    Bei Alarm blinkt nur die Glocke, nicht die Symbole.
//  - Detail_Display.jpg: Logo oben rechts, Symbole unter den Rosen,
//    Mittelpunkt erscheint nach Ablauf.
//
//  Geometrie geteilt mit der Glas-Variante (FlowerGeometry).
//

import SwiftUI

// LCDPalette und LCDRose liegen in Models/LCDRose.swift, damit auch die
// Uhr dieselbe Rose zeichnet (das Watch-Target nimmt nur WatchApp und Models).

// MARK: - Rose mit Symbol und Restzeit

struct LCDFlowerTimerView: View {
    let eventType: Horse.EventType
    let remainingDays: Int
    let interval: Int
    let nextDate: Date
    var roseSize: CGFloat = 86
    @ObservedObject private var settings = GlobalSettings.shared

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yyyy"
        return f
    }()

    var filledPetals: Int {
        FlowerGeometry.filledPetals(remainingDays: remainingDays, interval: interval)
    }

    var isExpired: Bool { remainingDays <= 0 }

    /// Abgelaufen zeigt das Geraet Alarm, keine Negativzahl.
    var formattedDays: String {
        if isExpired { return String(localized: "fällig") }
        if remainingDays == 1 { return "1 " + String(localized: "Tag") }
        return "\(remainingDays) " + String(localized: "Tage")
    }

    var body: some View {
        VStack(spacing: roseSize * 0.04) {
            LCDRose(
                filledPetals: filledPetals,
                isExpired: isExpired,
                size: roseSize,
                beleuchtet: settings.lcdBeleuchtet
            )

            // Symbol unter der Rose, links - so sitzt es auf dem Geraet. Der
            // Platz rechts daneben ist dort leer; hier steht die Restzeit,
            // wie eine Ziffernanzeige neben ihrem Symbol.
            // Blinkt bewusst nicht: laut Firmware blinkt bei Alarm nur die Glocke.
            HStack(alignment: .center, spacing: 0) {
                Image(eventType.symbol)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: roseSize * 0.28, height: roseSize * 0.28)
                    .foregroundStyle(LCDPalette.on)

                // Der Wurm ist so breit wie sein Rahmen - ohne Mindestabstand
                // stiess er an die Zahl
                Spacer(minLength: roseSize * 0.05)

                Text(formattedDays)
                    .font(.system(size: roseSize * 0.15, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(LCDPalette.on)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, roseSize * 0.02)

            // 0,92 statt 0,65: ein LCD-Segment ist an oder aus, ein halb
            // eingeschaltetes Datum gibt es am Geraet nicht - und bei
            // 0,65 war es auf Armlaenge nicht mehr zu lesen.
            Text(Self.dateFormatter.string(from: nextDate))
                .font(.system(size: roseSize * 0.12, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(LCDPalette.on.opacity(0.92))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, roseSize * 0.02)
        }
        // Symbol, Zahl und Datum bekommen die ganze Spalte, nicht nur die
        // Breite der Rose. Frueher waren sie auf die Rose eingeschnuert,
        // damit sie unter ihr stehen und nicht daneben - seit die Rosen
        // das Display fuellen, ist die Spalte ohnehin nur noch einen
        // Fingerbreit breiter als die Rose, und "171 Tage" muss nicht
        // mehr neben dem Symbol schrumpfen.
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Masse des Displays

/// Groesse der Rosen aus der Breite des Displays.
///
/// Fest 86 pt passten nur zufaellig auf ein schmales iPhone; auf iPad und
/// Mac standen drei kleine Rosen verloren in einer breiten Flaeche
/// (Mathias, 14.11.2026). Die Deckelung bei 124 pt holte diesen Fehler
/// aber zurueck: ab etwa 470 pt Displaybreite wuchsen die Rosen nicht
/// mehr mit, und auf dem iPad lagen sie wieder klein in der Flaeche.
/// Mathias am 3.12.2026: das Display ist schlecht lesbar, die Rosen
/// sollen es fast fuellen.
///
/// Am Geraetefoto (Detail_Display.jpg) ist eine Rose nur rund ein
/// Fuenftel der Displaybreite, mit viel Leerraum rechts unter dem Logo.
/// Davon weichen wir hier bewusst ab: auf dem Geraet stand das Display
/// vor einem, hier liegt es am anderen Ende eines Zimmers.
enum LCDPanelMasse {
    /// Drei Rosen plus schmale Zwischenraeume: Breite / 3,22. Der Spalt
    /// zwischen zwei Rosen ist damit knapp ein Fuenfzehntel einer Rose -
    /// sie stossen fast aneinander, die Flaeche ist genutzt. Auf ganze
    /// Punkte gerundet, sonst driftet der Blattkranz (siehe CLAUDE.md).
    static func rosenGroesse(fuerBreite breite: CGFloat) -> CGFloat {
        guard breite > 0 else { return 86 }
        return min(260, max(64, (breite / 3.22).rounded()))
    }

    /// Hoehe des Schriftzugs oben rechts
    static func logoHoehe(fuerBreite breite: CGFloat) -> CGFloat {
        guard breite > 0 else { return 16 }
        return min(24, max(14, (breite * 0.05).rounded()))
    }
}

// MARK: - Das Display

/// Haelt die drei Rosen auf der LCD-Flaeche, mit Logo und Alarmglocke.
struct LCDPanel<Content: View>: View {
    /// Blinkt, wenn mindestens ein Termin faellig ist
    let alarmActive: Bool
    /// Bekommt die Rosengroesse, die zur gemessenen Displaybreite passt
    @ViewBuilder var content: (CGFloat) -> Content

    @ObservedObject private var settings = GlobalSettings.shared
    @State private var bellOn = true
    /// Breite der Displayflaeche, gemessen
    @State private var breite: CGFloat = 0

    private var logoHoehe: CGFloat { LCDPanelMasse.logoHoehe(fuerBreite: breite) }
    private var licht: Bool { settings.lcdBeleuchtet }

    var body: some View {
        VStack(spacing: 8) {
            display
            lichtTaste
        }
    }

    /// Schaltet das Hintergrundlicht. Unter dem Gehaeuse, weil im Display
    /// jede Rose selbst eine Taste ist.
    private var lichtTaste: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) { settings.lcdBeleuchtet.toggle() }
        } label: {
            Label("Beleuchtung", systemImage: licht ? "lightbulb.fill" : "lightbulb")
                .font(.footnote.weight(.medium))
                .foregroundStyle(licht ? Color.primary : Color.secondary)
                .padding(.horizontal, 14)
                .frame(minHeight: 32)
                .background {
                    Capsule().fill(licht ? LCDPalette.lichtSchein.opacity(0.45) : Color.gray.opacity(0.12))
                }
                // Tippflaeche hoeher als die sichtbare Taste
                .padding(.vertical, 6)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(licht ? .isSelected : [])
        .accessibilityIdentifier("lcdLight")
    }

    private var display: some View {
        ZStack(alignment: .top) {
            // Displayflaeche
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: licht
                            ? [LCDPalette.lichtBase, LCDPalette.lichtBaseEdge]
                            : [LCDPalette.base, LCDPalette.baseEdge],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Kopfzeile: Glocke links, Schriftzug rechts - wie auf dem Geraet
            HStack {
                Image(systemName: "bell.fill")
                    .font(.system(size: logoHoehe * 0.7))
                    .foregroundStyle(LCDPalette.on)
                    .opacity(alarmActive ? (bellOn ? 1 : 0) : 0)

                Spacer()

                // Mathias' Original-Logo aus Assets.xcassets, nicht nachgebaut
                Image("hippominder_logo")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(height: logoHoehe)
                    .foregroundStyle(LCDPalette.on.opacity(0.85))
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            content(LCDPanelMasse.rosenGroesse(fuerBreite: breite))
                .padding(.top, logoHoehe + 12)
                .padding(.bottom, 12)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { breite = $0 }
        // Das Display liegt vertieft hinter einer Scheibe: der Rahmen wirft
        // oben links Schatten, unten rechts faellt Licht ein (-45 Grad).
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [.black.opacity(0.3), .clear, .white.opacity(0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.5
                )
                .blur(radius: 1.5)
                .padding(1)
        }
        // Schwacher Glanz der Scheibe
        .overlay {
            LinearGradient(
                colors: [.white.opacity(0.14), .clear, .clear],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.75, y: 0.7)
            )
            .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        // Gehaeuserahmen
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(LCDPalette.bezel, lineWidth: 2)
        }
        .padding(7)
        .background {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .fill(Color(white: 0.97))
                .overlay {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.1), lineWidth: 0.5)
                }
                .shadow(color: .black.opacity(0.18), radius: 6, x: 3.2, y: 3.2)
                // Licht strahlt nach allen Seiten, darum ohne Versatz
                .shadow(color: LCDPalette.lichtSchein.opacity(licht ? 0.7 : 0), radius: 14)
        }
        .onAppear { syncBell() }
        // Ohne das bliebe die Glocke haengen, wenn ein Termin erledigt oder
        // faellig wird waehrend die Ansicht offen ist
        .onChange(of: alarmActive) { _, _ in syncBell() }
    }

    private func syncBell() {
        guard alarmActive else {
            // Daueranimation anhalten: Wert ohne Animation zuruecksetzen
            withTransaction(Transaction(animation: nil)) { bellOn = true }
            return
        }
        withTransaction(Transaction(animation: nil)) { bellOn = true }
        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
            bellOn = false
        }
    }
}

// MARK: - Preview

#if DEBUG
#Preview("Classic LCD") {
    // Werte aus Horse.preview
    LCDPanel(alarmActive: true) { rose in
        HStack(alignment: .top, spacing: 0) {
            LCDFlowerTimerView(
                eventType: .hufschmied,
                remainingDays: 151,
                interval: 180,
                nextDate: Date().addingTimeInterval(151 * 86400),
                roseSize: rose
            )
            LCDFlowerTimerView(
                eventType: .impfung,
                remainingDays: 46,
                interval: 49,
                nextDate: Date().addingTimeInterval(46 * 86400),
                roseSize: rose
            )
            LCDFlowerTimerView(
                eventType: .wurmkur,
                remainingDays: 0,
                interval: 101,
                nextDate: Date(),
                roseSize: rose
            )
        }
    }
    .padding()
}
#endif
