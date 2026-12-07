# FinanzTool mit Docker Desktop (Windows und Mac)

Für alle, die Docker Desktop schon benutzen oder ausprobieren wollen. Wer FinanzTool einfach nur auf seinem PC oder
Mac verwenden möchte, nimmt besser die normale Installation ([Windows](Installation-Windows.md),
[Mac](Installation-macOS.md)) – die braucht kein Docker und aktualisiert sich von selbst.
Für einen Raspberry Pi, Heimserver oder ein NAS mit Linux: [Docker unter Linux](Installation-Docker.md).

Das Image `ghcr.io/billbunter/finanztool` enthält die App, Python und alle Pakete – **nicht** deine Daten. Die liegen
in einem normalen Ordner auf deinem Computer und werden in den Container eingehängt. Container stoppen, löschen oder
aktualisieren lässt sie unberührt.

## 1. Docker Desktop installieren

Von [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/) laden und installieren,
dann Docker Desktop starten. Unter Windows richtet der Installer WSL 2 ein (eventuell ist ein Neustart nötig).
Am Mac die Version für deinen Prozessor wählen (Apple-Chip oder Intel).

Prüfen (PowerShell bzw. Terminal): `docker compose version` zeigt eine Versionsnummer.

## 2. FinanzTool einrichten

**Windows** – PowerShell öffnen (Windows-Taste, „PowerShell“ tippen, Enter) und Zeile für Zeile einfügen:

```powershell
mkdir $HOME\finanztool; cd $HOME\finanztool
curl.exe -fsSLO https://raw.githubusercontent.com/billBunter/FinanzTool-App/main/docker/docker-compose.yml
mkdir data
docker compose pull
docker compose up -d
```

**Mac** – Terminal öffnen (⌘ + Leertaste, „Terminal“ tippen, Enter):

```bash
mkdir -p ~/finanztool && cd ~/finanztool
curl -fsSLO https://raw.githubusercontent.com/billBunter/FinanzTool-App/main/docker/docker-compose.yml
mkdir -p data
docker compose pull
docker compose up -d
```

Dann im Browser: **http://localhost:8501**. In Docker Desktop erscheint der Container „finanztool“ unter
**Containers**; ein Klick auf `8501:8501` öffnet die App ebenfalls.

> `docker compose pull` holt die neueste Version. Ohne diesen Schritt nimmt Docker ein schon vorhandenes,
> eventuell älteres Image. Welche Version läuft, steht in der App links unten in der Seitenleiste.

## Starten und Beenden

- Der Container läuft, solange Docker Desktop läuft, und startet mit Docker Desktop von selbst wieder.
  Soll FinanzTool nach dem Anmelden immer bereitstehen: in Docker Desktop unter **Settings → General**
  „Start Docker Desktop when you sign in“ einschalten.
- Anhalten: in Docker Desktop beim Container auf ⏹ klicken, oder `docker compose stop` im Ordner `finanztool`.
  Wieder starten: ▶ bzw. `docker compose start`.

## Aktualisieren

Im Ordner `finanztool` (Windows: `cd $HOME\finanztool`, Mac: `cd ~/finanztool`):

```
docker compose pull
docker compose up -d
```

Was neu ist, steht unter [Releases](https://github.com/billBunter/FinanzTool-App/releases). Eine feste Version statt
der neuesten: in `docker-compose.yml` `:latest` durch z. B. `:1.5` ersetzen.

## Deine Daten

Alles liegt im Ordner **data** in `finanztool` – Windows: `C:\Users\<dein Name>\finanztool\data`,
Mac: `~/finanztool/data`:

- `finanzen.db` – die Datenbank
- `statements/` – die eingelesenen Original-Kontoauszüge
- `backups/` – automatische Sicherungen vor jedem Import (die letzten 20)

**Sichern:** ab und zu den Ordner `data` auf einen USB-Stick oder eine externe Festplatte kopieren.

**Anderer Ordner:** Den Datenordner bestimmt die Zeile `- ./data:/data` in `docker-compose.yml` (die Einstellung
„Datenordner ändern“ in der App gibt es in Docker nicht). Zum Beispiel `- D:/FinanzTool-Daten:/data` (Windows) oder
`- /Volumes/Platte/Finanzen:/data` (Mac), danach `docker compose up -d`. Bitte keinen OneDrive- oder
iCloud-Ordner nehmen – das verträgt die Datenbank nicht gut.

**Von der normalen Installation umsteigen:** dort FinanzTool beenden und den Inhalt von `FinanzTool-Daten` in
den Ordner `data` kopieren. Danach nur noch an einer Stelle importieren – zwei Datenbanken lassen sich nicht
zusammenführen.

## Sicherheit

FinanzTool hat keinen Login. Mit der mitgelieferten `docker-compose.yml` ist es auch von anderen Geräten im selben
Netz erreichbar (`http://<name-des-computers>:8501`) – praktisch zu Hause, aber nicht im WLAN von Café oder Hotel.
Nur auf diesem Computer erreichbar machen: in `docker-compose.yml` die Zeile `- "8501:8501"` ändern zu
`- "127.0.0.1:8501:8501"`, danach `docker compose up -d`.

## Wenn etwas nicht klappt

- **Seite lädt nicht:** Läuft Docker Desktop? Dann `docker compose ps` (steht dort „healthy“?) und
  `docker compose logs` im Ordner `finanztool`.
- **„port is already allocated“:** Port 8501 benutzt schon ein anderes Programm (z. B. eine zweite
  Streamlit-App). In `docker-compose.yml` `"8501:8501"` ändern zu `"8502:8501"` und die App unter
  http://localhost:8502 öffnen.
- **„container name "/finanztool" is already in use“:** Es gibt schon einen Container mit diesem Namen.
  Den alten in Docker Desktop löschen (Daten im eingehängten Ordner bleiben erhalten) oder in `docker-compose.yml`
  `container_name` ändern.

## Entfernen

Im Ordner `finanztool`: `docker compose down`, dann in Docker Desktop unter **Images** das Image
`ghcr.io/billbunter/finanztool` löschen. Der Ordner `data` mit deinen Daten bleibt – wenn du ihn nicht mehr
brauchst, selbst löschen.
