# mistralfish uninstaller for Windows (PowerShell).
# Removes the plugin and strips the mistralfish model aliases from config.toml.
$ErrorActionPreference = "Stop"

$vibeRoot = if ($env:VIBE_HOME) { $env:VIBE_HOME } else { Join-Path $env:USERPROFILE ".vibe" }
$dest = Join-Path $vibeRoot "plugins\mistralfish"
$config = Join-Path $vibeRoot "config.toml"

if (Test-Path $dest) {
    Remove-Item -Recurse -Force $dest
    Write-Host "removed $dest"
} else {
    Write-Host "mistralfish is not installed at $dest"
}

if (-not (Test-Path $config)) { exit 0 }
$text = Get-Content $config -Raw
if ($text -notmatch 'mistralfish-') {
    Write-Host "no mistralfish aliases in $config"
    exit 0
}

Copy-Item $config "$config.bak.mistralfish"

$blocks = [regex]::Split($text, "(?m)^(?=\[\[models\]\])")
$out = New-Object System.Collections.Generic.List[string]
foreach ($b in $blocks) {
    $header = ($b -split "`r?`n", 2)[0]
    if ($header -match '^\s*\[\[models\]\]\s*#\s*mistralfish-added\s*$') { continue }
    $out.Add($b)
}
$text = (-join $out) -replace '# mistralfish model aliases\r?\n', ""
if (Get-Command python3 -ErrorAction SilentlyContinue) {
    $tmp = [System.IO.Path]::GetTempFileName()
    [System.IO.File]::WriteAllText($tmp, $text)
    python3 -c "import sys, tomllib; tomllib.load(open(sys.argv[1],'rb'))" $tmp
    if ($LASTEXITCODE -ne 0) { Remove-Item $tmp; throw "result is invalid TOML; config left unchanged" }
    Remove-Item $tmp
} else {
    Write-Warning "python3 not found — TOML validation skipped; config written unvalidated"
}
[System.IO.File]::WriteAllText($config, $text, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "removed mistralfish aliases from $config (backup: $config.bak.mistralfish)"
Write-Host "run /reload (or start a new session) in Vibe"
