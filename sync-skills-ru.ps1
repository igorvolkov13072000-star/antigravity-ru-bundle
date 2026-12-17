# Синхронизация русского перевода скиллов и плагинов Antigravity (Вариант 2)
# Файлы SKILL.md на диске НЕ изменяются — ИИ-агент продолжает читать оригиналы на английском.
# Запуск: powershell -NoProfile -ExecutionPolicy Bypass -File sync-skills-ru.ps1
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$utf8 = New-Object System.Text.UTF8Encoding($false)

$langpackDir = Join-Path $env:USERPROFILE '.antigravity-langpack'
$dictDir     = Join-Path $langpackDir 'dict'
$customPath  = Join-Path $dictDir 'custom.ru.json'
$injectorPath = Join-Path $langpackDir 'src\injector.js'
$injectorBak  = "$injectorPath.ru-skills-backup"
$baseRuPath  = Join-Path $dictDir 'base.ru.json'

if (-not (Test-Path $langpackDir)) {
    throw "Не найден установленный antigravity-langpack в $langpackDir"
}

Add-Type -AssemblyName System.Web.Extensions
$ser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$ser.MaxJsonLength = [int]::MaxValue

function Read-JsonDict([string]$path) {
    $d = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
    if (-not (Test-Path $path)) { return $d }
    $raw = [IO.File]::ReadAllText($path, $utf8).Trim()
    if (-not $raw) { return $d }
    $obj = $ser.DeserializeObject($raw)
    if ($obj -is [System.Collections.IDictionary]) {
        foreach ($k in $obj.Keys) {
            $v = $obj[$k]
            if ($null -ne $v) { $d[[string]$k] = [string]$v }
        }
    }
    return $d
}

function Get-YamlDesc([string]$raw) {
    if ($raw -notmatch '(?s)^---\r?\n(.*?)\r?\n---') { return '' }
    $lines = $Matches[1] -split '\r?\n'
    $collecting = $false; $buf = @()
    foreach ($ln in $lines) {
        if (-not $collecting) {
            if ($ln -match '^description:\s*(.*)$') {
                $rest = $Matches[1].Trim()
                if ($rest -in @('>', '>-', '|', '|-')) { $collecting = $true; continue }
                $collecting = $true
                if ($rest) { $buf += $rest }
            }
        } else {
            if ($ln -match '^[A-Za-z0-9_-]+:\s*') { break }
            $t = $ln.Trim()
            if ($t) { $buf += $t }
        }
    }
    $d = ($buf -join ' ').Trim()
    if (($d.StartsWith('"') -and $d.EndsWith('"')) -or ($d.StartsWith("'") -and $d.EndsWith("'"))) {
        $d = $d.Substring(1, $d.Length - 2)
    }
    return $d
}

# 1. Объединяем словари (описания скиллов + заголовки разделов) в custom.ru.json
$custom   = Read-JsonDict $customPath
$baseRu   = Read-JsonDict $baseRuPath
$descDict    = Read-JsonDict (Join-Path $here 'skills-descriptions.ru.json')
$headDict    = Read-JsonDict (Join-Path $here 'skills-headings.ru.json')
$uiDict      = Read-JsonDict (Join-Path $here 'ui-phrases.ru.json')
$contentPath = Join-Path $here 'skills-content.ru.json'
$contentDict = Read-JsonDict $contentPath

$added = 0
foreach ($src in @($descDict, $headDict, $uiDict, $contentDict)) {
    foreach ($k in $src.Keys) {
        if (-not $custom.ContainsKey($k)) { $added++ }
        $custom[$k] = $src[$k]
    }
}

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('{')
$keys = @($custom.Keys)
for ($i = 0; $i -lt $keys.Count; $i++) {
    $k = $keys[$i]
    $comma = if ($i -lt $keys.Count - 1) { ',' } else { '' }
    [void]$sb.AppendLine("  $($ser.Serialize($k)): $($ser.Serialize($custom[$k]))$comma")
}
[void]$sb.AppendLine('}')
[IO.File]::WriteAllText($customPath, $sb.ToString(), $utf8)

