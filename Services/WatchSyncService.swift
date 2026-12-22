//
//  WatchSyncService.swift
//  Hippominder
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 16. Februar 2026
//  Version: 1.0.0
//
//  Beschreibung: Sendet Pferdedaten vom iPhone zur Apple Watch via WatchConnectivity
//

#if os(iOS)
import Foundation
import WatchConnectivity
import SwiftData

@MainActor
class WatchSyncService: NSObject, ObservableObject {
    static let shared = WatchSyncService()

    private var modelContainer: ModelContainer?

    private override init() {
        super.init()
    }

    func configure(with container: ModelContainer) {
        self.modelContainer = container
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Unterschrift des zuletzt gesendeten Standes - ohne Zeitstempel
    private var zuletztGesendet: String?

    func syncToWatch() {
        guard WCSession.default.activationState == .activated else { return }
        guard let payload = aktuellerDatensatz() else { return }

        // Nur senden, wenn sich wirklich etwas geaendert hat.
        //
        // Elf Stellen rufen syncToWatch auf, darunter
        // sessionReachabilityDidChange - und das feuert jedes Mal, wenn die
        // Uhr in Reichweite kommt oder sie verliert: beim Sperren des
        // iPhones, beim Wechsel zwischen Bluetooth und WLAN, beim Gang
        // durchs Haus. Dutzende Male am Tag ging so derselbe unveraenderte
        // Datensatz raus und weckte die Uhr. Mathias meldete am 1.12.2026,
        // dass seine Ultra 3 zu schnell leer wird.
        //
        // Der Zeitstempel im Paket machte es schlimmer: Er aenderte sich bei
        // jedem Aufruf, also hielt auch updateApplicationContext jede
        // Sendung fuer neu und uebertrug sie wirklich.
        let unterschrift = Self.unterschrift(von: payload)
        guard unterschrift != zuletztGesendet else { return }
        zuletztGesendet = unterschrift

        // applicationContext for guaranteed delivery
        try? WCSession.default.updateApplicationContext(payload)

        // sendMessage for real-time if reachable
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: nil)
        }
    }

    /// Erzwingt die naechste Sendung, auch wenn sich nichts geaendert hat.
    /// Noetig, wenn die Uhr ihren Stand verloren haben koennte - neue Uhr,
    /// neu installierte App, oder sie fragt von sich aus nach.
    private func sendeStandNeu() {
        zuletztGesendet = nil
        syncToWatch()
    }

    /// Alles ausser dem Zeitstempel, in fester Reihenfolge. Zwei gleiche
    /// Staende ergeben dieselbe Zeichenkette.
    private static func unterschrift(von payload: [String: Any]) -> String {
        var ohneZeit = payload
        ohneZeit.removeValue(forKey: "timestamp")
        guard let daten = try? JSONSerialization.data(
            withJSONObject: ohneZeit, options: [.sortedKeys]
        ) else {
            // Nicht serialisierbar: dann lieber senden als verschlucken
            return UUID().uuidString
        }
        return String(decoding: daten, as: UTF8.self)
    }

    /// Alle Pferde samt Glasfarbe und Darstellung, so wie die Uhr sie
    /// erwartet. Geht als applicationContext raus und als Antwort, wenn die
    /// Uhr selbst danach fragt.
    private func aktuellerDatensatz() -> [String: Any]? {
        guard let container = modelContainer else { return nil }
        let context = container.mainContext
        let descriptor = FetchDescriptor<Horse>()
        guard let horses = try? context.fetch(descriptor) else { return nil }
        // Beim Start ist der iCloud-Bestand oft noch nicht geladen, dann
        // ist die Liste kurz leer. Eine leere Liste darf nicht raus: die Uhr
        // nahm sie fuer bare Muenze und loeschte alle Pferde (11.11.2026).
        // Wird das letzte Pferd wirklich geloescht, bleibt es auf der Uhr
        // stehen, bis das naechste kommt - das ist der kleinere Schaden.
        guard !horses.isEmpty else { return nil }

        let horseData: [[String: Any]] = horses.map { horse in
            [
                "id": horse.id.uuidString,
                "name": horse.name,
                "hufschmiedIntervall": horse.hufschmiedIntervall,
                "impfungIntervall": horse.impfungIntervall,
                "wurmkurIntervall": horse.wurmkurIntervall,
                "letzterHufschmiedTermin": horse.letzterHufschmiedTermin.timeIntervalSince1970,
                "letzterImpfungTermin": horse.letzterImpfungTermin.timeIntervalSince1970,
                "letzterWurmkurTermin": horse.letzterWurmkurTermin.timeIntervalSince1970,
                "benachrichtigungTageVorher": horse.benachrichtigungTageVorher
            ]
        }

        // Glasfarbe und Darstellung mitschicken, damit die Uhr dieselbe
        // Glasblume zeigt wie das iPhone
        let settings = GlobalSettings.shared
        // Kein "designMode" mehr: Die Uhr stellt ihre Darstellung seit
        // 25.11.2026 selbst ein und wirft den Wert weg. Mitgeschickt stand er
        // aber in der Unterschrift - jedes Umschalten zwischen Glas, Classic
        // und Blume auf dem iPhone funkte also den vollen Datensatz zur Uhr
        // und weckte sie, fuer etwas, das sie gar nicht liest.
        let payload: [String: Any] = [
            "horses": horseData,
            "glassTint": [settings.glassTintRed, settings.glassTintGreen, settings.glassTintBlue],
            "timestamp": Date().timeIntervalSince1970
        ]
        return payload
    }

    // MARK: - Rueckmeldung von der Uhr

    /// Kennzeichnet Rueckmeldungen der Uhr (siehe WatchSyncReceiver)
    private static let actionKey = "action"
    private static let actionTerminErledigt = "terminErledigt"
    private static let actionIntervallGeaendert = "intervallGeaendert"
    /// Die Uhr hat keine Pferde (frisch installiert) und bittet um den Stand
    private static let actionBitteDaten = "bitteDaten"

    /// Traegt einen auf der Uhr abgehakten Termin oder ein dort geaendertes
    /// Intervall ein und spiegelt den neuen Stand zurueck, damit beide
    /// Geraete uebereinstimmen.
    fileprivate func verarbeiteUhrMeldung(_ payload: [String: Any]) {
        guard let action = payload[Self.actionKey] as? String,
              let container = modelContainer,
              let idString = payload["horseID"] as? String,
              let uuid = UUID(uuidString: idString),
              let typRaw = payload["eventType"] as? String,
              let eventType = Horse.EventType(rawValue: typRaw)
        else { return }

        let context = container.mainContext
        let descriptor = FetchDescriptor<Horse>(predicate: #Predicate { $0.id == uuid })
        guard let horse = try? context.fetch(descriptor).first else { return }

        switch action {
        case Self.actionTerminErledigt:
            guard let stamp = payload["datum"] as? TimeInterval else { return }
            let datum = Date(timeIntervalSince1970: stamp)
            Logbuch.warDa(horse, typ: eventType, am: datum, in: context)
            horse.setzeTermin(datum, fuer: eventType)
        case Self.actionIntervallGeaendert:
            guard let intervall = payload["intervall"] as? Int else { return }
            horse.setzeIntervall(max(1, intervall), fuer: eventType)
        default:
            return
        }
        try? context.save()

        NotificationService.shared.scheduleAllNotifications(for: horse)
        NotificationService.shared.updateBadge(using: context)
        syncToWatch()
    }
}

