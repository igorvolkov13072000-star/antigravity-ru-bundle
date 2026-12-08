# Полное удаление Antigravity вместе с русификатором, автозагрузкой и переводом скиллов
# Запуск: powershell -NoProfile -ExecutionPolicy Bypass -File uninstall-antigravity-all.ps1
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host '1. Удаляем русификатор antigravity-langpack и автозагрузку...' -ForegroundColor Cyan
$lpInstall = Join-Path $env:USERPROFILE '.antigravity-langpack\install.ps1'
if (Test-Path $lpInstall) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $lpInstall -Uninstall -Purge
}
$startupLnk = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup\Antigravity-langpack.lnk'
if (Test-Path $startupLnk) { Remove-Item $startupLnk -Force }

Write-Host '2. Запускаем штатное удаление Antigravity...' -ForegroundColor Cyan
$uninst = Join-Path $env:LOCALAPPDATA 'Programs\antigravity\Uninstall Antigravity.exe'
if (Test-Path $uninst) {
    Start-Process -FilePath $uninst -Wait
} else {
    Write-Host 'Установщик удаления Antigravity не найден (возможно, программа уже удалена).' -ForegroundColor Yellow
}

Write-Host '3. Удаляем папку скриптов перевода скиллов...' -ForegroundColor Cyan
Write-Host "Готово! При желании удалите папку $here вручную." -ForegroundColor Green
