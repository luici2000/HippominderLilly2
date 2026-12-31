# Hippominder für Android — Einschätzung

**Gebaut am 31.12.2026: Testfassung 0.1.0**, mit Mathias' Ja (über Lilly
Tablet). Nicht freigegeben sind Google-Konto, Bezahlen, Veröffentlichen und
Tester anschreiben. Die Apple-App ist unverändert.

- **App zum Installieren:** `docs/android/Hippominder-Test-0.1.0.apk` (1,7 MB,
  Android 8 bis 16): `adb install -r Hippominder-Test-0.1.0.apk`
- **Quelltext:** `git clone -b main docs/android/hippominder-android.bundle hippominder-android`.
  Als Paket, weil Xcode lose Ordner in die App aufnähme und es noch kein
  eigenes Repository gibt. Alles Weitere steht dort in `README.md`.

**Geprüft:** 33 Tests; im Emulator mit Android 11 in 1024 × 600 gestartet,
Beleuchtung geschaltet, Erinnerung kam um 9 Uhr bei beendeter App, Wecker
steht nach Neustart und nach Update wieder. **Nicht geprüft:** echtes Gerät,
Samsung, Foto wählen, Mail-App, Sicherungsdatei von einem echten iPhone.

**Entschieden (Mathias, 31.12.2026):** Das Google-Konto läuft auf eine Firma,
und Android bekommt ein eigenes, privates Repository. Beides anlegen kann nur
Mathias selbst. **Dieses Repository hier ist öffentlich:** nichts Persönliches
hineinschreiben.

Ab hier die Einschätzung von vor dem Bau.

## 1. Was fest an Apple hängt

| Teil | Heute | Unter Android |
|---|---|---|
| Oberfläche | SwiftUI (gut 6.300 Zeilen, davon 1.500 nur Mac) | neu, Jetpack Compose |
| Speicher | SwiftData | neu, Room |
| Abgleich | iCloud (CloudKit) | entfällt, siehe unten |
| Erinnerungen | UserNotifications | neu, muss Neustart und Stromsparen überstehen |
| Kalender | EventKit | neu, Kalender-Schnittstelle |
| Uhr | WatchConnectivity (1.600 Zeilen) | eigene Wear-OS-App, nicht in der ersten Version |
| Kauf | StoreKit | neu, Google Play Billing |
| Widget | nur vorbereitet, gibt es auch bei Apple noch nicht | später |

## 2. Übernehmen oder neu bauen?

**Der Code ist ein Neubau, das Konzept nicht.** Übernehmbar:

- Rechenregeln (`FlowerGeometry`, `LogbuchRechnung`, Fälligkeit) samt ihren
  Testerwartungen, als Vorlage zum Übertragen
- Bilder: Blumen-PNGs, springendes Pferd, Symbole
- Texte in fünf Sprachen, Store-Texte, Hilfeseite
- **Sicherungsdatei (JSON)**: ein gemeinsames Format ergäbe einen Umzug
  zwischen iPhone und Android. Fotos sind darin nicht enthalten.

Ein gemeinsamer Code für beide Systeme (Flutter, Kotlin Multiplatform) lohnt
aus meiner Sicht nicht: Die Apple-App ist fertig, er hieße sie neu schreiben.

## 3. Erste Version, nur der Kern

Pferde mit Foto, drei Termine mit Intervall, Blume **in Classic**,
Erinnerungen, „War heute da", Mail an Kontakte, Sicherungsdatei, Kauf.
Nicht dabei: Uhr, Widget, Kalender, Logbuch, Glas.

**Größenordnung, geschätzt:** rund 3.000 Zeilen Kotlin. Für Claude etwa ein
bis zwei Stunden reine Arbeit mit Bauen und Fehlersuche. Die Kalenderzeit
bestimmen andere Dinge: Tests an echten Geräten, Mathias' Urteil und Googles
Testpflicht (Punkt 5).

- **Classic zuerst**, weil flach gezeichnet. Das Glas braucht einen
  Weichzeichner, den Android erst ab Version 12 selbst mitbringt. Das
  Lenovo Tab M7 mit Android 11 kann ihn also nicht zeigen.
- **Erinnerungen sind das Risiko.** Manche Hersteller, auch Samsung, bremsen
  Apps im Hintergrund. Darum auf einem Samsung testen, nicht nur am Tablet.

**Statt iCloud:** Für Version 1 genügen Androids automatische Sicherung
(privater Bereich im Google-Konto, höchstens 25 MB je App) und die
Sicherungsdatei. Das ist Sicherung und Gerätewechsel, **kein** laufender
Abgleich zwischen zwei Geräten. Der ginge über Google Drive, mit Anmeldung
und deutlich mehr Aufwand. Mathias' Gedanke „ein System je Familie, die
anderen bekommen eine Mail" passt dazu: Mail gibt es in der App schon.

## 4. Kostenlos oder kostenpflichtig?

Geplant ist: **kostenlos mit einem Pferd, Pro einmalig 2,99 €**, kein Abo.
Für Google heißt das: App mit In-App-Kauf.

## 5. Konto: privat oder Firma? — entscheidet Mathias

| | Privat | Firma |
|---|---|---|
| Testpflicht vor Veröffentlichung | mindestens 12 Tester, 14 Tage am Stück | laut Google-Hilfe nur für private Konten genannt |
| Öffentlich sichtbar | **bei In-App-Kauf die volle Anschrift** | Firmenanschrift, Telefon, E-Mail |
| Zusätzlich nötig | — | D-U-N-S-Nummer (kostenlos) |

Wichtig für den Wunsch „fast lieber privat": Mit dem Pro-Kauf stünde
Mathias' **private Anschrift** im Store. Zwei Auswege: Firmenkonto, oder
Android ganz kostenlos ohne Kauf. Beim zweiten erst klären, was die
Händler-Angabe bewirkt, die Google zum 1.3.2027 verlangt: Wer sich als
Händler einstuft, dessen Anschrift wird auch gezeigt.
**Empfehlung: Firmenkonto**, falls eine Firma dafür da ist. Vor dem Anmelden die
Google-Seiten noch einmal ganz lesen, hier wurden Suchergebnisse
ausgewertet:

- https://support.google.com/googleplay/android-developer/answer/14151465
- https://support.google.com/googleplay/android-developer/answer/13634081
- https://support.google.com/googleplay/android-developer/answer/17594752
- https://developer.android.com/identity/data/autobackup

## 6. Aufgabenteilung

Vorschlag von Lilly Tablet, von hier aus passend: **Hippominder führt**
(Umfang, Aufbau, Zeitpunkt), **Lilly Tablet** übernimmt Tablet, Testgeräte
und Vorbereitung des Google-Kontos. Android bekäme ein eigenes Repository,
damit es der Apple-App nicht in die Quere kommt.