# 2. Включаем визуальный перевод внутри окна просмотра скиллов и динамических фраз подтверждения
$markerBegin = '/* ANTIGRAVITY_SKILLS_RU_BEGIN */'
$dynMarker   = '/* ANTIGRAVITY_CONFIRM_RU_BEGIN */'
if (Test-Path $injectorBak) {
    Copy-Item $injectorBak $injectorPath -Force
} else {
    Copy-Item $injectorPath $injectorBak -Force
}
$injText = [IO.File]::ReadAllText($injectorPath, $utf8)
$targetOld = "      } else if (el.closest(MARKDOWN_CONTAINER_SEL)) {`n        skip = !isInsideNotificationToast(el);"
$targetOldCrLf = $targetOld -replace "`n", "`r`n"
$helper = @"
    $markerBegin
    function isInsideSkillMarkdown(el) {
      if (!el || typeof el.closest !== 'function') return false;
      if (el.closest('[data-testid*="message"], [data-testid*="turn"], [data-testid*="conversation"], [data-testid*="chat"], .monaco-editor, .xterm')) {
        return false;
      }
      return Boolean(el.closest(MARKDOWN_CONTAINER_SEL));
    }
    /* ANTIGRAVITY_SKILLS_RU_END */
    function isSkippedElement(el) {
"@
$dynTarget = '  function translateDynamicPattern(trimmed, pat, dict, lowerMultiWordDict, locale = '''') {'
$dynPatch = @"
  function translateDynamicPattern(trimmed, pat, dict, lowerMultiWordDict, locale = '') {
    $dynMarker
    if (locale === 'ru') {
      let cm;
      if ((cm = trimmed.match(/^Yes,\s+and\s+always\s+allow(?:\s+(.+?))?\s+in\s+this\s+conversation$/i))) {
        return cm[1] ? 'Да, и всегда разрешать ' + cm[1].trim() + ' в этом диалоге' : 'Да, и всегда разрешать в этом диалоге';
      }
      if ((cm = trimmed.match(/^Yes,\s+and\s+always\s+allow\s+(.+)$/i))) {
        return 'Да, и всегда разрешать ' + cm[1].trim();
      }
      if ((cm = trimmed.match(/^Yes,\s+always\s+allow\s+(.+)$/i))) {
        return 'Да, всегда разрешать ' + cm[1].trim();
      }
      if ((cm = trimmed.match(/^Yes,\s+allow\s+(.+?)\s+in\s+this\s+conversation$/i))) {
        return 'Да, разрешить ' + cm[1].trim() + ' в этом диалоге';
      }
      if ((cm = trimmed.match(/^Allow\s+executing\s+actions\s+on\s+this\s+URL\??$/i))) {
        return 'Разрешить выполнение действий на этом URL?';
      }
      if ((cm = trimmed.match(/^Allow\s+(.+?)(\?)?$/i)) && cm[1].length <= 120) {
        return 'Разрешить ' + cm[1].trim() + (cm[2] || '');
      }
      if ((cm = trimmed.match(/^Version\s+([0-9][0-9.\-+a-zA-Z]*)$/i))) {
        return 'Версия ' + cm[1];
      }
      if ((cm = trimmed.match(/^Fold\s+lines\s+(\d+[-–]\d+)$/i))) {
        return 'Свернуть строки ' + cm[1];
      }
      if ((cm = trimmed.match(/^More\s+options\s+for\s+(.+)$/i))) {
        return 'Другие действия для ' + cm[1].trim();
      }
      if ((cm = trimmed.match(/^Started\s+(.+)$/)) && cm[1].length <= 80) {
        return 'Запущен: ' + cm[1].trim();
      }
      if ((cm = trimmed.match(/^Thinking\s+\((\d+[smh]?)\)(…|\.\.\.)?$/i))) {
        return 'Размышляю (' + cm[1] + ')' + (cm[2] || '');
      }
      if ((cm = trimmed.match(/^(\d+)\s+questions?$/i))) {
        return cm[1] + ' ' + selectPluralForm(cm[1], ['вопрос', 'вопроса', 'вопросов']);
      }
      if ((cm = trimmed.match(/^(?:·\s*)?Exited\s+with\s+code\s+(-?\d+)\.?$/i))) {
        return (trimmed.startsWith('·') ? '· ' : '') + 'Завершено с кодом ' + cm[1];
      }
      if ((cm = trimmed.match(/^Select\s+project,\s*current:\s*(.+)$/i))) {
        return 'Выбор проекта, текущий: ' + lookupTerm(cm[1].trim());
      }
      if ((cm = trimmed.match(/^Where\s+the\s+agent\s+runs,\s*current:\s*(.+)$/i))) {
        return 'Где работает агент, сейчас: ' + lookupTerm(cm[1].trim());
      }
      if ((cm = trimmed.match(/^(\d+)\/(\d+)\s+steps?(?:\s*·\s*(\d+)\s+(failed|skipped))?(?:\.\s*(Show|Hide)\s+plan)?$/i))) {
        let out = cm[1] + '/' + cm[2] + ' ' + selectPluralForm(cm[2], ['шаг', 'шага', 'шагов']);
        if (cm[3]) out += ' · ' + cm[3] + (cm[4].toLowerCase() === 'skipped' ? ' пропущено' : ' с ошибкой');
        if (cm[5]) out += '. ' + (cm[5].toLowerCase() === 'show' ? 'Показать план' : 'Скрыть план');
        return out;
      }
      if ((cm = trimmed.match(/^Voice\s+speed,\s*([0-9.]+x)$/i))) {
        return 'Скорость голоса, ' + cm[1];
      }
      if ((cm = trimmed.match(/^Good\s+to\s+see\s+you,\s*(.+?)\.\s+What['\u2019]s\s+next\?$/i))) {
        return 'Рад вас видеть, ' + cm[1].trim() + '. Что дальше?';
      }
      if ((cm = trimmed.match(/^Good\s+to\s+see\s+you\.\s+What['\u2019]s\s+next\?$/i))) {
        return 'Рад вас видеть. Что дальше?';
      }
      if ((cm = trimmed.match(/^You\s+have\s+hit\s+your\s+(weekly|daily|monthly|\d+-hour)\s+limit,\s*it\s+refreshes\s+in\s+(.+?)\.\s*If\s+on\s+a\s+supported\s+paid\s+plan,\s*you\s+can\s+use\s+AI\s+credits\s+in\s+the\s+interim\s+or\s+upgrade\s+to\s+a\s+higher\s+tier\.?$/i))) {
        const pMap = { weekly: 'недельный', daily: 'дневной', monthly: 'месячный' };
        const pWord = pMap[cm[1].toLowerCase()] || (cm[1].replace(/-hour$/i, '-часовой'));
        return 'Вы исчерпали ' + pWord + ' лимит, он обновится через ' + formatDurationLocalized(cm[2], pat) + '. На поддерживаемом платном тарифе можно пока использовать AI-кредиты или перейти на более высокий план.';
      }
      if ((cm = trimmed.match(/^You\s+have\s+hit\s+your\s+(weekly|daily|monthly|\d+-hour)\s+limit,\s*the\s+(\d+-hour)\s+limit\s+does\s+not\s+currently\s+apply\.\s*Your\s+(?:weekly|daily|monthly)\s+limit\s+will\s+fully\s+refresh\s+in\s+(.+?)\.?$/i))) {
        const pMap = { weekly: 'недельный', daily: 'дневной', monthly: 'месячный' };
        const pWord = pMap[cm[1].toLowerCase()] || (cm[1].replace(/-hour$/i, '-часовой'));
        const subLim = cm[2].replace(/-hour$/i, '-часовой');
        return 'Вы исчерпали ' + pWord + ' лимит, ' + subLim + ' лимит сейчас не действует. Полное обновление через ' + formatDurationLocalized(cm[3], pat) + '.';
      }
      if ((cm = trimmed.match(/^(\d+)\s+browser\s+steps?$/i))) {
        return cm[1] + ' ' + selectPluralForm(cm[1], ['шаг браузера', 'шага браузера', 'шагов браузера']);
      }
      if ((cm = trimmed.match(/^(Show|Hide)\s+(\d+)\s+browser\s+steps?$/i))) {
        const verb = cm[1].toLowerCase() === 'hide' ? 'Скрыть ' : 'Показать ';
        return verb + cm[2] + ' ' + selectPluralForm(cm[2], ['шаг браузера', 'шага браузера', 'шагов браузера']);
      }
      if ((cm = trimmed.match(/^Using\s+browser\s*(?:·|\u00b7)\s*(.+)$/i))) {
        return 'Использую браузер · ' + cm[1].trim();
      }
      if ((cm = trimmed.match(/^Open\s+(https?:\/\/\S+.*)$/i))) {
        return 'Открыть ' + cm[1].trim();
      }
      if ((cm = trimmed.match(/^Navigate\s+to\s+(https?:\/\/\S+.*)$/i))) {
        return 'Перейти на ' + cm[1].trim();
      }
      if ((cm = trimmed.match(/^Click\s+("[^"]+"|'[^']+')(\s+.+)?$/i))) {
        let rest = cm[2] ? cm[2] : '';
        rest = rest.replace(/^\s+on\s+(https?:\/\/\S+)/i, ' на $1').replace(/^\s+to\s+navigate\s+to\s+/i, ' для перехода на ');
        return 'Нажать ' + cm[1] + rest;
      }
      if ((cm = trimmed.match(/^Your plan's baseline quota will refresh on\s+(.+?)\.\s*To continue using this model now,\s*enable AI Credit overages\.?$/i))) {
        return 'Базовая квота вашего тарифа обновится ' + cm[1].trim() + '. Чтобы продолжить использовать эту модель сейчас, разрешите использование сверх лимита (AI Credit).';
      }
      if ((cm = trimmed.match(/^Your plan's baseline quota will refresh on\s+(.+?)(\.)?$/i))) {
        return 'Базовая квота вашего тарифа обновится ' + cm[1].trim() + (cm[2] ? '.' : '');
      }
      if ((cm = trimmed.match(/^Preparing tool calls\s*\((\d+)\)$/i))) {
        return 'Подготовка вызовов инструментов (' + cm[1] + ')';
      }
      if ((cm = trimmed.match(/^Context window about\s+(\d+)%\s+full,\s*compacted since the last response$/i))) {
        return 'Контекстное окно заполнено примерно на ' + cm[1] + '%, сжато после последнего ответа';
      }
      if ((cm = trimmed.match(/^Model unavailable,\s*retrying in\s+(.+?)\s*\(attempt\s+(\d+\/\d+)\)$/i))) {
        return 'Модель недоступна, повтор через ' + cm[1].trim() + ' (попытка ' + cm[2] + ')';
      }
    }
    /* ANTIGRAVITY_CONFIRM_RU_END */
"@
if ($injText.Contains('    function isSkippedElement(el) {') -and ($injText.Contains($targetOld) -or $injText.Contains($targetOldCrLf))) {
    $injText = $injText.Replace('    function isSkippedElement(el) {', $helper)
    $injText = $injText.Replace('skip = !isInsideNotificationToast(el);', 'skip = !isInsideNotificationToast(el) && !isInsideSkillMarkdown(el);')
    if ($injText.Contains($dynTarget)) {
        $injText = $injText.Replace($dynTarget, $dynPatch)
    }
    [IO.File]::WriteAllText($injectorPath, $injText, $utf8)
    Write-Host 'Патч просмотра скиллов и фраз подтверждения применён к injector.js.' -ForegroundColor Green
} else {
    Write-Host 'Предупреждение: структура injector.js изменилась, применён только словарь описаний.' -ForegroundColor Yellow
}

# 3. Проверяем, появились ли новые непереведённые скиллы/плагины
$untranslated = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
$skillFiles = @(
    Get-ChildItem (Join-Path $env:USERPROFILE '.gemini\config\plugins') -Recurse -Filter 'SKILL.md' -ErrorAction SilentlyContinue
    Get-ChildItem (Join-Path $env:USERPROFILE '.gemini\antigravity\builtin\skills') -Recurse -Filter 'SKILL.md' -ErrorAction SilentlyContinue
)
foreach ($f in $skillFiles) {
    $d = Get-YamlDesc ([IO.File]::ReadAllText($f.FullName, $utf8))
    if ($d -and -not $baseRu.ContainsKey($d) -and -not $custom.ContainsKey($d)) {
        $untranslated[$d] = ''
    }
}
$pluginFiles = Get-ChildItem (Join-Path $env:USERPROFILE '.gemini\config\plugins') -Recurse -Filter 'plugin.json' -ErrorAction SilentlyContinue
foreach ($pf in $pluginFiles) {
    try {
        $pj = $ser.DeserializeObject([IO.File]::ReadAllText($pf.FullName, $utf8))
        if ($pj -and $pj['description']) {
            $d = [string]$pj['description']
            if ($d -and -not $baseRu.ContainsKey($d) -and -not $custom.ContainsKey($d)) {
                $untranslated[$d] = ''
            }
        }
    } catch {}
}

$untranslatedPath = Join-Path $here 'untranslated-skills.json'
if ($untranslated.Count -gt 0) {
    [IO.File]::WriteAllText($untranslatedPath, $ser.Serialize($untranslated), $utf8)
    Write-Host "Найдено новых непереведённых описаний: $($untranslated.Count) -> $untranslatedPath" -ForegroundColor Yellow
} else {
    if (Test-Path $untranslatedPath) { Remove-Item $untranslatedPath -Force }
    Write-Host 'Все установленные скиллы и плагины переведены (новых непереведённых нет).' -ForegroundColor Green
}

Write-Host "Готово! В custom.ru.json всего фраз: $($custom.Count) (добавлено/обновлено: $added)." -ForegroundColor Cyan
