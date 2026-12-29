# Offene Punkte

Arbeitsliste zwischen den Sitzungen. Die Cloud-Sitzung kann lesen,
messen und schreiben, aber nicht bauen — alles mit **[Build]** kann nur
eine Sitzung auf dem Mac erledigen.

Erledigtes bitte abhaken statt löschen, dann sieht man, was schon geprüft
wurde.

---

## Neu seit 22.12.2026 (gebaut am 29.12., auf iPhone und Ultra 3)

- [x] ~~**Vor dem Release:** iCloud-Abgleich klären (Bina: Mac 42 Tage,
      iPhone 21).~~ 29.12.2026: kein Fehler im Abgleich. Der Mac hatte seit
      dem 25.11., 17:37, keinen Import mehr abgeschlossen; alle Abweichungen
      kamen danach am iPhone dazu. Nach rund 35 Sekunden Laufzeit waren
      beide Pferde gleich.
- [ ] **Abgleich in Gegenrichtung und im Betrieb:** Änderung am Mac → kommt
      sie am iPhone an? Änderung am iPhone → erscheint sie am offenen Mac
      ohne Neustart? Dem Mac fehlte dafür die Push-Berechtigung, seit
      29.12.2026 in `HippominderLilly2-macOS.entitlements`. Noch ungeprüft.
- [ ] **Neujahrs-Release:** eigene Liste in `docs/RELEASE-Neujahr.md`.
- [ ] **[Build, neuer Speicher]** Logbuch je Pferd (Pro). Vorher in der App
      sichern (Kontakte → Daten sichern). Dann:
      1. ~~`⌘U`, vor allem `LogbuchTests` und `HorseBackupServiceTests`.~~
         29.12.2026 auf dem Mac: 55 Tests, 0 Fehler.
      2. ~~Neue Fassung über die alte installieren → ist Bina noch da?~~
         Ja, 29.12.2026 auf dem iPhone, Daten vorher und nachher gleich.
      3. Beta-Info → „Pro testen", dann „War heute da" am iPhone und auf
         der Uhr → steht der Besuch im Logbuch, samt dem davor?
      4. Datum von Hand um zwei Tage verschieben → der Eintrag wandert
         mit, es kommt keiner dazu.
      5. Teilen → öffnet sich die Datei in Numbers oder Excel?
      6. Erscheint der Eintrag auf dem zweiten Gerät?
- [ ] **[Build]** Springendes statt steigendes Pferd: Logo, App-Symbol
      (iPhone, Mac, Uhr, rotes Überfällig-Symbol), Silhouette, „Pferd +".
      Auf dem Gerät ansehen. iOS merkt sich alte Symbole manchmal bis zum
      Neustart.
- [ ] **[Build]** Nur noch ein Logo je Seite: iPhone, iPad und Mac, je in
      Glas, Classic und Blume ansehen. Auf dem iPad hochkant mit
      eingeklappter Liste steht in Glas und Blume keins, das ist so gewollt.
      Die Zeitreise (Debug) liegt jetzt auf fünf Tipper aufs Pferdebild.
- [ ] **[Build]** Classic: Taste „Beleuchtung" unter dem Display. Hell und
      dunkel ansehen, auch im Dunkelmodus; bleibt die Wahl nach Neustart?
- [ ] **[Build]** Pferdename ändern: auf der Detailseite den Namen antippen
      (iPhone, iPad, Mac). Kommt der neue Name in Liste, Uhr, Meldungen und
      Kalender an?
- [ ] **[Build]** Pferd löschen bei eingeschaltetem Kalender-Abgleich, am
      iPhone und am Mac → kein Absturz, Meldungen und Kalendereinträge weg?
- [ ] **[Build, zwei Geräte]** Termin am Mac eintragen, iPhone-App aus dem
      Hintergrund holen → plant sie die Meldung neu?
- [ ] Bildschirmfotos in `docs/screenshots/` und das PDF der Anleitung
      zeigen noch das alte Pferd.

---

## Zuerst: ist überhaupt baubar?

- [x] **[Build]** Baut das Projekt? Ja — am 10.11.2026 mit Xcode 27.1 für
      das echte iPhone (blackiPhone_14, iOS 27.2) gebaut, 0 Fehler,
      0 Warnungen, und als 3.1.0 (2) installiert. Simulator iPhone 16e
      noch nicht geprüft.
