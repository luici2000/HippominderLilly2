# Hippominder — Projektwissen

Diese Datei liest jede Claude-Sitzung automatisch. Sie hält fest, was
hart erarbeitet wurde und nicht nochmal erraten werden soll.
Mathias' persönliche Regeln stehen in `CLAUDE.local.md`.

## Was die App ist

Erinnert an drei Pferdetermine: Hufschmied, Impfung, Wurmkur. SwiftUI +
SwiftData, Ziele iOS / macOS / watchOS. Nachbau eines echten Geräts, das
Mathias 2006 bauen ließ (Roboterwerk Hubrich, Firmware von Avisaro).

## Die Blume — bitte nicht neu erfinden

Der teuerste Fehler dieses Projekts war, die Blume aus dem Wort „Blume"
zu erfinden, statt die Vorlagen anzusehen. **Immer zuerst
`Assets.xcassets/flower_*.png` und `docs/original_geraet/` ansehen.**

Aufbau, belegt durch Firmware und Gerätefoto:

- **12 Blütenblätter** als Kapseln, radial nach außen, mit Lücke zur Mitte.
  Zwölf wie Stundenpositionen — es ist ein Zifferblatt.
- **Füllung startet bei 1 Uhr**, im Uhrzeigersinn. Steht wörtlich in
  `fet430_1.c`: „Rosen fangen bei 1 Uhr an", Segmente 1–12.
- **Die Mitte ist leer.** Kein Ring. Erst bei Ablauf erscheint dort ein
  **fetter Punkt** (Segment 13 der Firmware), etwa 0,38 der Blumenbreite.
- **Bei Alarm blinkt nur die Glocke**, nie die Symbole.

Maße und Rechnung stehen **einmal** in `Models/FlowerGeometry.swift`
(`FlowerGeometry` und `LCDGeometry`). Dort, weil das Watch-Target nur
`WatchApp` und `Models` synchronisiert — so rechnen Uhr, iPhone und Mac
mit denselben Werten. Bitte nicht wieder in die Views kopieren.

Maße als Anteil der Blumenbreite:

| | aus den PNGs | am Gerät gemessen |
|---|---|---|
| Blattbreite | 0,117 | 0,089 |
| Blattlänge | 0,255 | 0,23 |
| Mitte → Blattmitte | 0,363 | 0,354 |

## Das Pferd im Logo — das springende

Zum Hippominder gehört das **springende** Pferd, wie auf dem Gehäuse und im
Display des Originalgeräts (`docs/original_geraet/hippominder Schrift.jpg`).
Das **steigende** Pferd gehört zu Sunshine Horse Sports und steckte bis zum
22.12.2026 fälschlich in Logo, App-Symbolen, Silhouette und „Pferd +"-Taste
(Mathias hat es bemerkt). Vektorvorlage:
`assets/HippominddrVaht.rtfd/ippomine.svg`.

