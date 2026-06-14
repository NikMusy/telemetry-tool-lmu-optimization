<#
.SYNOPSIS
  Откатывает последний бэкап настроек, созданный apply.ps1
  (восстанавливает самый свежий settings.xml.bak_* для каждого settings.xml).

.NOTES
  ЗАКРОЙ Telemetry Tool перед запуском.
#>
param(
    [string]$SettingsPath
)

$ErrorActionPreference = 'Stop'

function Revert-One([string]$file) {
    $dir  = Split-Path $file -Parent
    $name = Split-Path $file -Leaf
    $bak  = Get-ChildItem $dir -Filter "$name.bak_*" -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $bak) { Write-Warning "Нет бэкапа для: $file"; return }
    Copy-Item $bak.FullName $file -Force
    Write-Host "Восстановлено: $file"
    Write-Host "    из -> $($bak.Name)"
}

if ($SettingsPath) {
    $files = @($SettingsPath)
} else {
    $base = Join-Path $env:USERPROFILE 'Telemetry_for_RaceSims\settings'
    $files = Get-ChildItem $base -Recurse -Filter 'settings.xml' -ErrorAction SilentlyContinue |
             Select-Object -ExpandProperty FullName
}

if (-not $files) { Write-Error "settings.xml не найден."; exit 1 }

foreach ($f in $files) { Revert-One $f }
Write-Host "`nГотово."
