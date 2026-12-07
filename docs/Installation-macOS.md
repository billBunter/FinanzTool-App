# FinanzTool auf dem Mac installieren

Dauert etwa 5 Minuten. Du brauchst Internet, aber **kein** Administrator-Passwort. Funktioniert auf jedem Mac
mit macOS 11 (Big Sur) oder neuer, egal ob mit Apple-Chip (M1, M2 …) oder Intel.

## 1. Terminal öffnen

Das Terminal ist ein Programm, in das man Befehle eintippt. Du brauchst es nur dieses eine Mal.

1. Drücke **Cmd ⌘ + Leertaste**. In der Mitte des Bildschirms erscheint ein Suchfeld (Spotlight).
2. Tippe **Terminal** und drücke **Enter**.
3. Es öffnet sich ein Fenster mit etwas Text und einem blinkenden Strich.

## 2. Installationsbefehl einfügen

1. Markiere die folgende Zeile **komplett** und kopiere sie (**Cmd ⌘ + C**). Auf GitHub geht das auch
   mit dem kleinen Kopier-Symbol rechts neben der Zeile:

   ```
   curl -fsSL https://raw.githubusercontent.com/billBunter/FinanzTool-App/main/install/install.sh | bash
   ```

2. Klicke ins Terminal-Fenster und füge sie ein (**Cmd ⌘ + V**).
3. Drücke **Enter**.

Jetzt läuft die Installation in vier Schritten (1/4 bis 4/4). Beim ersten Mal dauert Schritt 3 ein bis zwei
Minuten – einfach warten. Am Ende steht **„Fertig!“**, und FinanzTool öffnet sich im Browser.

Danach kannst du das Terminal schließen (**Cmd ⌘ + Q**). Du brauchst es nicht mehr.

## 3. FinanzTool benutzen

**Starten:** Öffne im Finder den Ordner **Programme** und klicke doppelt auf **FinanzTool**. Oder:
**Cmd ⌘ + Leertaste**, „FinanzTool“ tippen, Enter. FinanzTool öffnet sich als Seite in deinem Browser
(Safari, Chrome …). Das ist so gewollt – es läuft trotzdem nur auf deinem Mac.

> **Tipp:** Zieh das FinanzTool-Symbol aus dem Ordner Programme ins Dock (die Leiste unten am Bildschirm).
> Dann reicht ein Klick.

**Beenden:** links in der Seitenleiste auf **⏻ Beenden** klicken, danach das Browserfenster schließen.
Vergisst du das, ist es auch nicht schlimm – FinanzTool läuft dann einfach im Hintergrund weiter, bis du den
Mac ausschaltest. Ein Klick auf das Symbol öffnet es wieder.

**Erste Schritte in der App:**
1. Links unter **Verwaltung → Konten & Daten** dein Konto anlegen (Name und Bank).
2. In der Banking-App bzw. im Online-Banking die Umsätze als **CSV** exportieren
   (N26: Umsätze exportieren; Raiffeisen/ELBA: „Umsatzliste“ als CSV – Dateinamen nicht ändern).
3. **Verwaltung → Kontoauszug einlesen**, die Datei auswählen, Vorschau prüfen, speichern.

## Updates

Kommen von selbst: Bei jedem Start schaut FinanzTool nach, ob es eine neue Version gibt, und installiert sie.
Du siehst dann kurz eine Mitteilung oben rechts. Vorher wird deine Datenbank automatisch gesichert.
Die aktuelle Version steht in der App links unten in der Seitenleiste.

## Deine Daten

Alles liegt im Ordner **FinanzTool-Daten** in deinem Benutzerordner (im Finder: Menü **Gehe zu → Benutzerordner**).
Deine Kontodaten bleiben auf deinem Mac und werden nirgends hochgeladen. FinanzTool fragt im Internet nur nach,
ob es eine neue Version gibt.

**Sichern:** Wenn du Time Machine benutzt, ist der Ordner automatisch dabei. Sonst ab und zu den Ordner
**FinanzTool-Daten** auf einen USB-Stick kopieren. In der App gibt es außerdem den Knopf „💾 Backup erstellen“.

**Anderer Ordner:** In der App unter **Konten & Daten → Datenordner ändern** kannst du einen anderen Ordner wählen,
z. B. auf einer externen Festplatte. FinanzTool kopiert deine Daten dorthin, der alte Ordner bleibt als
Sicherheitskopie. Bitte keinen iCloud-Drive-Ordner nehmen – das verträgt die Datenbank nicht gut.

## Wenn etwas nicht klappt

- **Nach dem Klick auf das Symbol passiert nichts:** 30 Sekunden warten (nach einem Update kann es dauern),
  dann noch einmal klicken.
- **Eine Fehlermeldung erscheint:** einen Screenshot davon schicken (**Cmd ⌘ + Shift + 4**, dann einen Bereich
  aufziehen; das Bild landet auf dem Schreibtisch). Wenn danach gefragt wird: Die Protokolle liegen in
  `~/Library/Application Support/FinanzTool/logs/`.
- **Reparieren / neu installieren:** einfach Schritt 1 und 2 noch einmal machen. Deine Daten bleiben erhalten.

## Deinstallieren

Terminal öffnen (siehe oben), diese Zeile einfügen und Enter drücken:

```
lsof -ti tcp:8517 -sTCP:LISTEN | xargs kill; rm -rf /Applications/FinanzTool.app ~/Applications/FinanzTool.app "$HOME/Library/Application Support/FinanzTool"
```

Der Ordner **FinanzTool-Daten** mit deinen Daten bleibt dabei erhalten. Wenn du ihn auch nicht mehr brauchst,
zieh ihn in den Papierkorb.
