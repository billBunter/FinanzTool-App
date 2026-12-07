# FinanzTool mit Docker unter Linux (Raspberry Pi, Heimserver, NAS)

Für alle, die FinanzTool dauerhaft auf einem Rechner im Heimnetz laufen lassen wollen und dann von jedem Gerät
im WLAN im Browser öffnen. Für einen einzelnen PC oder Mac ist die normale Installation einfacher
([Windows](Installation-Windows.md), [Mac](Installation-macOS.md)); Docker auf Windows oder Mac:
[Docker Desktop](Installation-Docker-Desktop.md).

Das fertige Image liegt auf GitHub: `ghcr.io/billbunter/finanztool`, für **amd64** (PC, Server, die meisten NAS)
und **arm64** (Raspberry Pi 4/5 mit 64-bit-OS: `uname -m` zeigt `aarch64`). Es enthält die App, Python und alle
Pakete – **nicht** deine Daten. Die liegen in einem normalen Ordner auf dem Rechner und werden in den Container
eingehängt. Container stoppen, löschen oder aktualisieren lässt sie unberührt.

## Installation

Voraussetzung: Docker mit Compose (`docker compose version`).

```bash
mkdir -p ~/finanztool && cd ~/finanztool
curl -fsSLO https://raw.githubusercontent.com/billBunter/FinanzTool-App/main/docker/docker-compose.yml
mkdir -p data
docker compose pull
docker compose up -d
```

Dann im Browser: `http://<name-oder-ip-des-rechners>:8501`. Der Container startet nach einem Neustart von selbst.

> **Linux:** Die App läuft im Container als Benutzer mit der ID 1000 (auf dem Raspberry Pi ist das der erste
> Benutzer). Gehört `data/` jemand anderem: `sudo chown 1000 data`.

## Aktualisieren

```bash
cd ~/finanztool && docker compose pull && docker compose up -d
```

Welche Version läuft, steht in der App links in der Seitenleiste; was neu ist, unter
[Releases](https://github.com/billBunter/FinanzTool-App/releases). Wer lieber eine feste Version möchte, ersetzt
in `docker-compose.yml` `:latest` durch z. B. `:1.5`.

## Daten und Sicherung

Alles liegt in `~/finanztool/data/`:

- `finanzen.db` – die Datenbank
- `statements/` – die eingelesenen Original-Kontoauszüge
- `backups/` – automatische Sicherungen vor jedem Import (die letzten 20)

Dieser Ordner ist dann der **einzige** Ort deiner Daten – sichere ihn regelmäßig auf einen anderen Rechner oder
ein NAS, z. B. vom PC aus: `scp -r <benutzer>@<rechner>:~/finanztool/data <Zielordner>`.

Läuft FinanzTool schon auf einem Mac oder PC? Dort die App beenden und den Inhalt des Datenordners
(Mac: `~/FinanzTool-Daten`) nach `~/finanztool/data/` kopieren. Danach nur noch an einer Stelle importieren –
zwei Datenbanken lassen sich nicht zusammenführen.

## Sicherheit

- Port 8501 **nicht** im Router freigeben: FinanzTool hat keinen Login. Jeder, der die Adresse erreicht, sieht
  alles. Für Zugriff von unterwegs ein VPN verwenden (z. B. Tailscale oder WireGuard).
- Deine Daten verlassen den Rechner nicht; das Image kommt nur beim `docker compose pull` aus dem Internet.

## Probleme

- **Seite lädt nicht:** `docker compose ps` (läuft der Container? „healthy“?) und `docker compose logs`.
- **„Permission denied“ in den Logs:** siehe Hinweis zu `chown` oben.
