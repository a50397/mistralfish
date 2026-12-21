# mistralfish uninstaller for Windows (PowerShell).
$ErrorActionPreference = "Stop"

$vibeHome = if ($env:VIBE_HOME) { $env:VIBE_HOME } else { Join-Path $env:USERPROFILE ".vibe" }
$dest = Join-Path $vibeHome "plugins\mistralfish"

if (-not (Test-Path $dest)) {
    Write-Host "mistralfish is not installed at $dest"
    exit 0
}

Remove-Item -Recurse -Force $dest
Write-Host "removed $dest"
Write-Host "note: model aliases in config.toml were left untouched; remove them by hand if you want"
Write-Host "run /reload (or start a new session) in Vibe"
