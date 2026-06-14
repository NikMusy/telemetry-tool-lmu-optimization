<#
.SYNOPSIS
  Применяет оптимизацию к настройкам Telemetry Tool (Iko Rein):
    - tab_change_action_* (все игры) -> NONE  (окно не переключает вид само)
    - only_update_visible           -> true   (обновлять только видимую вкладку)
  Кнопочные переключатели (tab_change_button_*) НЕ трогает — их enum не принимает NONE.

.NOTES
  ЗАКРОЙ Telemetry Tool перед запуском — он перезаписывает настройки при выходе.
#>
param(
    [string]$SettingsPath
)

$ErrorActionPreference = 'Stop'

function Apply-Optimization([string]$file) {
    if (-not (Test-Path $file)) { Write-Warning "Нет файла: $file"; return }

    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $bak   = "$file.bak_$stamp"
    Copy-Item $file $bak -Force

    $c = [System.IO.File]::ReadAllText($file)

    # 1) Отключить авто-переключение вида для ВСЕХ игр (brake bias / push-to-talk / и т.п.)
    $c = [regex]::Replace($c, '(<entry key="tab_change_action_[a-z0-9]+">)[^<]*(</entry>)', '${1}NONE${2}')

    # 2) Обновлять только видимую вкладку
    if ($c -match 'key="only_update_visible"') {
        $c = [regex]::Replace($c, '(<entry key="only_update_visible">)[^<]*(</entry>)', '${1}true${2}')
    }

    # Записать как UTF-8 БЕЗ BOM (иначе Java не прочитает XML)
    [System.IO.File]::WriteAllText($file, $c, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "OK: $file"
    Write-Host "    бэкап -> $bak"
}

if ($SettingsPath) {
    $files = @($SettingsPath)
} else {
    $base = Join-Path $env:USERPROFILE 'Telemetry_for_RaceSims\settings'
    if (-not (Test-Path $base)) {
        Write-Error "Не найдена папка настроек: $base`nУкажи путь вручную: .\apply.ps1 -SettingsPath '<путь к settings.xml>'"
        exit 1
    }
    $files = Get-ChildItem $base -Recurse -Filter 'settings.xml' -ErrorAction SilentlyContinue |
             Select-Object -ExpandProperty FullName
}

if (-not $files) {
    Write-Error "settings.xml не найден. Укажи путь: .\apply.ps1 -SettingsPath '<путь>'"
    exit 1
}

Write-Host "Применяю оптимизацию к $($files.Count) файл(ам). Убедись, что тул ЗАКРЫТ.`n"
foreach ($f in $files) { Apply-Optimization $f }
Write-Host "`nГотово. Запусти Telemetry Tool."
