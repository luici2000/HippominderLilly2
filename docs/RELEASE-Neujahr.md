# Neujahrs-Release 3.2.0

Ziel: am 1. Januar 2027 im App Store. Vorbereitet am 22.12.2026 in der
Cloud, dort nicht gebaut.

## Zeitplan

| Wann | Was | Wer |
|---|---|---|
| 23.–26.12. | Bauen, `⌘U`, auf iPhone, iPad und Uhr ansehen | Mac |
| bis 27.12. | Entscheiden: Logbuch hinein oder in 3.3 | Mathias |
| 27.12. | iCloud-Schema auf Production, Bildschirmfotos | Mac |
| 28.12. | Hochladen, einreichen, Freigabe **von Hand** wählen | Mac, Mathias |
| 1.1. | „Diese Version freigeben" drücken | Mathias |

Apple nennt als Richtwert: mindestens 50 % der Einreichungen in unter 24
Stunden, 90 % in unter 48. Eine Ankündigung zu den Feiertagen 2026 stand
am 22.12. nicht auf developer.apple.com/news. Ob App Store Connect ein
Banner zeigt, sieht man erst nach dem Anmelden.

## Muss vorher erledigt sein

- [ ] **iCloud-Schema auf Production.** Apps aus dem Store sehen nur die
      Production-Umgebung. Erst mit dem fertigen Stand am Gerät je ein
      Pferd (und mit Logbuch einen Eintrag) anlegen, dann in der CloudKit
      Console → Container `iCloud.com.roboterwerk.HippominderLilly2` →
      „Deploy Schema Changes". Felder lassen sich danach nicht mehr löschen.
      Ohne diesen Schritt gleicht die Store-Version nichts ab.
- [ ] **Datenschutz-Seite erreichbar?** GitHub Pages einschalten (`/docs`)
      und https://luici2000.github.io/HippominderLilly2/privacy-policy.html
      aufrufen. Der neue Text muss auf dem veröffentlichten Branch liegen.
- [ ] **In-App-Kauf** `com.roboterwerk.HippominderLilly2.pro` in App Store
      Connect angelegt und bei der ersten Einreichung mit angehängt.
- [ ] **Bildschirmfotos** neu, mit dem springenden Pferd: iPhone, iPad,
      Uhr (und Mac, falls dabei).
- [ ] Buildnummer höher als alles bisher Hochgeladene (jetzt 3).
- [ ] Texte aus `docs/appstore-texte-3.2.0.md` einsetzen.

## Mac: Achtung

Dem Projekt fehlt die **App-Sandbox**, und die verlangt der Mac App Store.
Einschalten heißt auch: Rechte für Netz, Kalender, Kontakte, Fotos und
ausgewählte Dateien setzen, und die Daten liegen danach an einem anderen
Ort. Das gehört nicht unter Zeitdruck. **Vorschlag: zu Neujahr iPhone,
iPad und Uhr, der Mac kommt nach.**

## Schon erledigt (Cloud)

- [x] Version 3.2.0 (3) in allen Targets
- [x] `PrivacyInfo.xcprivacy` für App und Uhr. In Xcode prüfen: Archiv →
      „Generate Privacy Report".
- [x] Store-Texte in fünf Sprachen, Längen nachgezählt
- [x] Datenschutz- und Hilfeseite nennen jetzt iCloud (vorher „keine Cloud")
- [x] Kaufseite: E-Mail und Kalender standen als Pro-Funktion da, sind aber
      kostenlos. Entfernt. Die Zeilen kamen außerdem unübersetzt an.
- [x] „Beta-Testphase" erscheint nur noch in Debug-Builds