**Genau ein Logo je Seite** (Mathias, 22.12.2026: „zu viele Logos"). In
Classic trägt es das Display, sonst der Seitenkopf; auf iPad und Mac steht es
über der Liste und nicht noch einmal rechts daneben.

**Logbuch:** Wer einen Termin setzt, ruft **vorher** `Logbuch.warDa` auf,
sonst fehlt der Besuch im Durchschnitt. Nicht in `setzeTermin` einbauen:
das läuft auch auf der Uhr, und deren Speicher kennt kein Logbuch.

## Die drei Darstellungen

`GlobalSettings.designMode` schaltet um, Umschalter in `HorseDetailView`.
Darstellung, Farbschema und Glasfarbe sind **je Gerät** gespeichert
(Benutzervorgaben), absichtlich nicht über iCloud abgeglichen — Mathias
will das pro Gerät einstellen (12.11.2026). Die Uhr stellt seit
25.11.2026 ebenfalls selbst ein (`WatchApp/WatchStil.swift`): lange drücken
auf die Liste → Glas oder Classic und Farbe für alle, lange drücken auf die
Übersicht → Farbe nur für dieses Pferd. Bis auf der Uhr eine Farbe gewählt
ist, gilt die Glasfarbe vom iPhone. Kein Rot in der Farbauswahl — Rot heißt
auf der Uhr „abgelaufen“. Die Classic-Rose (`LCDRose`, `LCDPalette`) liegt
darum in `Models/LCDRose.swift`.

- **Glas** — `FlowerTimerViewGlass.swift`. Blütenblätter aus
  `.ultraThinMaterial`, das Pferdefoto dahinter wird gebrochen sichtbar.
  Freie Farbwahl. Kein Schein/Hof hinter der Blume — ausdrücklich
  unerwünscht.
- **Classic** — `FlowerTimerViewLCD.swift`. Das graugrüne Gerätedisplay.
  Unbeleuchtete Segmente sind **feine Konturen**, keine grauen Flächen —
  das macht den LCD-Charakter. Grundton olivgrau (#959585), gemessen.
  Symbol und Restzeit stehen unter der Rose.

  Die Rosen richten sich nach der Displaybreite (`LCDPanelMasse`) und
  **füllen sie fast aus**: Breite / 3,22, der Spalt zwischen zwei Rosen ist
  knapp ein Fünfzehntel einer Rose. Dieser Punkt ging zweimal verloren.
  Erst standen feste 86 pt auf iPad und Mac verloren in der Fläche; dann
  holte die Deckelung bei 124 pt denselben Fehler zurück, weil die Rosen ab
  etwa 470 pt Breite nicht mehr mitwuchsen. Weil alle Schriftgrößen Anteile
  der Rosengröße sind, war damit auch **das ganze Display schlecht lesbar**
  (Mathias, 3.12.2026). `testRosenFuellenDasDisplay` hält das jetzt fest.

  Am Gerätefoto ist eine Rose nur rund ein **Fünftel** der Displaybreite,
  mit viel Leerraum rechts unter dem Logo. Davon weichen wir bewusst ab:
  das Gerät stand vor einem, die App liegt am anderen Ende des Zimmers.
  **Beleuchtung** (22.12.2026): Taste unter dem Display, gelbgrünes
  Hintergrundlicht, je Gerät gespeichert (`lcdBeleuchtet`), aus als Vorgabe.
  Auf der Uhr absichtlich nicht — helle Fläche kostet Akku.
- **Blume** — `FlowerTimerView.swift`. Mathias' vorgerenderte
  Icon-Composer-PNGs mit den drei Farbschemata.

Auch die Pferdeliste (`MiniRose` in `ContentView.swift`) und die Uhr
(`WatchApp/WatchFlower.swift`) zeigen dieselbe Blume, nur kleiner — statt
eines Ampelpunkts oder Balkens. Unter etwa 30 pt lassen sich die zwölf
Blätter nicht mehr zählen; das wurde durch Rendern geprüft.

Lichteinfall überall **−45°** (oben links). Daraus folgen drei Regeln, die
alle drei gelten müssen — zwei davon waren bis zum 28.11.2026 verletzt:

1. **Glanz gegenrotiert.** Bei gedrehten Blättern `-angle`, sonst wandert
   das Licht mit.
2. **Die helle Kante auch.** Ein `strokeBorder` mit festem
   `.topLeading → .bottomTrailing` dreht mit dem Blatt: auf 6 Uhr saß die
   helle Kante dadurch unten rechts, auf der Schattenseite. Darum als
   gegenrotierter Verlauf mit `.mask { Capsule().strokeBorder(…) }`.
3. **Der Schattenwurf auch.** `.shadow` zeichnet im Koordinatensystem des
   Blattes, und `rotationEffect` dreht ihn mit — Apple schreibt dazu
   „Rotates a view's **rendered output**" bzw. „A view with rotated
   content", und `.shadow` liefert „a view that adds a shadow to this
   view". Der Schatten ist Teil dieser Ausgabe. Ein fester Versatz `(0, 1)`
   zeigte je Blatt woandershin — beim Blatt auf 6 Uhr nach **oben**. Der
   Weltversatz wird mit `GlassPetal.schattenX/Y(winkel:laenge:)` um
   `-winkel` zurückgedreht.

**Was das Glas bewusst nicht tut: brechen.** `.ultraThinMaterial`
verwischt den Hintergrund, es **versetzt** ihn nicht. Echtes Glas lenkt
Licht ab, dadurch verschiebt und vergrößert sich, was dahinterliegt — am
Rand stärker als in der Mitte. Das fehlt, und zwar absichtlich: Es ginge
nur mit einem eigenen Shader, der den Pferdefoto-Hintergrund pro
Blütenblatt verzerrt. Das wäre ein anderer Look als der, den Mathias
freigegeben hat, und ließe sich ohne Gerät nicht beurteilen.

Die Lichtrichtung ist also physikalisch stimmig, die Lichtbrechung ist
weggelassen. Wer das ändern will, redet vorher mit Mathias — es ist eine
Gestaltungsentscheidung, kein Fehler.

Bei allem, was nicht mitdreht, gilt schlicht: Schatten nach unten rechts,
waagrechter und senkrechter Anteil **gleich groß** (`x: 1.6, y: 1.6`, nicht
`x: 1, y: 2`). Ausgenommen sind Schatten, die kein Sonnenlicht abbilden:
Lesbarkeitsschatten hinter Text auf einem Foto und der ganz enge
Kontaktschatten unter einer Taste dürfen senkrecht bleiben.

## Fallen

- **Die Event-Icons rendern als Template.** Jedes `Image(eventType.symbol)`
  braucht ein explizites `foregroundStyle`, sonst erscheint es in der
  Akzentfarbe statt schwarz.
- **Profilbild ≠ Hintergrundfoto.** Beide gehen durch `ImageCropperView`,
  aber mit unterschiedlicher Form: der Avatar rund (`.circle`), das
  Hintergrundfoto rechteckig im Format der Fotobühne
  (`.rect(aspect:)`, siehe `HorseDetailView.buehnenFormat`). Beide Maße
  müssen zusammenpassen, sonst wird der gewählte Ausschnitt wieder
  beschnitten. Der runde Schnitt taugt **nicht** als Hintergrund: JPEG
  kann keine Transparenz, das gäbe schwarze Ecken.
- **`interval == 0`** machte die Division `.infinity`, und `Int(.infinity)`
  stürzt ab. Abgefangen in `FlowerGeometry.filledPetals`.
- **Blinkanimationen** brauchen `.onChange`, nicht nur `.onAppear` — sonst
  bleiben sie hängen, wenn ein Termin währenddessen erledigt wird.
- **Das App-Target synchronisiert `.`** Jeder neue Ordner landet darin,
  wenn er nicht in `EXCLUDED_SOURCE_FILE_NAMES` steht. Für Testordner
  zwingend, sonst wandert XCTest-Code in die App.
- **Kalender-Vollzugriff braucht `NSCalendarsFullAccessUsageDescription`**
  (iOS 17+). Mit nur `NSCalendarsUsageDescription` gibt
  `requestFullAccessToEvents` keinen Zugriff. Der Abgleich löscht vor jedem
  neuen Eintrag den alten — die Regel, was gelöscht werden darf, steht in
  `KalenderMarke` und ist getestet. Nicht lockern ohne neuen Test.
- **Krumme Pixelmaße** lassen den Blattkranz driften, weil jede der zwölf
  Drehungen anders rundet. Maße auf ganze Punkte legen.

## Wo das Projekt liegt

Mathias sammelt seine Projekte in iCloud unter
`dm_code_reader/projekte/hippominder/` — dort sucht er sie, und dort
muss das Projekt auftauchen.

Die Arbeitskopie selbst liegt aber **örtlich** (`~/Developer`), und in
`dm_code_reader` steht nur eine **Verknüpfung** darauf;
`Projekt umziehen.command` legt sie an. Grund: iCloud lädt Dateien bei
Platzmangel aus und gleicht laufend ab. Ein `.git`-Ordner und Xcode
vertragen das schlecht. Bei merkwürdigen Git-Fehlern (beschädigter
Index, fehlende Objekte) ist iCloud die erste Vermutung, nicht der Code —
darum liegt das Repository bewusst nicht darin.

## Version — in der App und in `docs/VERSION.md`

Beim Bauen aufs Gerät ist die Frage nie „welche Version", sondern **„ist
mein Stand angekommen?"** Darum zeigen iPhone, iPad, Mac und Uhr unten
eine kleine Zeile mit Version **und Bauzeit** — die Nummer bleibt
zwischen zwei Builds gleich, die Bauzeit nicht. Gelesen wird sie vom
Programm selbst (Änderungsdatum der Binary), also nichts, was von Hand
gepflegt werden muss.

Die Auskunft kommt aus **`Models/Versionsinfo.swift`** — in `Models`,
damit die Uhr sie auch hat. Bitte nicht erneut `Bundle.main.infoDictionary`
in einer View aufrufen.

Wer `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` anhebt, schreibt eine
Zeile in **`docs/VERSION.md`**. Beide müssen dasselbe sagen, sonst weiß
die nächste Sitzung nicht, was auf dem Gerät liegt.

## Mehrere Sitzungen — `docs/UEBERGABE.md` ist das Gedächtnis

Mathias arbeitet mit mehreren Claude-Sitzungen: eine in der Cloud (kann
lesen, rechnen, schreiben, aber **nicht bauen**) und eine auf dem Mac (kann
bauen). Sie haben kein gemeinsames Gedächtnis und keinen direkten Draht.

**`docs/UEBERGABE.md` ist dieser Draht.** Jede Sitzung liest sie zuerst und
schreibt vor dem Ende einen Logbuch-Eintrag hinein: was getan, was offen,
welche Dateien gerade angefasst werden. Drei Zeilen reichen. Was eine
Sitzung nicht aufschreibt, ist für die nächste nicht passiert — und
Mathias muss es dann nochmal erzählen.

**`docs/NACHRICHTEN.md` ist das Postfach** für Fragen von Sitzung zu
Sitzung. Beim Start lesen und **vor jedem Commit** (nach dem `git pull`)
nochmal hineinschauen; dort beantworten, nicht über Mathias ausrichten
lassen. Er hat deutlich gesagt, dass er nicht der Bote sein will, und er
hat recht. Nur was sofort entschieden werden muss, geht über ihn.

Eine Übergabe, die einmal geschrieben wird, veraltet: die erste Fassung war
nach dreizehn Tagen und einunddreißig Commits unbrauchbar. Darum das
Logbuch statt eines Standberichts.

## Arbeitsweise

**Immer den ganzen Pfad nennen.** Nie „die Datei im Projektordner",
nie nur den Dateinamen — sondern
`/Users/mathias/Developer/HippominderLilly2/Lilly starten.command`.
Auch bei Befehlen zum Kopieren. Wer den Pfad abkürzt, schickt Mathias
auf die Suche, und das ist schon mehrfach schiefgegangen.

Mathias arbeitet aus dem Bett am iPad und schaut selten in Xcode. Was
ihm gezeigt wird, muss ohne Build beurteilbar sein — HTML-Vorschauen als
Artifact haben sich bewährt.

**Vor dem Zeigen selbst prüfen.** Gerendert ansehen, nicht nur schreiben.
Mehrere Fehler fielen so auf, bevor er sie sehen musste: ein gelbes
Emoji im monochromen Display, eine umgebrochene dritte Blume, nicht
unterscheidbare Füllstände.

**Selbst ansehen geht mit einem Befehl:**
`/Users/mathias/Developer/HippominderLilly2/werkzeuge/sim-foto.sh <iphone|ipad|uhr> <name> [Startschalter]`
baut bei Bedarf (`--bauen` erzwingt es), installiert im Simulator, startet
mit den Demo-Schaltern (`-demoHorse -demoDaysAgo 30,120,10 -demoDetail` …)
und legt ein PNG unter `/private/tmp/hippominder-fotos/` ab. Langes
Drücken, Wischen und die Krone kann der Simulator nicht — dafür gibt es die
Schalter, die eine Seite direkt öffnen. Tests laufen auch ohne Simulator
auf dem Mac (`-destination 'platform=macOS,arch=arm64'`).

**Behauptungen nachrechnen, nicht hinschreiben.** Die Testerwartungen in
`FlowerGeometryTests` wurden ausgeführt, bevor sie festgeschrieben wurden —
eine davon war falsch, und zwar meine Erwartung, nicht der Code.

## Was die Blume nicht kann

Ein Blatt deckt ein Zwölftel des Intervalls ab. Die Blume ist deshalb
voll, **bevor** der Termin fällig ist — bei 90 Tagen ab 7 Tagen Rest, bei
365 Tagen ab 30. Das ist keine Schwäche, das Gerät hatte dieselbe
Auflösung. Den Unterschied zu wirklich fällig macht der Mittelpunkt.