// MARK: - WCSessionDelegate

extension WatchSyncService: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if activationState == .activated {
            Task { @MainActor in
                self.syncToWatch()
            }
        }
    }

    /// Sofortmeldung, wenn die Uhr gerade erreichbar ist
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        Task { @MainActor in
            if message[Self.actionKey] as? String == Self.actionBitteDaten {
                // Die Uhr fragt, weil ihr Speicher leer ist. Hier darf die
                // Sparregel nicht greifen, sonst bekaeme sie nichts.
                self.sendeStandNeu()
            } else {
                self.verarbeiteUhrMeldung(message)
            }
        }
    }

    /// Die Uhr fragt nach den Pferden und wartet auf die Antwort - so kommt
    /// der Stand auch dann an, wenn der applicationContext vor einer
    /// Neuinstallation der Watch-App abgeschickt wurde und mit ihr verloren
    /// ging. Am 11.11.2026 stand die Uhr genau deshalb ohne Pferde da.
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        Task { @MainActor in
            if message[Self.actionKey] as? String == Self.actionBitteDaten {
                replyHandler(self.aktuellerDatensatz() ?? [:])
            } else {
                self.verarbeiteUhrMeldung(message)
                replyHandler([:])
            }
        }
    }

    /// Uhr gewechselt oder Watch-App (neu) installiert: der zuletzt
    /// geschickte Stand gehoert zur alten Installation, also nochmal senden.
    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        if session.isPaired && session.isWatchAppInstalled {
            Task { @MainActor in
                // Andere Uhr oder neu installierte App: der gemerkte Stand
                // gehoert zur alten Installation und zaehlt nicht mehr
                self.sendeStandNeu()
            }
        }
    }

    /// Nachgereichte Meldung, wenn die Uhr ausser Reichweite war
    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        Task { @MainActor in
            self.verarbeiteUhrMeldung(userInfo)
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        if session.isReachable {
            Task { @MainActor in
                self.syncToWatch()
            }
        }
    }
}
#endif
