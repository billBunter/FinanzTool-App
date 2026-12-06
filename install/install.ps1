# FinanzTool – Installation unter Windows.
#
# Windows-Taste + R drücken, diese Zeile einfügen, Enter:
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/billBunter/FinanzTool-App/main/install/install.ps1 | iex"
#
# Braucht keine Administrator-Rechte. Erneut ausführen repariert bzw. installiert neu – die Daten bleiben.
#   Programm:     %LOCALAPPDATA%\FinanzTool\   (Python, Pakete, App)
#   Verknüpfung:  Startmenü und Desktop
#   Daten:        %USERPROFILE%\FinanzTool-Daten\   (wird hier nie angefasst)
#
# Wird per „irm | iex“ ausgeführt: kein „exit“ (würde ein offenes PowerShell-Fenster schließen),
# Fehler werden als Meldung ausgegeben. FINANZ_HEADLESS=1 (Tests): kein Browser, Fehler beenden mit Exit-Code.

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    $Repo = 'billBunter/FinanzTool-App'
    $Base = Join-Path $env:LOCALAPPDATA 'FinanzTool'
    $Headless = [bool]$env:FINANZ_HEADLESS
    $env:UV_PYTHON_INSTALL_DIR = Join-Path $Base 'python'
    $env:UV_CACHE_DIR = Join-Path $Base 'cache'
    $env:UV_PYTHON_PREFERENCE = 'only-managed'   # nie ein schon installiertes Python verwenden – nur das eigene

    function Write-Step([string]$msg) { Write-Host ''; Write-Host $msg -ForegroundColor Cyan }
    # Externe Programme: stderr (Fortschrittsanzeigen) darf in 5.1 nicht zum Abbruch führen
    function Invoke-Native([string]$exe, [string[]]$arguments) {
        $old = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & $exe @arguments } finally { $ErrorActionPreference = $old }
        if ($LASTEXITCODE -ne 0) { throw "$([IO.Path]::GetFileName($exe)) ist fehlgeschlagen (Code $LASTEXITCODE)." }
    }

    try {
        Write-Host 'FinanzTool wird installiert …' -ForegroundColor White
        New-Item -ItemType Directory -Force (Join-Path $Base 'bin'), (Join-Path $Base 'logs') | Out-Null

        # Eine laufende FinanzTool-Instanz beenden (bei Neuinstallation)
        Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -like "$Base\*" } |
            ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

        # --- 1. uv: installiert Python und die Pakete -----------------------------------------------
        Write-Step '1/4  Hilfsprogramm laden …'
        $uv = Join-Path $Base 'bin\uv.exe'
        if (-not (Test-Path $uv)) {
            # in eigenem Prozess, damit ein „exit“ im uv-Installer dieses Fenster nicht schließt
            $env:UV_UNMANAGED_INSTALL = Join-Path $Base 'bin'
            Invoke-Native 'powershell.exe' @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command',
                'irm https://astral.sh/uv/install.ps1 | iex')
            Remove-Item Env:UV_UNMANAGED_INSTALL
        }
        if (-not (Test-Path $uv)) { throw 'uv konnte nicht installiert werden.' }

        # --- 2. neueste Version laden ---------------------------------------------------------------
        Write-Step '2/4  FinanzTool laden …'
        $effective = & curl.exe -fsSL -o NUL -w '%{url_effective}' "https://github.com/$Repo/releases/latest"
        if ($LASTEXITCODE -ne 0 -or "$effective" -notmatch '/releases/tag/(.+)$') {
            throw 'Keine Version gefunden. Besteht eine Internetverbindung?'
        }
        $tag = $Matches[1]
        $tmp = Join-Path $Base 'download.tmp'
        if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
        New-Item -ItemType Directory $tmp | Out-Null
        $zip = Join-Path $tmp 'FinanzTool.zip'
        Invoke-Native 'curl.exe' @('-fSL', '--progress-bar', '-o', $zip, "https://github.com/$Repo/releases/download/$tag/FinanzTool.zip")
        Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp 'x')
        if (-not (Test-Path (Join-Path $tmp 'x\FinanzTool\app\app.py'))) { throw 'Der Download ist unvollständig.' }
        $current = Join-Path $Base 'current'
        if (Test-Path $current) { Remove-Item -Recurse -Force $current }
        Move-Item (Join-Path $tmp 'x\FinanzTool') $current
        Remove-Item -Recurse -Force $tmp
        Write-Host "Version $tag"

        # --- 3. Python und Pakete -------------------------------------------------------------------
        Write-Step '3/4  Python und Pakete einrichten (beim ersten Mal 1–2 Minuten) …'
        $venv = Join-Path $Base 'venv'
        $python = Join-Path $venv 'Scripts\python.exe'
        if (-not (Test-Path $python)) { Invoke-Native $uv @('venv', '--quiet', '--python', '3.14', $venv) }
        Invoke-Native $uv @('pip', 'sync', '--quiet', '--python', $python, (Join-Path $current 'requirements.txt'))

        # --- 4. Verknüpfungen -----------------------------------------------------------------------
        Write-Step '4/4  Verknüpfungen anlegen …'
        $icon = Join-Path $Base 'FinanzTool.ico'
        Copy-Item (Join-Path $current 'platform\windows\FinanzTool.ico') $icon -Force
        $starter = Join-Path $current 'platform\windows\start.ps1'
        $shell = New-Object -ComObject WScript.Shell
        $links = @(
            (Join-Path ([Environment]::GetFolderPath('Programs')) 'FinanzTool.lnk'),
            (Join-Path ([Environment]::GetFolderPath('Desktop')) 'FinanzTool.lnk')
        )
        foreach ($path in $links) {
            $link = $shell.CreateShortcut($path)
            $link.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $link.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$starter`""
            $link.WorkingDirectory = $Base
            $link.IconLocation = "$icon,0"
            $link.WindowStyle = 7   # minimiert – kein aufblitzendes Fenster
            $link.Description = 'FinanzTool starten'
            $link.Save()
        }

        Write-Host ''
        Write-Host 'Fertig! FinanzTool öffnet sich gleich im Browser.' -ForegroundColor Green
        Write-Host 'Später starten: Symbol „FinanzTool“ auf dem Desktop oder im Startmenü.'
        $env:FINANZ_SKIP_UPDATE = '1'
        Invoke-Native 'powershell.exe' @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $starter)
        Remove-Item Env:FINANZ_SKIP_UPDATE
        if (-not $Headless) {
            Write-Host 'Dieses Fenster schließt sich in 10 Sekunden.'
            Start-Sleep -Seconds 10
        }
    } catch {
        Write-Host ''
        Write-Host "Fehler: $_" -ForegroundColor Red
        Write-Host 'Bitte ein Foto oder einen Screenshot dieses Fensters an den Absender von FinanzTool schicken.'
        if ($Headless) { throw }
        Read-Host 'Enter drücken zum Schließen'
    }
}
