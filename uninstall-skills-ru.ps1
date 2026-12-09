# Откат перевода скиллов (возвращает оригинальный injector.js и убирает добавленные записи из custom.ru.json)
# Запуск: powershell -NoProfile -ExecutionPolicy Bypass -File uninstall-skills-ru.ps1
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$utf8 = New-Object System.Text.UTF8Encoding($false)

$langpackDir  = Join-Path $env:USERPROFILE '.antigravity-langpack'
$customPath   = Join-Path $langpackDir 'dict\custom.ru.json'
$injectorPath = Join-Path $langpackDir 'src\injector.js'
$injectorBak  = "$injectorPath.ru-skills-backup"

if (Test-Path $injectorBak) {
    Copy-Item $injectorBak $injectorPath -Force
    Remove-Item $injectorBak -Force
    Write-Host 'Оригинальный injector.js восстановлен.' -ForegroundColor Green
}

if (Test-Path $customPath) {
    Add-Type -AssemblyName System.Web.Extensions
    $ser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
    $ser.MaxJsonLength = [int]::MaxValue
    $custom = $ser.DeserializeObject([IO.File]::ReadAllText($customPath, $utf8))
    $descObj = $ser.DeserializeObject([IO.File]::ReadAllText((Join-Path $here 'skills-descriptions.ru.json'), $utf8))
    $headObj = $ser.DeserializeObject([IO.File]::ReadAllText((Join-Path $here 'skills-headings.ru.json'), $utf8))
    $uiPath  = Join-Path $here 'ui-phrases.ru.json'
    $uiKeys  = if (Test-Path $uiPath) { @($ser.DeserializeObject([IO.File]::ReadAllText($uiPath, $utf8)).Keys) } else { @() }
    $cntPath = Join-Path $here 'skills-content.ru.json'
    $cntKeys = if (Test-Path $cntPath) { @($ser.DeserializeObject([IO.File]::ReadAllText($cntPath, $utf8)).Keys) } else { @() }
    foreach ($k in @($descObj.Keys) + @($headObj.Keys) + $uiKeys + $cntKeys) {
        if ($custom.ContainsKey($k)) { [void]$custom.Remove($k) }
    }
    if ($custom.Count -eq 0) {
        Remove-Item $customPath -Force
    } else {
        [IO.File]::WriteAllText($customPath, $ser.Serialize($custom), $utf8)
    }
    Write-Host 'Записи скиллов удалены из custom.ru.json.' -ForegroundColor Green
}
