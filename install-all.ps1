$ErrorActionPreference = 'Stop'
$RepoSlug = if ($env:AGY_SKILLS_REPO) { $env:AGY_SKILLS_REPO } else { 'igorvolkov13072000-star/antigravity-ru-bundle' }
$here = if ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }

$langpackDir = Join-Path $env:USERPROFILE '.antigravity-langpack'
$skillsDst   = Join-Path $env:USERPROFILE '.antigravity-skills-ru'

Write-Host '=== Step 1/2: Installing antigravity-langpack (ru) ===' -ForegroundColor Cyan
if (-not (Test-Path (Join-Path $langpackDir 'cli.mjs'))) {
    $env:AGY_LANG = 'ru'
    Invoke-Expression (Invoke-RestMethod -UseBasicParsing 'https://raw.githubusercontent.com/CHANPAJN/antigravity-langpack/main/install.ps1')
} else {
    Write-Host '[antigravity-ru] Base langpack already installed, switching locale to ru...'
    & (Join-Path $langpackDir '.runtime\node\node.exe') --disable-warning=ExperimentalWarning (Join-Path $langpackDir 'cli.mjs') lang ru
}

Write-Host ''
Write-Host '=== Step 2/2: Installing Russian skills and UI phrases ===' -ForegroundColor Cyan
New-Item -ItemType Directory -Path $skillsDst -Force | Out-Null

$hasLocalFiles = Test-Path (Join-Path $here 'skills-descriptions.ru.json')
$userSkillsDst = Join-Path $env:USERPROFILE '.gemini\config\skills'
if ($hasLocalFiles) {
    foreach ($f in 'skills-descriptions.ru.json', 'skills-headings.ru.json', 'skills-content.ru.json', 'ui-phrases.ru.json', 'sync-skills-ru.ps1', 'uninstall-skills-ru.ps1', 'uninstall-antigravity-all.ps1', 'install-all.ps1', 'install.cmd') {
        $src = Join-Path $here $f
        if (Test-Path $src) { Copy-Item $src (Join-Path $skillsDst $f) -Force }
    }
    $localSkills = Join-Path $here 'skills'
    if (Test-Path $localSkills) {
        New-Item -ItemType Directory -Path $userSkillsDst -Force | Out-Null
        Copy-Item (Join-Path $localSkills '*') $userSkillsDst -Recurse -Force
    }
} else {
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
        $repoSkills = Join-Path $inner.FullName 'skills'
        if (Test-Path $repoSkills) {
            New-Item -ItemType Directory -Path $userSkillsDst -Force | Out-Null
            Copy-Item (Join-Path $repoSkills '*') $userSkillsDst -Recurse -Force
        }
    } finally {
        Remove-Item $tmpZip -Force -ErrorAction SilentlyContinue
        Remove-Item $tmpExt -Recurse -Force -ErrorAction SilentlyContinue
    }
}

powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $skillsDst 'sync-skills-ru.ps1')

Write-Host ''
Write-Host 'Done! Restart Antigravity via its shortcut to activate the Russian UI.' -ForegroundColor Green
