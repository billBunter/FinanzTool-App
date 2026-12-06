#!/bin/bash
# FinanzTool – Installation auf dem Mac.
#
# Im Programm „Terminal“ einfügen und Enter drücken:
#   curl -fsSL https://raw.githubusercontent.com/billBunter/FinanzTool-App/main/install/install.sh | bash
#
# Braucht kein Administrator-Passwort. Erneut ausführen repariert bzw. installiert neu – die Daten bleiben.
#   Programm:  ~/Library/Application Support/FinanzTool/   (Python, Pakete, App)
#   Symbol:    /Applications/FinanzTool.app   (oder ~/Applications, falls /Applications nicht beschreibbar)
#   Daten:     ~/FinanzTool-Daten/   (wird hier nie angefasst)
set -euo pipefail

REPO="billBunter/FinanzTool-App"
BASE="$HOME/Library/Application Support/FinanzTool"
export UV_PYTHON_INSTALL_DIR="$BASE/python"
export UV_CACHE_DIR="$BASE/cache"
export UV_PYTHON_PREFERENCE=only-managed      # nie ein vorhandenes Python (z. B. Homebrew) – ein brew upgrade würde FinanzTool sonst kaputt machen

bold() { printf '\n\033[1m%s\033[0m\n' "$1"; }
fail() { printf '\n\033[1;31mFehler: %s\033[0m\n' "$1"; printf 'Bitte diese Meldung an den Absender von FinanzTool schicken.\n'; exit 1; }
trap 'fail "Die Installation wurde unterbrochen (Zeile $LINENO)."' ERR

[ "$(uname -s)" = "Darwin" ] || fail "Dieses Skript ist für macOS."

bold "FinanzTool wird installiert …"
mkdir -p "$BASE/bin" "$BASE/logs"

# Eine laufende FinanzTool-Instanz beenden (bei Neuinstallation) – über ihren Port, nur wenn es wirklich FinanzTool ist
if curl -fs --max-time 2 http://127.0.0.1:8517/_stcore/health >/dev/null 2>&1; then
    lsof -ti tcp:8517 -sTCP:LISTEN | xargs kill 2>/dev/null || true
    sleep 1
fi

# --- 1. uv: installiert Python und die Pakete -------------------------------------------------------
bold "1/4  Hilfsprogramm laden …"
if [ ! -x "$BASE/bin/uv" ]; then
    curl -LsSf https://astral.sh/uv/install.sh | env UV_UNMANAGED_INSTALL="$BASE/bin" sh -s -- --quiet
fi
[ -x "$BASE/bin/uv" ] || fail "uv konnte nicht installiert werden."

# --- 2. neueste Version laden -----------------------------------------------------------------------
bold "2/4  FinanzTool laden …"
tag="$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" | sed -n 's|.*/releases/tag/||p')"
[ -n "$tag" ] || fail "Keine Version gefunden. Besteht eine Internetverbindung?"
tmp="$BASE/download.tmp"
rm -rf "$tmp" && mkdir -p "$tmp"
curl -fSL --progress-bar -o "$tmp/FinanzTool.zip" "https://github.com/$REPO/releases/download/$tag/FinanzTool.zip"
unzip -q "$tmp/FinanzTool.zip" -d "$tmp/x"
[ -f "$tmp/x/FinanzTool/app/app.py" ] || fail "Der Download ist unvollständig."
rm -rf "$BASE/current"
mv "$tmp/x/FinanzTool" "$BASE/current"
rm -rf "$tmp"
echo "Version $tag"

# --- 3. Python und Pakete ---------------------------------------------------------------------------
bold "3/4  Python und Pakete einrichten (beim ersten Mal 1–2 Minuten) …"
[ -x "$BASE/venv/bin/python" ] || "$BASE/bin/uv" venv --quiet --python 3.14 "$BASE/venv"
"$BASE/bin/uv" pip sync --quiet --python "$BASE/venv/bin/python" "$BASE/current/requirements.txt"

# --- 4. Programm-Symbol -----------------------------------------------------------------------------
bold "4/4  Programm-Symbol anlegen …"
if [ -w /Applications ]; then APPS="/Applications"; else APPS="$HOME/Applications"; mkdir -p "$APPS"; fi
APP="$APPS/FinanzTool.app"
rm -rf "$APP" "$HOME/Applications/FinanzTool.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BASE/current/platform/macos/FinanzTool.icns" "$APP/Contents/Resources/FinanzTool.icns" 2>/dev/null || true
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>               <string>FinanzTool</string>
    <key>CFBundleDisplayName</key>        <string>FinanzTool</string>
    <key>CFBundleIdentifier</key>         <string>io.github.billbunter.finanztool</string>
    <key>CFBundleExecutable</key>         <string>FinanzTool</string>
    <key>CFBundleIconFile</key>           <string>FinanzTool</string>
    <key>CFBundlePackageType</key>        <string>APPL</string>
    <key>CFBundleShortVersionString</key> <string>1.0</string>
    <key>LSMinimumSystemVersion</key>     <string>11.0</string>
</dict>
</plist>
PLIST
# Das Symbol startet nur den Starter der installierten Version – der wird mit jedem Update mitgeliefert
cat > "$APP/Contents/MacOS/FinanzTool" <<'STUB'
#!/bin/bash
exec /bin/bash "$HOME/Library/Application Support/FinanzTool/current/platform/macos/start.sh"
STUB
chmod +x "$APP/Contents/MacOS/FinanzTool"
touch "$APP"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP" 2>/dev/null || true

trap - ERR
bold "Fertig! FinanzTool öffnet sich gleich im Browser."
echo "Später starten: im Ordner „Programme“ auf FinanzTool klicken (oder Cmd+Leertaste, „FinanzTool“ tippen)."
echo "Dieses Terminal-Fenster kannst du jetzt schließen."

"$APP/Contents/MacOS/FinanzTool"
