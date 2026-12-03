# CHANGELOG — Investorize

Журнал решений: по одной записи на задачу, новые сверху. Формат —
`docs/PLAN-TEMPLATE.md` §2. Отклонение от плана или золотых правил — только
через запись здесь.

## 2026-12-03 · iter1 · Решение владельца · Модель агента implementer

- Сделано: агент `implementer` переведён с `deepseek/deepseek-flash` на `zai-coding-plan/glm-5.3-flash` (Z.AI Coding Plan); правки в `AGENTS.md`, плане, handoff и архитектуре.
- Решения: решение владельца до первой сессии. `tinvest-specialist` остаётся на `zai/glm-5.3` — не менялся.
- Отклонения от плана/золотых правил: нет.

## 2026-12-03 · iter1:I-3 · Документация и агентская инфраструктура

- Сделано: процесс `mailcat` перенесён в репозиторий — вручную, вне сессии агента: `AGENTS.md`, `opencode.json`, агенты `implementer`, `tinvest-specialist`, `security-reviewer`, команды `/stage`, `/check`, `/close`, `/design`, `/release`, навык `tinvest-reference` со сторожем `check-skill.sh`, скрипты; документация в `docs/` — дизайн разбит на `ARCHITECTURE.md`, `SECURITY.md`, `TESTING.md`, `ROADMAP.md`, плюс `UI-BRIEF.md`, `GO-BEST-PRACTICES.md`, `TINVEST-REFERENCE.md`, план, исследование Snowball, архив документации старого бэкенда.
- Решения: задача сделана до I-1, чтобы первая сессия агента шла по правилам. ID задач приведены к шаблону `close-task.sh` (буквы, дефис, цифры): пакеты дизайна S-1…S-6 разложены на I-, D-, C-, R-, B-, A-, U-задачи. Нумерация разделов `ARCHITECTURE.md` сохранена, §§6, 7, 9 — указатели, чтобы ссылки оставались верными. `opencode.json` закрывает агенту чтение `.env` и `backend/testdata/live/` и запрещает запуск утилиты записи эталонов. Сторож навыка перенесён из C-2 сюда; в C-3 проверка без токена — юнит-тестом, а не запуском утилиты. Таблица smoke-сценариев перенесена в `TESTING.md` §5.
- Отклонения от плана/золотых правил: нет.

## 2026-12-03 · iter1:P-0 · Репозиторий

- Сделано: вручную, владельцем с помощником — клон `investorize-platform`, коммит `bb665a5` на `main` (`README.md`, `.gitignore`), ветка `dev`, обе ветки на GitHub, `.env` скопирован в `backend/.env` без открытия (в `.gitignore`).
- Решения: `.gitignore` сразу включает `backend/testdata/live/`, `frontend/node_modules/`, `frontend/dist/`, `tmp/`.
- Отклонения от плана/золотых правил: нет.
