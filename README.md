<div align="center">

<img src="./docs/banner.jpg" width="840" alt="Antigravity RU Bundle" />

# Antigravity RU Bundle

**Полная русификация Google Antigravity + перевод описаний всех скиллов и плагинов для Windows одной командой.**

</div>

---

## Что именно переводится

1. **Весь интерфейс Antigravity (3 170+ фраз):** меню (включая `File` → *Файл*, `Version` → *Версия*), настройки, боковая панель, кнопки подтверждения команд и URL, шаги браузерного субагента, просмотр артефактов, контекстные меню и статусы задач — на базе [`antigravity-langpack`](https://github.com/CHANPAJN/antigravity-langpack).
2. **Карточки и описания всех установленных скиллов и плагинов (96+ описаний):**
   - Google Workspace (`gmail`, `gcalendar`, `gdocs`, `gdrive`, `gslides`)
   - Firebase (`firebase_basics`, `firebase_auth_basics`, `firebase_firestore`, `firebase_hosting_basics` и др.)
   - Notion (все 12 рабочих навыков)
   - Chrome DevTools, Android CLI / Compose Preview / Device Hub, Gemini API / Live / Genie 4, InVideo, Ponytail, Robotics / MuJoCo и встроенные навыки Antigravity.
3. **Заголовки разделов внутри открытых скиллов:** `Overview` → *Обзор*, `Quick Start` → *Быстрый старт*, `Usage` → *Использование*, `Troubleshooting` → *Решение проблем* и др.

> **Важно:** файлы `SKILL.md` на диске **не изменяются**. ИИ-агент продолжает читать оригинальные английские инструкции, а перевод отображается только в окне приложения (команды и блоки кода остаются в оригинале).

---

## Установка на новый ПК (одной командой)

Откройте **PowerShell** на Windows и выполните:

```powershell
irm https://raw.githubusercontent.com/igorvolkov13072000-star/antigravity-ru-bundle/main/install-all.ps1 | iex
```

После завершения закройте Antigravity (если она была открыта) и запустите её снова через ярлык.

### Или установка из архива (двойным кликом)
1. Нажмите **Code → Download ZIP** и распакуйте папку.
2. Запустите **`install.cmd`** двойным кликом (или `powershell -NoProfile -ExecutionPolicy Bypass -File .\install-all.ps1`).

---

## Примеры перевода (Было → Стало)

| Навык | Было (EN) | Стало (RU) |
| :--- | :--- | :--- |
| `gmail` | *Read, search, send, and manage Gmail messages, drafts, labels, and emoji reactions using a Go CLI.* | *Чтение, поиск, отправка и управление письмами, черновиками, ярлыками и реакциями Gmail через Go CLI.* |
| `gcalendar` | *Read, create, and manage Google Calendar events...* | *Просмотр, создание и управление событиями Google Календаря...* |
| `ponytail` | *Lazy senior dev mode: the smallest change that fully solves the task...* | *Режим прагматичного сеньора: минимальное изменение, полностью решающее задачу...* |

---

## Полезные команды после установки

Все скрипты сохраняются в `%USERPROFILE%\.antigravity-skills-ru`:

- **Обновить перевод после установки новых плагинов или обновления русификатора:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.antigravity-skills-ru\sync-skills-ru.ps1"
  ```
- **Временно отключить или вернуть английский язык:**  
  В самом Antigravity откройте **Настройки → Внешний вид → Язык интерфейса → English**.
- **Откатить только перевод скиллов:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.antigravity-skills-ru\uninstall-skills-ru.ps1"
  ```
- **Полностью удалить Antigravity вместе с русификатором и автозагрузкой:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.antigravity-skills-ru\uninstall-antigravity-all.ps1"
  ```

---

## Включённые навыки и авторство

- **Перевод скиллов, словари интерфейса и скрипты установки (`antigravity-ru-bundle`):** собраны и настроены специально для этого бандла (на базе [`CHANPAJN/antigravity-langpack`](https://github.com/CHANPAJN/antigravity-langpack)).
- **Навык [`handoff`](skills/handoff/SKILL.md)** (`/handoff` — сохранение выжимки диалога и готового промпта для перехода в новый чистый чат): оригинал взят из репозитория [**Matt Pocock — `mattpocock/skills`**](https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff) (лицензия **MIT**), с добавлением вывода готового текста для копирования в новый чат.
