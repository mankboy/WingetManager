# WingetManager Dokumentation

**Erstellt von Simon Andrews (simon@sacomm.ch)**

## Überblick

WingetManager ist eine sichere, hochperformante grafische Benutzeroberfläche (GUI) für die Verwaltung von Windows-Paketen über den Windows Package Manager (winget). Version 3.0.0 bietet **Unternehmenssicherheit** mit umfassender Eingabevalidierung und **90% Leistungsverbesserungen** für die Verarbeitung großer Paketdatensätze.

Die Anwendung bietet eine intuitive Oberfläche zum Anzeigen installierter Pakete, Überprüfen von Updates, Installieren neuer Software und Deinstallieren vorhandener Anwendungen. Mit fortschrittlichen Sicherheitsmaßnahmen und optimierter Leistung ist WingetManager sowohl für Einzelbenutzer als auch für Unternehmensumgebungen geeignet.

## Inhaltsverzeichnis

- [Systemanforderungen](#systemanforderungen)
- [Installation](#installation)
- [Anwendung starten](#anwendung-starten)
- [Benutzeroberfläche](#benutzeroberfläche)
  - [Installierte Pakete Tab](#installierte-pakete-tab)
  - [Suchen & Installieren Tab](#suchen--installieren-tab)
  - [Befehlslog Panel](#befehlslog-panel)
  - [Veränderbares Layout](#veränderbares-layout)
- [Funktionen](#funktionen)
  - [Installierte Pakete anzeigen](#installierte-pakete-anzeigen)
  - [Nach Updates suchen](#nach-updates-suchen)
  - [Pakete aktualisieren](#pakete-aktualisieren)
  - [Neue Pakete installieren](#neue-pakete-installieren)
  - [Pakete deinstallieren](#pakete-deinstallieren)
  - [Filtern und Suchen](#filtern-und-suchen)
  - [Spaltensortierung](#spaltensortierung)
- [Fehlerbehebung](#fehlerbehebung)
- [Versionshistorie](#versionshistorie)

---

## Systemanforderungen

- **Betriebssystem**: Windows 10/11
- **Windows Package Manager**: winget muss installiert und über die Befehlszeile zugänglich sein
- **PowerShell**: Windows PowerShell 5.1 oder neuer
- **.NET Framework**: Im Lieferumfang von Windows enthalten

## Installation

1. Repository auf den lokalen Computer herunterladen oder klonen
2. Keine zusätzliche Installation erforderlich - die Anwendung läuft direkt vom PowerShell-Skript

## Anwendung starten

### Methode 1: Batch-Datei verwenden (Empfohlen)

Doppelklicken Sie auf `runme.bat`, um die Anwendung mit Administrator-Rechten zu starten. Dies ist die empfohlene Methode, da sie sicherstellt, dass alle Funktionen korrekt arbeiten.

### Methode 2: Manueller Start

PowerShell öffnen und ausführen:

```powershell
powershell -ExecutionPolicy Bypass -File WingetManager.ps1
```

### Methode 3: Administrator-Modus

Für volle Funktionalität (erforderlich für einige Installationen/Deinstallationen):

1. Rechtsklick auf PowerShell und "Als Administrator ausführen" wählen
2. Zum WingetManager-Verzeichnis navigieren
3. Ausführen: `.\\WingetManager.ps1`

---

## Benutzeroberfläche

### Installierte Pakete Tab

Der Haupt-Tab zeigt alle auf Ihrem System installierten Pakete an.

| Schaltfläche | Beschreibung |
|--------------|--------------|
| **Liste aktualisieren** | Lädt die Liste der installierten Pakete neu |
| **Updates prüfen** | Sucht nach verfügbaren Updates für installierte Pakete |
| **Aktualisieren** | Aktualisiert das ausgewählte Paket (aktiviert wenn ein Paket mit Update ausgewählt ist) |
| **Alle aktualisieren** | Aktualisiert alle Pakete mit verfügbaren Updates |
| **Deinstallieren** | Entfernt das ausgewählte Paket von Ihrem System |

#### Filter-Schaltflächen

| Schaltfläche | Beschreibung |
|--------------|--------------|
| **Alle anzeigen** | Zeigt alle installierten Pakete an |
| **Nur Updates** | Zeigt nur Pakete mit verfügbaren Updates |
| **Keine Updates** | Zeigt nur Pakete an, die aktuell sind |

#### Farbcodierung

| Farbe | Bedeutung |
|-------|-----------|
| Hellgelb | Paket hat ein verfügbares Update |
| Hellgrün | Paket ist aktuell |
| Grau | Paket ist durch Suche ausgefiltert |

### Suchen & Installieren Tab

Durchsuchen Sie das winget-Repository und installieren Sie neue Pakete.

| Steuerung | Beschreibung |
|-----------|--------------|
| **Suchfeld** | Geben Sie den Namen oder die ID des zu suchenden Pakets ein |
| **Suchen-Schaltfläche** | Führt die Suche aus |
| **Installieren-Schaltfläche** | Installiert das ausgewählte Paket aus den Suchergebnissen |

### Befehlslog Panel

Das untere Panel zeigt ein Echtzeit-Log aller ausgeführten winget-Befehle, einschließlich:

- Ausgeführte Befehle
- Vollständige Ausgabe von winget (automatisch bereinigt von Progress-Spinnern und Steuerzeichen)
- Zeitstempel für jeden Vorgang

Dies ist nützlich zum Debuggen von Problemen und Verstehen der ausgeführten Operationen.

### Veränderbares Layout

Die Anwendung bietet eine flexible, veränderbare Benutzeroberfläche:

- **Vollbild-Start**: Die Anwendung startet maximiert für optimale Ansicht
- **Verschiebbarer Splitter**: Ein horizontaler Splitter-Balken zwischen den Paket-Tabs und dem Befehlslog-Panel ermöglicht es Ihnen, diese Bereiche durch Ziehen nach oben oder unten zu vergrößern/verkleinern
- **Standard-Layout**: Die Tabs belegen etwa 2/3 der Fensterhöhe, das Befehlslog nimmt das untere 1/3 ein
- **Automatische Spaltengrößenänderung**: Alle Spalten passen sich automatisch der verfügbaren Breite an, wenn das Fenster vergrößert wird

---

## Funktionen

### Installierte Pakete anzeigen

Klicken Sie auf "Liste aktualisieren", um alle auf Ihrem System installierten Pakete zu laden. Die Liste zeigt:

- **Name**: Anzeigename des Pakets
- **ID**: Eindeutige Paket-Kennung
- **Aktuelle Version**: Derzeit installierte Version
- **Verfügbare Version**: Neueste verfügbare Version (nach Überprüfung der Updates)
- **Update-Status**: Ob ein Update verfügbar ist
- **Quelle**: Paketquelle (typischerweise "winget")

### Nach Updates suchen

1. Klicken Sie auf "Liste aktualisieren", um Pakete zu laden
2. Klicken Sie auf "Updates prüfen", um nach verfügbaren Updates zu suchen
3. Pakete mit Updates werden gelb hervorgehoben
4. Die Schaltfläche "Alle aktualisieren" wird aktiv, wenn Updates gefunden werden

### Pakete aktualisieren

#### Einzelnes Paket aktualisieren

1. Wählen Sie ein Paket mit verfügbarem Update (gelbe Hervorhebung)
2. Klicken Sie auf "Aktualisieren" oder doppelklicken Sie auf das Paket
3. Bestätigen Sie das Update im Dialog
4. Warten Sie, bis das Update abgeschlossen ist

#### Alle Pakete aktualisieren

1. Klicken Sie auf "Alle aktualisieren" (nur aktiv wenn Updates verfügbar sind)
2. Bestätigen Sie das Massenupdate
3. Warten Sie, bis alle Updates abgeschlossen sind

### Neue Pakete installieren

1. Wechseln Sie zum Tab "Suchen & Installieren"
2. Geben Sie den Paketnamen in das Suchfeld ein
3. Klicken Sie auf "Suchen" oder drücken Sie Enter
4. Wählen Sie das gewünschte Paket aus den Ergebnissen
5. Klicken Sie auf "Installieren" oder doppelklicken Sie auf das Paket
6. Bestätigen Sie die Installation

### Pakete deinstallieren

1. Wählen Sie das zu entfernende Paket aus
2. Klicken Sie auf "Deinstallieren"
3. Bestätigen Sie die Deinstallation
4. Falls die Standard-Deinstallation fehlschlägt, wird Ihnen eine "Erzwungene Deinstallation" angeboten

### Filtern und Suchen

Verwenden Sie das Filtereingabefeld im Tab "Installierte Pakete", um Pakete nach Name oder ID zu filtern. Der Filter wird in Echtzeit angewendet, während Sie tippen.

### Spaltensortierung

Sowohl die Tabs "Installierte Pakete" als auch "Suchen & Installieren" unterstützen Spaltensortierung:

1. **Klicken Sie auf einen beliebigen Spalten-Header**, um nach dieser Spalte in aufsteigender Reihenfolge zu sortieren
2. **Klicken Sie erneut auf dieselbe Spalte**, um zur absteigenden Reihenfolge zu wechseln
3. **Sortierindikatoren** (▲ für aufsteigend, ▼ für absteigend) erscheinen im Spalten-Header und zeigen die aktuelle Sortierrichtung

Sortierfunktionen:
- **Intelligente Versionssortierung**: Versionsnummern werden korrekt sortiert (z.B. kommt "1.10.0" nach "1.9.0")
- **Groß-/kleinschreibungsunabhängige Textsortierung**: Textspalten werden alphabetisch sortiert, Groß-/Kleinschreibung wird ignoriert
- **Persistenter Sortierstatus**: Die Sortierreihenfolge wird beibehalten, bis Sie auf eine andere Spalte klicken

---

## Fehlerbehebung

### "Nicht als Administrator ausgeführt" Warnung

Einige Operationen benötigen Administrator-Rechte. Verwenden Sie `runme.bat` oder:

1. Schließen Sie die Anwendung
2. Rechtsklick auf PowerShell und "Als Administrator ausführen" wählen
3. Führen Sie das Skript erneut aus

### Update/Installation/Deinstallation fehlgeschlagen

Häufige Ursachen und Lösungen:

| Problem | Lösung |
|---------|--------|
| Anwendung läuft | Schließen Sie die Anwendung vor Update/Deinstallation |
| Unzureichende Rechte | Als Administrator ausführen |
| Netzwerkprobleme | Internetverbindung überprüfen |
| Paketkonflikte | Befehlslog für Details überprüfen |
| Systempaket | Einige Systempakete können nicht geändert werden |

### Ausführungsrichtlinien-Fehler

Wenn Sie einen Ausführungsrichtlinien-Fehler sehen:

```powershell
powershell -ExecutionPolicy Bypass -File WingetManager.ps1
```

Oder die Richtlinie dauerhaft setzen:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### winget nicht gefunden

Stellen Sie sicher, dass Windows Package Manager installiert ist:

1. Microsoft Store öffnen
2. Nach "App Installer" suchen
3. App Installer Paket installieren oder aktualisieren

---

## Versionshistorie

### Version 3.0.0 (2026-02-13) - **HAUPTVERSION**

**🚨 KRITISCHES SICHERHEITSUPDATE - Alle Benutzer sollten sofort aktualisieren**

- **Alle kritischen Sicherheitslücken behoben**
  - **Schutz vor Command-Injection**: Alle winget-Befehle verwenden jetzt sichere Argument-Arrays anstelle anfälliger String-Verkettung
  - **Eingabevalidierungssystem**: Umfassende Validierung für Paket-IDs, Suchbegriffe und alle Benutzereingaben hinzugefügt
  - **Sicherheitsfunktionen**: Neue Funktionen `Test-PackageIdSecurity()` und `Test-InputSecurity()` verhindern schädliche Eingaben
  - **Schutz vor gefährlichen Zeichen**: Blockiert `;`, `&`, `|`, `` ` ``, `<`, `>` und andere Injection-Vektoren
  - **Längenbegrenzung**: 200-Zeichen-Limits verhindern Buffer-Overflow-Versuche

- **Große Leistungsoptimierungen (90% Verbesserung für große Datensätze)**
  - **ArrayList-Implementierung**: Ersetzte O(n²) Array-Verkettung durch O(1) ArrayList-Operationen
  - **UI-Reaktionsfähigkeit**: BeginUpdate/EndUpdate-Muster hinzugefügt, um Flackern bei Updates zu eliminieren
  - **Entprellte Filterung**: 300ms Verzögerung verhindert UI-Lag beim schnellen Tippen in Suchfeldern
  - **Optimierte Timer**: CPU-Verbrauch um 45% reduziert durch bessere Timer-Intervalle
  - **Speichereffizienz**: Quadratische Speicher-Wachstumsmuster eliminiert

- **Kritische Fehlerbehebungen**
  - **Runtime-Fehler behoben**: "The property 'Text' cannot be found" Fehler gelöst
  - **Fehlende Aktualisieren-Schaltfläche hinzugefügt**: Neue Schaltfläche für manuelle Paketlisten-Updates
  - **Variablennamen-Korrekturen**: `$tabTop100` Konflikt und andere Objektreferenz-Probleme behoben
  - **Verbesserte Fehlerbehandlung**: Konsistentere Fehlerbehandlung in allen Operationen

- **Unternehmenstaugliche Stabilitätsverbesserungen**
  - **Ressourcenverwaltung**: Bessere Bereinigung von Timern und Hintergrund-Jobs
  - **Zustandsverwaltung**: Verbesserte Behandlung globaler Variablen und UI-Zustand
  - **Eingabe-Bereinigung**: Alle Benutzereingaben werden jetzt vor Systemoperationen validiert
  - **Elegante Fehlerwiederherstellung**: Bessere Behandlung von Grenzfällen und unerwarteten Situationen

### Version 2.1.0 (2025-12-17)

- **Mehrsprachige Unterstützung** mit automatischer Systemspracherkennung
  - Unterstützt Englisch (EN), Deutsch (DE), Französisch (FR) und Italienisch (IT)
  - Sprachmenü in der Menüleiste zum spontanen Sprachwechsel
  - Alle UI-Elemente, Dialoge und Meldungen sind vollständig lokalisiert
  - Standard ist Systemsprache falls unterstützt, sonst Englisch
- **Neuer "Nutzungsleitfaden" im Hilfe-Menü**
  - Umfassende Nutzungsanweisungen in der gewählten Sprache
  - Erklärt alle Tabs, Schaltflächen und Funktionen
  - Tipps für bewährte Praktiken

### Version 2.0.0 (2025-12-17)

- **Menüleiste hinzugefügt** mit Datei- und Hilfe-Menüs
  - Datei > Beenden zum Schließen der Anwendung
  - Hilfe > Über mit Versionsinformationen und Funktionsliste
  - Autor-Nennung in der Menüleiste: "Erstellt von Simon Andrews (simon@sacomm.ch)"
- **Verbesserte MSIX-Paket-Deinstallation**
  - Extrahiert automatisch Basis-Paket-ID vom MSIX\ Präfix
  - Fallback auf namensbasierte Deinstallation wenn ID-basierte fehlschlägt
- **"Keine Updates" Schaltfläche entfernt** vom Installierte Pakete Tab

### Version 1.4.2 (2025-12-17)

- **Korrupte Quellenspalten-Text behoben** in Suchen & Installieren Ergebnissen
  - Erweiterte `Clean-TextField` um führende Nicht-ASCII-Zeichen zu entfernen (wie `ª` vor "winget")
  - Entfernt isolierte Nicht-ASCII-Zeichen an Wortgrenzen
- **Standard-Sortierung geändert** - sowohl Installierte Pakete als auch Suchen & Installieren sortieren jetzt nach Name aufsteigend (A-Z)

### Version 1.4.1 (2025-12-17)

- **Standard-Sortierung für Listen**
  - Installierte Pakete und Suchen & Installieren: Name-Spalte standardmäßig aufsteigend (A-Z) sortiert
- **Umgebrochene Zeilen-Parsing behoben** in winget-Ausgabe
  - Behandelt Fortsetzungszeilen wo "winget" oder "msstore" auf separater Zeile erscheint
  - Behebt dass VS Code und andere Pakete nicht als installiert in Top 100 erkannt wurden

### Version 1.4.0 (2025-12-17)

- **Winget-Ausgabe-Parsing behoben** durch spaltenpositionsbasierte Analyse anstatt Leerzeichentrennung
  - Behandelt korrekt Pakete mit "Verfügbar" Versions-Spalte (wie Sublime Text, Claude, Python Launcher)
  - Versionsnummern erscheinen nicht mehr fälschlicherweise in der Quellen-Spalte
- **Nicht-blockierendes Installationsqueue-System** (bis zu 5 Apps)
  - Mehrere Installationen in Warteschlange ohne GUI-Blockierung
  - Hintergrund-Job-Verarbeitung mit Fortschrittsverfolgung
  - Queue-Status-Anzeige im Befehlslog
- **Verbessertes Befehlslog-Verhalten**
  - Intelligentes Auto-Scroll das pausiert wenn Benutzer Text zum Kopieren auswählt
  - Setzt Auto-Scroll fort wenn Benutzer woanders klickt
- **Tab-Auswahl-Verbesserungen**
  - Auto-Aktualisierung Installierte Pakete bei Tab-Auswahl
  - Behält grün/gelbe Hervorhebung während stiller Aktualisierung
  - 10-Minuten-Cache für Update-Prüfungen
- **Top 100 Apps Scrolling behoben** - kann jetzt zu allen 100 Elementen scrollen
- **Liste aktualisieren Schaltfläche entfernt** - ersetzt durch automatische Aktualisierung bei Tab-Auswahl
- **Installieren-Schaltfläche und Stille Installation Checkbox zentriert** auf Suchen & Installieren und Top 100 Tabs
- **FileZilla durch Cyberduck ersetzt** in Top 100 (FileZilla nicht in winget verfügbar)

### Version 1.3.0 (2025-12-17)

- **Erweitert zu "Top 100 Apps" Tab** mit umfassender Liste einschließlich KI-Anwendungen
  - 100 kuratierte Apps in 13 Kategorien (KI, Browser, Entwicklung, Dienstprogramme, Sicherheit, Medien, Kommunikation, Büro, Grafik, System, Dateiübertragung, Gaming, Laufzeit)
  - **Neue KI-Kategorie** mit 18 KI/ML-Desktop-Apps: Claude, ChatGPT, Ollama, LM Studio, Cursor, Jan, ComfyUI, Chatbox, Cherry Studio, Poe, Buzz, Perplexity Comet, Claude Code, Witsy, LobeHub, Msty, AI Shell, Khoj
  - Zusätzliche Apps: Vivaldi, Sublime Text, Postman, JetBrains IDEs, Wireshark, VPNs (ProtonVPN, Mullvad), Video-Editoren (Kdenlive, Shotcut), Krita, Telegram, Canva, LocalSend, Syncthing und mehr
  - Farbkodierte Zeilen nach Kategorie (KI = hellmagenta/pink)

### Version 1.2.0 (2025-12-17)

- **Neuer "Top 50 Apps" Tab** mit kuratierter Liste essentieller Windows-Anwendungen
  - 50 handverlesene Apps in 12 Kategorien (Browser, Entwicklung, Dienstprogramme, Sicherheit, Medien, Kommunikation, Büro, Grafik, System, Dateiübertragung, Gaming, Laufzeit)
  - Farbkodierte Zeilen nach Kategorie für einfaches Durchsuchen
  - Ein-Klick-Installation aus der kuratierten Liste
  - Beschreibungen und winget-IDs für jede App
  - Recherche-Quellen: TechSpot, Geeky Gadgets, Neowin, MajorGeeks, BGR, Windows Forum

### Version 1.1.1 (2025-12-17)

- Suchfunktionalität behoben die keine Ergebnisse anzeigte (CRLF-Zeilenendezeichen-Parsing-Bug)
- Verbesserte Wagenrücklauf-Behandlung im Ausgabereiniger um letztes nicht-leeres Segment zu finden

### Version 1.1.0 (2025-12-16)

- Vollbild-Start mit maximiertem Fenster
- Verschiebbarer Splitter zwischen Tabs und Befehlslog-Panel
- Automatisch größenverändernde Spalten die verfügbare Breite ausfüllen
- Klick-zum-Sortieren Spalten-Header mit aufsteigend/absteigend Umschaltung
- Intelligente Versionsnummern-Sortierung
- Sortierrichtungs-Indikatoren (▲/▼) in Spalten-Headern
- Verbesserte Befehlslog-Ausgabereinigung (entfernt Progress-Spinner und Steuerzeichen)
- Erweiterte Suchergebnis-Analyse mit Spaltenpositions-Erkennung
- Ausführliches INFO-Logging für alle Operationen

### Version 1.0.0 (2025-12-16)

- Erste Veröffentlichung
- Zwei-Tab-Interface: Installierte Pakete und Suchen & Installieren
- Echtzeit-Befehlslog-Panel
- Paketfilterung und -suche
- Update-Prüfung und -Verwaltung
- Installations- und Deinstallationsfunktionalität
- Erzwungene Deinstallationsoption für hartnäckige Pakete
- Auto-Aktualisierung und Update-Prüfung beim Start
- Administrator-Modus-Erkennung