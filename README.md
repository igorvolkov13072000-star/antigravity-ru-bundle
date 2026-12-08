<div align="center">

<img src="./docs/banner.jpg" width="840" alt="Antigravity RU Bundle" />

# Antigravity RU Bundle

**Полная русификация Google Antigravity + перевод описаний всех скиллов и плагинов для Windows одной командой.**

</div>

---

## Что именно переводится

1. **Весь интерфейс Antigravity (3 000+ фраз):** меню, настройки, боковая панель, кнопки, контекстные меню, статусы задач — на базе [`antigravity-langpack`](https://github.com/CHANPAJN/antigravity-langpack).
2. **Карточки и описания всех установленных скиллов и плагинов (96+ описаний):**
   - Google Workspace (`gmail`, `gcalendar`, `gdocs`, `gdrive`, `gslides`)
   - Firebase (`firebase_basics`, `firebase_auth_basics`, `firebase_firestore`, `firebase_hosting_basics` и др.)
   - Notion (все 12 рабочих навыков)
   - Chrome DevTools, Android CLI / Compose Preview / Device Hub, Gemini API / Live / Genie 4, InVideo, Ponytail, Robotics / MuJoCo и встроенные навыки Antigravity.
3. **Заголовки разделов внутри открытых скиллов:** `Overview` → *Обзор*, `Quick Start` → *Быстрый старт*, `Usage` → *Использование*, `Troubleshooting` → *Решение проблем* и др.

> **Важно:** файлы `SKILL.md` на диске **не изменяются**. ИИ-агент продолжает читать оригинальные английские инструкции, а перевод отображается только в окне приложения (команды и блоки кода остаются в оригинале).

---

## Установка на новый ПК

### Вариант 1: из архива (для приватного репозитория)
1. Откройте этот репозиторий на GitHub, нажмите **Code → Download ZIP** и распакуйте папку.
2. Запустите **`install.cmd`** двойным кликом (или `powershell -NoProfile -ExecutionPolicy Bypass -File .\install-all.ps1`).
3. Закройте Antigravity (если она была открыта) и запустите её снова через ярлык.

### Вариант 2: одной командой (через GitHub CLI или если репозиторий публичный)
```powershell
gh repo clone igorvolkov13072000-star/antigravity-ru-bundle "$env:TEMP\agy-ru"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\agy-ru\install-all.ps1"
```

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