- [x] **[Build]** Läuft `⌘U`? Ja, seit 10.11.2026: 12 Tests in
      `FlowerGeometryTests`, 0 Fehler, auf dem Simulator iPhone 16e. Drei
      Dinge waren falsch verdrahtet: `TEST_HOST` zeigte noch auf
      `HippominderLilly2.app` (das Produkt heißt `Hippominder.app`), der
      Test importierte das Modul `HippominderLilly2` (heißt jetzt
      `Hippominder`), und es gab kein geteiltes Schema mit den Tests —
      liegt jetzt in `xcshareddata/xcschemes/HippominderLilly2.xcscheme`.
- [x] **[Build]** Baut auch das Watch-Target? Ja, 10.11.2026 für
      `generic/platform=watchOS`, 0 Fehler. Auf einer echten Uhr noch nicht
      installiert.

## Dann: sieht es richtig aus?

- [ ] **[Build, zuerst]** Die Glasblume ansehen — das Licht wurde am
      28.11.2026 korrigiert und ist auf **keinem Gerät gesehen**.

      ```
      /Users/mathias/Developer/HippominderLilly2/werkzeuge/sim-foto.sh iphone glas-licht -demoHorse -demoDaysAgo 30,120,10
      ```

      Vorher wanderte das Licht mit jedem Blatt mit: Schattenwurf und helle
      Kante lagen im Koordinatensystem des Blattes, und der Blumenkranz
      drehte sie mit. Beim Blatt auf 6 Uhr fiel der Schatten nach **oben**.
      Gemessen streuten die Schattenrichtungen über 127°; jetzt über 9°.

      **Worauf zu achten ist:**
      1. Fallen alle zwölf Schatten in dieselbe Richtung (unten rechts)?
      2. Liegt die helle Kante bei allen zwölf oben links?
      3. Sehen gefüllte und leere Blätter gleich hoch aus? Sie haben
         dieselbe Form, also muss ihr Schatten gleich weich sein — nur
         dunkler darf er beim gefüllten sein.
      4. Dasselbe auf der Uhr: dort gibt es keine Blattschatten (Akku),
         nur die Kante war betroffen.

      Die Rechnung dahinter ist durch `HippominderLilly2Tests/LichtTests.swift`
      abgesichert und gegen Mathias' eigene Icon-Composer-Vorlage geprüft
      (Streuung dort 24°). Was fehlt, ist allein der Blick auf das, was
      SwiftUI daraus macht. Ergebnis bitte hier abhaken **und** ins
      Logbuch in `docs/UEBERGABE.md`.


- [x] **[Build]** Alle drei Darstellungen im Simulator angesehen (10. und
      11.11.2026), auch auf dem iPad quer. Umschalter sitzt in der
      Pferde-Detailansicht.
- [x] **[Build]** Mit Binas Foto geprüft, 11.11.2026 im Simulator (Foto
      aus dem Datensatz, Start mit `-demoHorsePhoto`): das Glas bricht das
      Foto wie gedacht, die Blätter bleiben lesbar, die Tasten passen dazu.
      Classic und Blume daneben ebenfalls angesehen, nichts auffällig.
- [x] **[Build]** Mac-App nach dem iPhone-Vorbild umgebaut, 11.11.2026.
      Vorher hatte der Mac ein eigenes, älteres Design (Ampelpunkte in der
      Liste, drei Karten mit Steppern, keine Glasbühne). Jetzt zeigt er
      dieselbe Detailseite wie das iPhone — Logo, Name, rundes Bild,
      Umschalter Glas/Classic/Blume, Glasbühne mit Hintergrundfoto bzw.
      LCD bzw. PNG-Blumen, Gerätetasten für Erinnerung und Intervalle,
      die drei Aktionsknöpfe — auf 440 pt Breite mittig wie auf dem iPad.
      Die Seitenleiste zeigt die drei Mini-Blumen statt Punkten und das
      Farbschema wie oben auf dem iPhone. Dafür wurden `DesignModePicker`,
      `DesignedActionButton`, `MiniRose`/`TimerIndicator` und
      `GlobalColorPicker` aus den iOS-Blöcken nach `Views/Components/`
      gezogen; der Mac-Zuschnitt kann jetzt auch rechteckig (Hintergrund
      im Format der Bühne). Alle drei Darstellungen am Mac angesehen.
