# mistralfish installer for Windows (PowerShell).
# Copies the plugin into %USERPROFILE%\.vibe\plugins\mistralfish so Vibe loads it in every session.
$ErrorActionPreference = "Stop"

$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$vibeHome = if ($env:VIBE_HOME) { $env:VIBE_HOME } else { Join-Path $env:USERPROFILE ".vibe" }
$dest = Join-Path $vibeHome "plugins\mistralfish"

if (-not (Test-Path (Join-Path $src "plugin.json"))) {
    Write-Error "run this script from the plugin-vibe directory (plugin.json not found next to it)"
}

if (Test-Path $dest) {
    Write-Host "mistralfish already installed at $dest"
    Write-Host "remove it first with uninstall.ps1, or start Vibe and run /reload"
    exit 0
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
Copy-Item -Recurse -Force $src $dest
Write-Host "installed mistralfish to $dest"
Write-Host "next: define the four model aliases (mistralfish-frontier/-mid/-fast/-cheap) in config.toml, then run /reload in Vibe"
