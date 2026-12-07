# FinanzTool unter Windows installieren

Dauert etwa 5 Minuten. Du brauchst Internet, aber **keine** Administrator-Rechte. Funktioniert unter
Windows 10 und Windows 11.

## 1. Installationsbefehl ausführen

1. Markiere die folgende Zeile **komplett** und kopiere sie (**Strg + C**). Auf GitHub geht das auch mit dem
   kleinen Kopier-Symbol rechts neben der Zeile:

   ```
   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/billBunter/FinanzTool-App/main/install/install.ps1 | iex"
   ```

2. Drücke die **Windows-Taste ⊞ + R**. Unten links öffnet sich ein kleines Fenster „Ausführen“.
3. Füge die Zeile ins Feld ein (**Strg + V**) und drücke **Enter**.

Es öffnet sich ein blaues oder schwarzes Fenster, in dem die Installation in vier Schritten (1/4 bis 4/4) läuft.
Beim ersten Mal dauert Schritt 3 ein bis zwei Minuten – einfach warten. Am Ende steht **„Fertig!“**, FinanzTool
öffnet sich im Browser, und das Fenster schließt sich nach 10 Sekunden von selbst.

## 2. FinanzTool benutzen

**Starten:** Doppelklick auf **FinanzTool** auf dem Desktop. Oder: Windows-Taste drücken, „FinanzTool“ tippen,
Enter. FinanzTool öffnet sich als Seite in deinem Browser (Edge, Chrome, Firefox …). Das ist so gewollt –
es läuft trotzdem nur auf deinem Computer.

> **Tipp:** Rechtsklick auf das FinanzTool-Symbol im Startmenü → **An Taskleiste anheften**. Dann reicht ein Klick.

**Beenden:** links in der Seitenleiste auf **⏻ Beenden** klicken, danach den Browser-Tab schließen.
Vergisst du das, ist es auch nicht schlimm – FinanzTool läuft dann im Hintergrund weiter, bis du den Computer
ausschaltest. Ein Klick auf das Symbol öffnet es wieder.

**Erste Schritte in der App:**
1. Links unter **Verwaltung → Konten & Daten** dein Konto anlegen (Name und Bank).
2. Im Online-Banking die Umsätze als **CSV** exportieren
   (N26: Umsätze exportieren; Raiffeisen/ELBA: „Umsatzliste“ als CSV – Dateinamen nicht ändern).
3. **Verwaltung → Kontoauszug einlesen**, die Datei auswählen, Vorschau prüfen, speichern.

## Updates

Kommen von selbst: Bei jedem Start schaut FinanzTool nach, ob es eine neue Version gibt, und installiert sie.
Du siehst dann kurz eine Mitteilung unten rechts. Vorher wird deine Datenbank automatisch gesichert.
Die aktuelle Version steht in der App links unten in der Seitenleiste.

## Deine Daten

Alles liegt im Ordner **FinanzTool-Daten** in deinem Benutzerordner (im Explorer: `C:\Users\<dein Name>\FinanzTool-Daten`;
oder Windows-Taste + R, `%USERPROFILE%\FinanzTool-Daten` eingeben, Enter). Deine Kontodaten bleiben auf deinem
Computer und werden nirgends hochgeladen. FinanzTool fragt im Internet nur nach, ob es eine neue Version gibt.

**Sichern:** ab und zu den Ordner **FinanzTool-Daten** auf einen USB-Stick oder eine externe Festplatte kopieren.
In der App gibt es außerdem den Knopf „💾 Backup erstellen“.

**Anderer Ordner:** In der App unter **Konten & Daten → Datenordner ändern** kannst du einen anderen Ordner wählen,
z. B. auf einer zweiten Festplatte. FinanzTool kopiert deine Daten dorthin, der alte Ordner bleibt als
Sicherheitskopie. Bitte keinen OneDrive-Ordner nehmen – das verträgt die Datenbank nicht gut.

## Wenn etwas nicht klappt

- **Nach dem Klick auf das Symbol passiert nichts:** 30 Sekunden warten (nach einem Update kann es dauern),
  dann noch einmal klicken.
- **Eine Fehlermeldung erscheint:** einen Screenshot davon schicken (**Windows-Taste + Shift + S**, Bereich
  aufziehen, dann in eine Nachricht einfügen). Wenn danach gefragt wird: Die Protokolle liegen in
  `%LOCALAPPDATA%\FinanzTool\logs\`.
- **Reparieren / neu installieren:** einfach Schritt 1 noch einmal machen. Deine Daten bleiben erhalten.

## Deinstallieren

Windows-Taste drücken, **PowerShell** tippen, Enter. Diese Zeile einfügen (Rechtsklick fügt ein) und Enter drücken:

```
Get-CimInstance Win32_Process | ? { $_.ExecutablePath -like "$env:LOCALAPPDATA\FinanzTool\*" } | % { Stop-Process -Id $_.ProcessId -Force }; Remove-Item -Recurse -Force "$env:LOCALAPPDATA\FinanzTool", "$([Environment]::GetFolderPath('Programs'))\FinanzTool.lnk", "$([Environment]::GetFolderPath('Desktop'))\FinanzTool.lnk"
```

Der Ordner **FinanzTool-Daten** mit deinen Daten bleibt dabei erhalten. Wenn du ihn auch nicht mehr brauchst,
lösch ihn im Explorer.
