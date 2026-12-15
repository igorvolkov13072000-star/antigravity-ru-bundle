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

$fileList = @(
    'skills-descriptions.ru.json',
    'skills-headings.ru.json',
    'skills-content.ru.json',
    'ui-phrases.ru.json',
    'sync-skills-ru.ps1',
    'uninstall-skills-ru.ps1',
    'uninstall-antigravity-all.ps1',
    'launch-antigravity.vbs',
    'launch-antigravity.mjs',
    'install-all.ps1',
    'install.cmd'
)

$hasLocalFiles = Test-Path (Join-Path $here 'skills-descriptions.ru.json')
if ($hasLocalFiles) {
    foreach ($f in $fileList) {
        $src = Join-Path $here $f
        if (Test-Path $src) { Copy-Item $src (Join-Path $skillsDst $f) -Force }
    }
} else {
    $tmpZip = Join-Path ([IO.Path]::GetTempPath()) ("agy-skills-ru-" + [Guid]::NewGuid().ToString('N') + '.zip')
    $tmpExt = Join-Path ([IO.Path]::GetTempPath()) ("agy-skills-ru-ext-" + [Guid]::NewGuid().ToString('N'))
    try {
        Invoke-WebRequest -UseBasicParsing -Uri "https://codeload.github.com/$RepoSlug/zip/refs/heads/main" -OutFile $tmpZip
        Expand-Archive -LiteralPath $tmpZip -DestinationPath $tmpExt -Force
        $inner = Get-ChildItem -LiteralPath $tmpExt -Directory | Select-Object -First 1
        foreach ($f in $fileList) {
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
Write-Host '=== Step 3/3: Configuring quiet on-demand mode (no autostart) ===' -ForegroundColor Cyan
foreach ($lf in 'launch-antigravity.vbs', 'launch-antigravity.mjs') {
    $lsrc = Join-Path $skillsDst $lf
    if (Test-Path $lsrc) { Copy-Item $lsrc (Join-Path $langpackDir $lf) -Force }
}

$cfgPath = Join-Path $langpackDir 'dict\config.json'
if (Test-Path $cfgPath) {
    try {
        $cfg = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $cfg | Add-Member -NotePropertyName 'autoRelaunchCdp' -NotePropertyValue $false -Force
        $cfgJson = $cfg | ConvertTo-Json -Depth 10
        [IO.File]::WriteAllText($cfgPath, $cfgJson + "`n", (New-Object System.Text.UTF8Encoding($false)))
    } catch {
        Write-Warning "Failed to update config.json: $_"
    }
}

$startupLnk = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup\Antigravity-langpack.lnk'
if (Test-Path $startupLnk) { Remove-Item -LiteralPath $startupLnk -Force -ErrorAction SilentlyContinue }

$vbsPath = Join-Path $langpackDir 'launch-antigravity.vbs'
$agyExe  = Join-Path $env:LOCALAPPDATA 'Programs\antigravity\Antigravity.exe'
$wscript = Join-Path $env:SystemRoot 'System32\wscript.exe'
$sh = New-Object -ComObject WScript.Shell
$shortcutPaths = @(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Antigravity.lnk'),
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Antigravity.lnk')
)
foreach ($sp in $shortcutPaths) {
    if (Test-Path $sp) {
        $lnk = $sh.CreateShortcut($sp)
        $lnk.TargetPath = $wscript
        $lnk.Arguments = "//B `"$vbsPath`""
        if (Test-Path $agyExe) {
            $lnk.WorkingDirectory = Split-Path -Parent $agyExe
            $lnk.IconLocation = "$agyExe,0"
        }
        $lnk.Save()
    }
}

if (-not (Get-Process -Name 'Antigravity' -ErrorAction SilentlyContinue)) {
    & (Join-Path $langpackDir '.runtime\node\node.exe') --disable-warning=ExperimentalWarning (Join-Path $langpackDir 'cli.mjs') stop | Out-Null
}

Write-Host ''
Write-Host 'Done! Launch Antigravity via its shortcut (quiet mode, no background autostart).' -ForegroundColor Green
