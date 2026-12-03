# Investorize — HANDOFF

## Сделано
- `b1fc3a2` — iter1 I-3: документация и агентская инфраструктура; `bb665a5` — P-0: репозиторий.

## Дальше
- I-1 «Перенос бэкенда» (`docs/PLAN-ITER1.md` §3): копия рабочего дерева `/Users/antohan/projects/investorize-backend` в `backend/`, путь модуля `github.com/Antohan/investorize-platform/backend`.
- D-1 «Макет: основной кадр» можно запускать параллельно — нужен Figma MCP.

## Открыто
- Владельцу до D-1: проверить в opencode `whoami` (Figma MCP); Push делает владелец.
- До первой сессии: `opencode auth login` → Z.AI Coding Plan, если провайдер ещё
  не авторизован.

## Не трогать
- Токен — только `backend/.env` (в `.gitignore`); агент файл не открывает; `backend/testdata/live/` вне git; утилиту записи эталонов агент не запускает.
- Только методы белого списка (`ARCHITECTURE.md` §5.5); деньги — decimal; `v-html` запрещён; бэкенд слушает `127.0.0.1`.
- Одна миграция: `backend/migrations/000001_init`; в итерации 1 `ledger_events` и PDF-импорт не меняются.
- Формулы экрана — `ARCHITECTURE.md` §5.7; формула замещающей облигации — только после R-1.
- Вёрстка U-1, U-3, U-4 — только по утверждённому макету (`UI-DESIGN.md`).
- `close-task.sh`: ID задач — буквы, дефис, цифры (`I-1`, `C-2`); журнал только на `dev`.
