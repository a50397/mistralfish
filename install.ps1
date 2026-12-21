# mistralfish installer for Windows (PowerShell).
# Copies the plugin into %VIBE_HOME%\plugins\mistralfish and injects the model
# aliases into config.toml if missing (appending marked [[models]] blocks without touching existing ones).
$ErrorActionPreference = "Stop"

$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$vibeRoot = if ($env:VIBE_HOME) { $env:VIBE_HOME } else { Join-Path $env:USERPROFILE ".vibe" }
$dest = Join-Path $vibeRoot "plugins\mistralfish"
$config = Join-Path $vibeRoot "config.toml"

if (-not (Test-Path (Join-Path $src "plugin.json"))) {
    Write-Error "run this script from the mistralfish repo root (plugin.json not found next to it)"
}

New-Item -ItemType Directory -Force -Path (Join-Path $vibeRoot "plugins") | Out-Null
if (Test-Path $dest) {
    Write-Host "mistralfish already installed at $dest"
} else {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item -Recurse -Force (Join-Path $src "plugin.json"), (Join-Path $src "ai.mistral.vibe"), (Join-Path $src "skills"), (Join-Path $src "LICENSE") $dest
    Write-Host "installed mistralfish to $dest"
}

$models = @(
    @{ name = "mistral-large-4-0"; alias = "mistralfish-frontier" },
    @{ name = "zai-glm-5-3-flash"; alias = "mistralfish-mid" },
    @{ name = "mistral-5-flash"; alias = "mistralfish-fast" },
    @{ name = "deepseek-v4-1-flash-1017"; alias = "mistralfish-cheap" }
)

$text = if (Test-Path $config) { Get-Content $config -Raw } else { "" }
$existing = @()
try { $parsed = python3 -c "import sys,tomllib,json; d=tomllib.load(open(sys.argv[1],'rb')); print(json.dumps([m.get('alias') for m in d.get('models',[])]))" $config 2>$null; if ($parsed) { $existing = $parsed | ConvertFrom-Json } } catch {}
$missing = $models | Where-Object { $_.alias -notin $existing -and $text -notmatch [regex]::Escape("alias = `"$($_.alias)`"") }
if (-not $missing) {
    Write-Host "model aliases already present in $config"
    exit 0
}
if ($text) {
    Copy-Item $config "$config.bak.mistralfish"
    Write-Host "backed up $config to $config.bak.mistralfish"
}

$text = $text.TrimEnd() + "`n`n# mistralfish model aliases`n"
foreach ($mod in $missing) {
    $text += "`n[[models]]  # mistralfish-added`nname = `"$($mod.name)`"`nprovider = `"mistral`"`nalias = `"$($mod.alias)`"`n"
}

if (Get-Command python3 -ErrorAction SilentlyContinue) {
    $tmp = [System.IO.Path]::GetTempFileName()
    Set-Content -Path $tmp -Value $text
    python3 -c "import sys, tomllib; tomllib.load(open(sys.argv[1],'rb'))" $tmp
    if ($LASTEXITCODE -ne 0) {
        if (Test-Path "$config.bak.mistralfish") { Copy-Item "$config.bak.mistralfish" $config -Force }
        Remove-Item $tmp
        throw "generated config is invalid TOML; rolled back"
    }
    Remove-Item $tmp
} else {
    Write-Warning "python3 not found — TOML validation skipped; config written unvalidated"
}
[System.IO.File]::WriteAllText($config, $text, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "added aliases to $config: $($missing.alias -join ', ')"
Write-Host "done. run /reload in Vibe (or start a new session)"