- [x] **[Build]** Classic: Rosengröße passt zum Display, 14.11.2026.
      Mathias fiel am iPad auf, dass die Rosen in Classic nicht zur
      Displaygröße passen (fest 86 pt, Symbole neben statt unter der Rose,
      winzige Schrift). Jetzt aus der Displaybreite gerechnet
      (`LCDPanelMasse`, Breite/3,8), Symbol und Restzeit unter der Rose.
      Im Simulator auf iPad (A16) und iPhone 16e angesehen, auch der
      fällige Fall. Auf iPhone und iPad installiert (Build 14:59).
      Am Mac angesehen 14.11., 15:34: passt. Dabei fiel auf, dass eine
      dreistellige Restzeit („171 Tage") kleiner gesetzt wurde als die
      zweistelligen daneben — Schrift und Ränder nachgestellt, jetzt gleich.
- [ ] **[Build]** Mini-Blumen in der Pferdeliste: sind die zwölf Blätter
      auf dem Gerät noch zählbar? Am Rechner war 30 pt die Untergrenze.
- [ ] **[Build]** Uhr ansehen. Dort ist die Blume neu, vorher waren es
      Ampelpunkte und ein Balken. Layout wurde bei 162–205 pt gerendert
      geprüft und passt, auch auf der 40 mm.
      **Stand 11.11.2026:** Erledigt — die Ultra 2 („Apple Watch von
      Mathias", watchOS 27.2) ist mit Xcode gekoppelt, im Profil
      registriert, und die Watch-App 3.1.0 (2) läuft darauf. Die
      Watch-App ist zudem in die iPhone-App eingebettet („Embed Watch
      Content", nur iOS).
      Was die Kopplung am Ende brauchte: **Xcode 27.2** (mit 27.1 sah die
      Uhr den Mac, baute aber nie eine Verbindung auf), Device Hub →
      „Pair Nearby Device…", Bluetooth am iPhone aus (sonst nutzt die Uhr
      ihr WLAN nicht), dann auf der Uhr Entwicklermodus → „Andere Geräte"
      → Mathias-MacBook, Code vom Mac eingeben. Fritz!Box, Firewall,
      Mac-Hotspot: alles geprüft, alles unschuldig.
      Installation: `xcrun devicectl device install app --device
      00008310-00143CE02E10E01E …/HippominderWatch.app`.
- [ ] **[Build, wichtig]** „War heute da" auf der Uhr testen. Der Rückkanal
      Uhr → iPhone ist **neu und noch nie gelaufen**. Zu prüfen:
      1. Termin auf der Uhr abhaken, während das iPhone in der Nähe ist →
         kommt er im iPhone an?
      2. Dasselbe mit iPhone außer Reichweite (Flugmodus), danach wieder
         verbinden → wird die Meldung nachgereicht? Das läuft über
         `transferUserInfo` und ist der eigentliche Stallfall.
      3. Läuft keine Schleife? iPhone antwortet mit `syncToWatch`, die Uhr
         darf darauf nicht erneut melden.

- [x] **[Build]** Überfällige Erinnerungen geprüft, 11.11.2026 im
      Simulator iPhone 16e mit `-demoDaysAgo 50,200,100 -dumpNotifications`:
      1. Drei Termine überfällig → genau drei geplante Meldungen
         `…-ueberfaellig`, alle für den nächsten Morgen 09:00 (wöchentlich
         wiederholend, keine doppelte Einmalmeldung).
      2. Termine eingetragen (`-demoDaysAgo 0,0,0`) → die drei
         Überfällig-Meldungen sind weg, stattdessen drei reguläre
         „in 3 Tagen fällig" am 20.12.2026, 06.02.2027 und 07.05.2027,
         jeweils 09:00 Ortszeit. Nachgerechnet, stimmt.
      Der Debug-Dump schreibt jetzt per `NSLog` ins Systemprotokoll
      (`log show --predicate 'process == "Hippominder"'`), `print` kam dort
      nicht an.

- [x] **[Build]** Wechselndes App-Symbol geprüft, 11.11.2026 im Simulator:
      überfällig → Symbol rot (Protokoll: „Setting preferredIconName to
      Ueberfaellig"), Termine eingetragen → wieder orange („preferredIconName
      to (null)"). Beides im Home-Bildschirm gesehen. Punkt 3 (kein Hinweis
      bei unverändertem Zustand) am echten iPhone noch offen.
      4. ~~Liegen `AppIcon-Ueberfaellig@2x/@3x.png` wirklich flach im Bundle?~~
         Ja, 10.11.2026 im gebauten `Hippominder.app` nachgesehen: alle drei
         liegen direkt im Bundle.

- [ ] **[Build]** iPad-Layout prüfen. Auf dem iPad läuft jetzt eine
      zweispaltige Ansicht (Liste links, Pferd rechts), auf dem iPhone
      unverändert der bisherige Stapel. Zu prüfen:
      1. ~~iPad: Pferd antippen → erscheint es rechts?~~ Ja, 11.11.2026 im
         iPad-Simulator (A16) quer gesehen: Liste links, Pferd rechts, die
         Blume in allen drei Spalten vollständig. Hochkant zeigt iPadOS
         nur die rechte Spalte mit Seitenleisten-Knopf, das ist Systemverhalten.
      2. iPad: Pferd löschen, das gerade rechts steht → leert sich die
         rechte Spalte, oder zeigt sie ein gelöschtes Tier?
      3. iPhone: Navigation muss **genau wie vorher** funktionieren —
         der Zweig ist unverändert, aber der Umbau war invasiv.
      4. Quer/Hochformat und Splitscreen auf dem iPad.

- [ ] **[Build, wichtig]** iCloud-Abgleich in Betrieb nehmen. Die Pferde
      liegen jetzt in iCloud statt nur auf dem Gerät. **Vor dem ersten
      Start mit den echten Daten:**
      1. ~~In Xcode unter *Signing & Capabilities* **iCloud** hinzufügen~~
         Erledigt 10.11.2026: das automatische Profil enthält den
         Container `iCloud.com.roboterwerk.HippominderLilly2`, CloudKit
         und `aps-environment`; die signierte App trägt alle drei.
      2. ~~**Background Modes → Remote notifications**~~ — steckt in
         denselben Entitlements, siehe 1.
      3. ~~Erst auf einem Testgerät prüfen, dass vorhandene Pferde die
         Umstellung überstehen~~ — 10.11.2026 auf blackiPhone_14: Bina hat
         die Migration von 3.0.0 (1) auf 3.1.0 (2) überstanden, mit Foto und
         Intervallen. CloudKit-Einrichtung, Import und Export liefen beim
         ersten Start fehlerfrei, Bina hat einen iCloud-Datensatz.
      4. Dann auf zwei Geräten: Pferd auf dem Mac anlegen → erscheint es
         auf dem iPhone?
         Versuch 11.11.2026, 20:45: am Mac öffnet „+" bei zwei Pferden
         die Paywall (1 Pferd kostenlos), und das iPhone war gesperrt.
         Indirekter Beleg: der Mac zeigt Bina und „Binas tegabuch" aus
         iCloud, ohne dass dort je ein Pferd angelegt wurde. Der echte
         Test braucht Pro (oder eine Debug-Freischaltung) und ein
         entsperrtes iPhone; der Datenbestand lässt sich dann per
         `devicectl device copy from --domain-type appDataContainer`
         prüfen, das geht sogar bei gesperrtem Gerät.
      5. iCloud testweise abschalten → läuft die App weiter (lokal)?

## Neu seit 11.11.2026 (Mathias, nach dem ersten Blick auf die Uhr)

- [ ] **Optik der Watch-App überarbeiten.** Mathias: „mit der Optik müssen
      wir was machen". Was genau stört, ist noch nicht benannt — erst
      Screenshots aus dem Simulator und von der Uhr nebeneinanderlegen,
      dann entscheiden.
- [ ] **Nebenprojekt: Zifferblatt im Classic-LCD-Stil.** Eigene Zifferblätter
      lässt Apple nicht zu, aber eine Watch-App mit Uhrzeit im Stil des
      graugrünen Gerätedisplays (plus Komplikation) geht. Idee notiert,
      nicht begonnen.

## Uhr ohne Pferde (Mathias, 12.11.2026 früh)

- [ ] **Die Uhr zeigte „Keine Pferde".** Ursache nach Code-Lektüre: die Uhr
      bekommt die Pferde nur als applicationContext vom iPhone. Wird die
      Watch-App neu installiert (17:50 per Xcode, danach noch einmal
      automatisch über die eingebettete Watch-App im iPhone-Build von
      20:27), ist ihr Speicher leer, und der vorher geschickte Stand ist
      mit der alten Installation weg. Das iPhone schickt erst wieder, wenn
      seine App läuft.
      **Abhilfe im Code (12.11., 07:44, gepusht):** die Uhr fragt beim
      Start und sobald das iPhone in Reichweite kommt selbst nach, wenn
      ihr Speicher leer ist („bitteDaten"); das iPhone antwortet direkt und
      schickt außerdem bei `sessionWatchStateDidChange` (Watch-App
      installiert / Uhr gewechselt) neu. Auf dem leeren Bildschirm der Uhr
      gibt es den Knopf „Vom iPhone holen".
      **Stand:** iPhone-Build 07:44 installiert, konnte aber nicht gestartet
      werden (iPhone gesperrt). Watch-Build 07:44 liegt bereit, die Ultra
      war seit 11.11. 19:15 nicht mehr erreichbar. Sofort-Abhilfe ohne
      neuen Build: iPhone entsperren und Hippominder einmal öffnen, dann
      schickt es den Stand. Offen: welche Uhr trägt Mathias gerade (Ultra
      oder Ultra 1)? Ist das Bluetooth des iPhones noch aus (fürs Koppeln
      abgeschaltet)? Ohne Bluetooth läuft der Abgleich nur über WLAN.

## Uhr: Größen und Farben (Mathias, 22.11.2026)

Nach dem ersten Blick auf die Übersichtsseite an der Ultra 3: „die Größen
passen nicht und es ist ein großes Farbdurcheinander".

- [x] **Eine Farbregel für die ganze Uhr** (`WatchFarbe` in
      `WatchApp/WatchContentView.swift`): Blume immer in der Glasfarbe vom
      iPhone, Schrift weiß, orange ab 14 und rot ab 7 Tagen; rot wird die
      Blume erst bei Ablauf. Vorher: Ampelblumen in Liste und Übersicht,
      Glasfarbe auf der Terminseite, grüne Schrift dazu.
- [x] **Größen folgen der Uhr** (`WatchMass`, Bezug 41 mm = 176 pt): die
      drei Blumen der Übersicht füllen die Breite, die Listenblumen teilen
      sich die Zeile, Schrift wächst mit. Die Übersicht zeigt jetzt die
      Glasblume der Terminseite in klein, Symbol in der Mitte.
      Gerendert geprüft auf 49 mm (Ultra) und 41 mm, auch mit drei
      dreistellig überfälligen Terminen.
- [ ] **[Gerät] Mathias' Urteil an der Ultra 3** — installiert 22.11.,
      15:44. Antippen einer Blume und Blättern mit der Krone sind im
      Simulator nicht ausprobiert.

## Kalender (Mathias, 25.11.2026)

- [x] Neu eintragen ersetzt den alten Eintrag im Apple-Kalender, bei jeder
      Änderung automatisch (`Services/KalenderService.swift`). Gebaut 22:23.
- [ ] **[Gerät]** Am iPhone „Termine im Kalender speichern“ drücken, Zugriff
      erlauben, dann „War heute da“ auf der Uhr → steht der Termin im
      Kalender am neuen Tag, und ist der alte weg?
- [ ] Kalender-Erinnerung und App-Meldung kommen beide — gewollt? Bisher
      so gelassen.

## Uhr: Stil wie beim Zifferblatt (Mathias, 25.11.2026 abends)

- [x] **Lang drücken → Stil und Farbe wählen** — gebaut 25.11.2026,
      Entscheidung Mathias: Stil für alle, Farbe auf Wunsch je Pferd, die Uhr
      stellt selbst ein. Im Simulator (41 mm) angesehen, auf der Ultra 3
      (Bauzeit 21:56). **[Gerät] offen:** langer Druck und Krone nur an der
      echten Uhr prüfbar. Ursprüngliche Notiz:, wie man es von den
      Zifferblättern kennt: Darstellung (Glas, Classic …) und Farbe, Krone
      blättert durch die Farben. Beantwortet nebenbei die offene Frage aus
      `docs/NACHRICHTEN.md`: Mathias will auf der Uhr mehr als nur Glas.
      **Offen, wartet auf Mathias:** eine Einstellung für die ganze App oder
      je Pferd? (Bisher galt: Farbschema global für alle Pferde,
      `CLAUDE.local.md`.) Und: stellt die Uhr dann selbst ein, oder bleibt
      sie beim iPhone?

## Akku der Uhr

Mathias meldete am 11.11.2026 starken Akkuverbrauch. Zwei Ursachen
gefunden und abgestellt, eine bleibt zu messen:

- [x] **Milchglas auf der Uhr.** Jedes der zwölf Blätter lag auf
      `.ultraThinMaterial`. Ein Material verwischt bei jedem Bild, was
      dahinterliegt — auf der Uhr liegt dahinter aber nur Schwarz.
      Ersetzt durch eine ruhige Fläche; über Schwarz ergibt das
      denselben Farbwert auf 0,006 pro Kanal. Dazu die zwölf
      Einzelschatten raus.
- [x] **Funk bei jedem Tastendruck.** Plus und Minus schickten pro
      Druck `transferUserInfo` **und** `sendMessage`, und das iPhone
      antwortete auf jeden mit dem vollen Datensatz. Von 42 auf 56 sind
      das rund sechzig Funkvorgänge. Jetzt wird 1,2 s nach dem letzten
      Druck gemeldet, und nur der Endwert. Beim Verlassen der Seite und
      beim Handgelenk-Senken geht ein wartender Wert sofort raus.
- [ ] **[Build] Nachmessen**, ob es gereicht hat: App auf der Uhr offen
      liegen lassen und den Verbrauch ansehen.
- [ ] Falls nicht: `WatchSyncService.syncToWatch` schickt denselben
      Datensatz **zweimal** — `updateApplicationContext` *und*
      `sendMessage`. Das wäre der nächste Kandidat. Vorher prüfen, ob
      der Datensatz ohne `sendMessage` schnell genug ankommt, wenn die
      Uhr gerade geweckt wird.

## Bekannte Schwachstellen

- [x] ~~Plus/Minus-Tasten in Glas und Classic kaum unterscheidbar~~ —
      10.11.2026 neu: Classic = erhabene Gehäusetasten mit Schattenkante
      und olivgrauem Ziffernfeld (Farben aus dem Gerätefoto), Glas =
      Milchglas in der Glasfarbe. Im Simulator gerendert geprüft.
- [ ] Die Symbole im Classic-Modus sind für ein Segment-LCD fein
      gezeichnet, besonders die Spritze; auf dem Original wirken sie
      gröber. **Bewusst nicht geändert** — Mathias' Ansage war, seine
      Grafiken zu verwenden und keine neuen zu erfinden. Falls gewünscht,
      wäre der Weg: dieselben SVGs kräftiger rendern, nicht neu zeichnen.
- [x] ~~Umschalter mit drei Knöpfen auf schmalen Geräten~~ — nachgemessen
      bei 320, 375, 390 und 430 pt: nichts wird abgeschnitten, auch nicht
      auf dem kleinsten iPhone SE.

## Für TestFlight

- [ ] GitHub Pages aktivieren (Einstellungen → Pages → `/docs`), sonst ist
      die Datenschutz-Seite nicht erreichbar. Letzter offener Punkt in
      `docs/testflight-checklist.md`.

---

## Wenn `xcodebuild` einfach hängt

Am 10.11.2026 blieb jedes `xcodebuild -list` und jeder Build im
Projektordner ohne CPU-Last stehen. Ursache war ein seit acht Tagen
laufendes, eingefrorenes Xcode, das eine Dateikoordinations-Sperre
(`NSFileCoordinator`) auf dem Projektpfad hielt — nicht das Projekt.
Erkennbar: `sample <pid>` zeigt `_blockOnAccessClaim`, und AppleScript
`tell application "Xcode" to quit` läuft in den Timeout.

Ausweg, wenn Xcode nicht beendet werden kann: Projekt ohne `.git` in
einen anderen Ordner kopieren und dort bauen — die Sperre gilt nur für
den Originalpfad. Sauberer ist, das hängende Xcode zu beenden.

Am selben Tag stand außerdem ein **Verweis des Projekts auf sich selbst**
(`projectReferences` → `HippominderLilly2.xcodeproj`) in der
`project.pbxproj`; wahrscheinlich in Xcode versehentlich hineingezogen.
Entfernt — so etwas gehört nie hinein.

## Wenn zwei Sitzungen gleichzeitig arbeiten

Das ging schon einmal schief: beide auf demselben Branch, Push abgelehnt,
Merge von Hand. Darum:

- Wer baut, hat Vorrang — die Mac-Sitzung führt.
- Die Cloud-Sitzung fasst den Branch nicht an, solange auf dem Mac
  gearbeitet wird.
- Vor jedem Commit `git pull`, danach zügig pushen.
- Was die andere Seite wissen muss, gehört in die Commit-Nachricht oder
  in `CLAUDE.md` — es gibt keinen direkten Draht zwischen den Sitzungen.
