# Releaseprotokoll 0.4.2

Stand: 5. Dezember 2026. **Vorbereitet, noch nicht veröffentlicht.** Version 0.4.2 (Build 8) folgt auf den veröffentlichten Release 0.4.1 (Build 7).

## Umfang

- Vereinheitlichte Dateiaktionen aus PR #39: Kontextmenü per Rechtsklick, Panelansicht in der Kopfzeile, sichtbare Konfliktentscheidungen, überarbeitetes Mehrfachumbenennen und Synchronisationsfenster, eigenständiges Einstellungsfenster.
- UI-Konsistenz und Fehlerbehebungen aus PR #41: hervorgehobene Hauptaktionen, Pfadkürzung am Anfang, zentrierte Tabellenzeilen, gemeinsame Dialogmetriken, deutsche Systemtexte (`CFBundleDevelopmentRegion` = `de`), sichtbare „..“-Zeile nach Aktualisierung, korrekte Fenstergröße beim ersten Start, angepasste Namensspalte in schmalen Panels.

`docs/releases/0.4.2.md` speist Website und GitHub Notes. Website-Version und README verwenden 0.4.2 (Build 8).

## Prüfungen

- `make test`: 249 Testfälle ohne Fehler, neun reguläre Skips; Appcast-Prüfung erfolgreich. Neue `AppStyleTests` separat erfolgreich.
- Lokaler Release-Build `./scripts/build-app.sh release universal`: Bundle 0.4.2 (8) mit arm64 und x86_64, ad hoc signiert.
- Website-Build (`npm ci && npm run build`): 19 Seiten, Einzelseite `release-notes/0.4.2/` erzeugt.
- Oberfläche in einer separaten App-Kopie mit eigener Bundle-ID geprüft: Erststart 1180 × 760, „..“ sichtbar, „Byte“, Spalten passen, Primärtönung im Fenster Remote-Arbeitskopien.

## Offen

- Release-Bilder: Website und 0.4.2-Notes verwenden keine neuen Aufnahmen; die Dokumentationsseiten zeigen weiterhin die 0.4.1-Bilder. Die aktualisierten Dialoge sind darin noch nicht zu sehen.
- Veröffentlichung: PR mergen, auf `main` den Tag `v0.4.2` pushen. Der Release-Workflow baut, signiert, notarisiert und veröffentlicht die Universal-Pakete samt Appcast.
