# Полная установка русского языка для Antigravity + перевод всех скиллов и плагинов
# Запуск одной строкой (или локально через install.cmd):
$ErrorActionPreference = 'Stop'
$RepoSlug = if ($env:AGY_SKILLS_REPO) { $env:AGY_SKILLS_REPO } else { 'igorvolkov13072000-star/antigravity-ru-bundle' }
$here = if ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }

$langpackDir = Join-Path $env:USERPROFILE '.antigravity-langpack'
$skillsDst   = Join-Path $env:USERPROFILE '.antigravity-skills-ru'

Write-Host '=== Шаг 1/2: Установка базового русификатора Antigravity (antigravity-langpack) ===' -ForegroundColor Cyan
if (-not (Test-Path (Join-Path $langpackDir 'cli.mjs'))) {
    $env:AGY_LANG = 'ru'
    Invoke-Expression (Invoke-RestMethod -UseBasicParsing 'https://raw.githubusercontent.com/CHANPAJN/antigravity-langpack/main/install.ps1')
} else {
    Write-Host 'Базовый русификатор уже установлен, включаю русский язык...'
    & (Join-Path $langpackDir '.runtime\node\node.exe') --disable-warning=ExperimentalWarning (Join-Path $langpackDir 'cli.mjs') lang ru
}

Write-Host ''
Write-Host '=== Шаг 2/2: Установка русского перевода скиллов и плагинов ===' -ForegroundColor Cyan
New-Item -ItemType Directory -Path $skillsDst -Force | Out-Null

$hasLocalFiles = Test-Path (Join-Path $here 'skills-descriptions.ru.json')
if ($hasLocalFiles) {
    foreach ($f in 'skills-descriptions.ru.json', 'skills-headings.ru.json', 'skills-content.ru.json', 'ui-phrases.ru.json', 'sync-skills-ru.ps1', 'uninstall-skills-ru.ps1', 'uninstall-antigravity-all.ps1', 'install-all.ps1', 'install.cmd') {
        $src = Join-Path $here $f
        if (Test-Path $src) { Copy-Item $src (Join-Path $skillsDst $f) -Force }
    }
} else {
    if ($RepoSlug -eq 'igorvolkov13072000-star/antigravity-ru-bundle') {
        throw 'Не указан адрес репозитория ($env:AGY_SKILLS_REPO).'
    }
    $tmpZip = Join-Path ([IO.Path]::GetTempPath()) ("agy-skills-ru-" + [Guid]::NewGuid().ToString('N') + '.zip')
    $tmpExt = Join-Path ([IO.Path]::GetTempPath()) ("agy-skills-ru-ext-" + [Guid]::NewGuid().ToString('N'))
    try {
        Invoke-WebRequest -UseBasicParsing -Uri "https://codeload.github.com/$RepoSlug/zip/refs/heads/main" -OutFile $tmpZip
        Expand-Archive -LiteralPath $tmpZip -DestinationPath $tmpExt -Force
        $inner = Get-ChildItem -LiteralPath $tmpExt -Directory | Select-Object -First 1
        foreach ($f in 'skills-descriptions.ru.json', 'skills-headings.ru.json', 'skills-content.ru.json', 'ui-phrases.ru.json', 'sync-skills-ru.ps1', 'uninstall-skills-ru.ps1', 'uninstall-antigravity-all.ps1', 'install-all.ps1', 'install.cmd') {
            $src = Join-Path $inner.FullName $f
            if (Test-Path $src) { Copy-Item $src (Join-Path $skillsDst $f) -Force }
        }
    } finally {
        Remove-Item $tmpZip -Force -ErrorAction SilentlyContinue
        Remove-Item $tmpExt -Recurse -Force -ErrorAction SilentlyContinue
    }
}

powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $skillsDst 'sync-skills-ru.ps1')

Write-Host ''
Write-Host 'Готово! Если Antigravity была открыта без порта отладки — закройте её и запустите снова через ярлык.' -ForegroundColor Green
