//
//  WatchGlassFlower.swift
//  Hippominder Watch App
//
//  Die Glasblume vom iPhone (FlowerTimerViewGlass) fuer die Uhr: getoentes
//  Milchglas, Glanz gegenrotiert, damit das Licht fuer alle Blaetter aus
//  -45 Grad (oben links) kommt. Masse aus FlowerGeometry, nichts kopiert.
//  Die Farbe waehlt man auf der Uhr (WatchStil); bis dahin gilt die
//  Glasfarbe vom iPhone, die mit dem Datensatz kommt (WatchSyncReceiver).
//

import SwiftUI

enum WatchGlas {
    static let tintKey = "glassTint"

    /// Die Milchglasscheibe, aber als ruhige Fuellung statt als `Material`.
    ///
    /// Warum nicht `.ultraThinMaterial` wie am iPhone: ein Material rechnet
    /// bei jedem Bild aus, was dahinterliegt, und verwischt es. Auf der Uhr
    /// liegt dahinter aber nichts als Schwarz — kein Pferdefoto, kein
    /// Hintergrund. Es verwischt also Schwarz, zwoelfmal pro Blume, bei
    /// jedem Dreh an der Krone neu. Das kostete merklich Akku und sah
    /// dabei aus wie diese Flaeche hier.
    static let scheibe = Color.white.opacity(0.17)

    /// Glasfarbe des iPhones; bis zum ersten Abgleich das Hellblau
    static var tint: Color {
        if let a = UserDefaults.standard.array(forKey: tintKey) as? [Double], a.count == 3 {
            return Color(red: a[0], green: a[1], blue: a[2])
        }
        return Color(red: 0.34, green: 0.62, blue: 0.94)
    }
}

struct WatchGlassPetal: View {
    let angle: Double
    let isFilled: Bool
    let tint: Color

    var body: some View {
        if isFilled {
            Capsule()
                .fill(WatchGlas.scheibe)
                .overlay { Capsule().fill(tint.opacity(0.85)) }
                .overlay { specular(strength: 0.6) }
                .overlay { kante(hell: 0.6, dunkel: 0.2) }
                // Kein Schatten je Blatt: zwoelf Schatten sind zwoelf eigene
                // Zeichendurchgaenge. Der helle Rand oben links setzt das
                // Blatt auch so ab.
        } else {
            Capsule()
                .fill(.white.opacity(0.06))
                .overlay { specular(strength: 0.3) }
                .overlay { kante(hell: 0.55, dunkel: 0.2) }
        }
    }

    private func specular(strength: Double) -> some View {
        LinearGradient(
            colors: [.white.opacity(strength), .white.opacity(strength * 0.18), .clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .rotationEffect(.degrees(-angle))
        .scaleEffect(2.6)
        .clipShape(Capsule())
    }

    /// Die helle Kante gehoert dorthin, wo das Blatt dem Licht zugewandt ist.
    ///
    /// Vorher lief der Verlauf fest von oben links nach unten rechts - aber
    /// im Koordinatensystem des Blattes, und das dreht mit. Beim Blatt auf
    /// 6 Uhr sass die helle Kante damit unten rechts, auf der Schattenseite.
    /// Gegenrotiert wie der Glanz liegt sie bei allen zwoelf gleich.
    private func kante(hell: Double, dunkel: Double) -> some View {
        LinearGradient(
            colors: [.white.opacity(hell), .white.opacity(dunkel)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .rotationEffect(.degrees(-angle))
        .scaleEffect(2.6)
        .mask { Capsule().strokeBorder(lineWidth: 1) }
    }
}

struct WatchGlassStamp: View {
    let tint: Color
    let symbol: String
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(WatchGlas.scheibe)
            Circle().fill(tint.opacity(0.58))
            Circle().fill(
                LinearGradient(
                    colors: [.white.opacity(0.3), .clear, .black.opacity(0.22)],
                    startPoint: UnitPoint(x: 0.2, y: 0.1),
                    endPoint: UnitPoint(x: 0.88, y: 0.95)
                )
            )
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.9), .clear],
                        center: .center, startRadius: 0, endRadius: size * 0.28
                    )
                )
                .frame(width: size * 0.44, height: size * 0.24)
                .rotationEffect(.degrees(-45))
                .offset(x: -size * 0.17, y: -size * 0.19)
            Circle().strokeBorder(
                LinearGradient(
                    colors: [.white.opacity(0.68), .white.opacity(0.18)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
            // Template-Asset: ohne ausdrueckliche Farbe erschiene es in Akzentfarbe
            Image(symbol)
                .resizable()
                .scaledToFit()
                .foregroundStyle(.black)
                .frame(width: size * 0.5, height: size * 0.5)
                .shadow(color: .black.opacity(0.45), radius: 1.5, x: 0.7, y: 0.7)
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.3), radius: 3, x: 1.2, y: 1.2)
    }
}

struct WatchGlassFlower: View {
    let filledPetals: Int
    let isExpired: Bool
    let symbol: String
    var tint: Color = WatchGlas.tint
    var size: CGFloat = 100

    private var petalWidth: CGFloat { size * FlowerGeometry.petalWidth }
    private var petalLength: CGFloat { size * FlowerGeometry.petalLength }
    private var radialDistance: CGFloat { size * FlowerGeometry.radialDistance }
    private var stampSize: CGFloat { size * FlowerGeometry.stampDiameter }

    var body: some View {
        ZStack {
            ForEach(0..<FlowerGeometry.petalCount, id: \.self) { index in
                let angle = FlowerGeometry.angle(for: index)
                WatchGlassPetal(angle: angle, isFilled: index < filledPetals, tint: isExpired ? .red : tint)
                    .frame(width: petalWidth, height: petalLength)
                    .offset(y: -radialDistance)
                    .rotationEffect(.degrees(angle))
            }
            WatchGlassStamp(tint: isExpired ? .red : tint, symbol: symbol, size: stampSize)
        }
        .frame(width: size, height: size)
    }
}

/// Glastaste wie auf dem iPhone, fuer Minus und Plus
struct WatchGlassKey: View {
    let symbol: String
    var tint: Color = WatchGlas.tint
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(WatchGlas.scheibe)
                    .overlay { RoundedRectangle(cornerRadius: 9, style: .continuous).fill(tint.opacity(0.62)) }
                    .overlay {
                        RoundedRectangle(cornerRadius: 9, style: .continuous).fill(
                            LinearGradient(
                                colors: [.white.opacity(0.55), .clear, .black.opacity(0.1)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(
                            LinearGradient(colors: [.white.opacity(0.85), .white.opacity(0.2)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                    }
                Circle()
                    .fill(.white.opacity(0.88))
                    .frame(width: 20, height: 20)
                    .overlay {
                        Image(systemName: symbol)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(tint)
                    }
                    .shadow(color: .black.opacity(0.25), radius: 1.5, x: 1, y: 1)
            }
            .frame(width: 36, height: 34)
        }
        .buttonStyle(.plain)
    }
}
