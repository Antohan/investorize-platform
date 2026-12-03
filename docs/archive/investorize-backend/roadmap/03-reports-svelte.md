# Phase 3 — Базовая отчётность + Svelte MVP

| Поле | Значение |
|------|----------|
| Статус | `planned` |
| Релиз | R2 (API summary может войти в R1) |
| Цели продукта | #4 базовая отчётность; UX для #0 и **отчёт из файла** |

## Цель

Сводный отчёт Investorize и минимальный UI. Главный пользовательский сценарий: **загрузить файл брокера → получить отчёт**.

## Scope

### Входит

**Сквозной сценарий «отчёт из файла»:**

1. Пользователь выбирает брокера (`tbank` сейчас; `sber` и др. — позже) и загружает файл отчёта (PDF или CSV).
2. Backend вызывает importer для `{broker}` → `LedgerEvent` (парсер — Phase 4; в Phase 3 — контракт API и UI).
3. Full rebuild FIFO + НДФЛ 13%.
4. Ответ: summary + ссылка на positions/events (или редирект на экран отчёта).

API:

- `GET /brokers` — список поддерживаемых брокеров (`code`, `title`, `status`: `available` | `coming_soon`)
- `GET /accounts`, `GET /accounts/{id}/positions`
- `GET /accounts/{id}/events`
- `GET /accounts/{id}/reports/summary?from=&to=`
  - total P&L, price gain, coupon income, fees
  - `tax_due` / `tax_paid` / `tax_balance`
- `POST /brokers/{broker}/imports` — **ручка загрузки отчёта брокера** (multipart); идемпотентный импорт
- `POST /brokers/{broker}/reports` — one-shot: import + rebuild + summary (тот же `{broker}`)

`{broker}` — стабильный код: `tbank`, `sber`, … Неизвестный или ещё не реализованный код → `404` / `501` с понятным телом ошибки.

Не использовать безброкерный `POST /imports` как основной контракт (избегаем «угадывания» формата).

Svelte экраны v1:

1. **Выбор брокера + загрузка файла / получение отчёта** (landing сценарий)
2. Список счетов
3. Позиции (qty, FIFO cost, market value placeholder)
4. Журнал событий
5. Сводный отчёт за период

### Не входит

- Полированный PDF «для ФНС» как *выход* Investorize (Phase 3.5 после стабилизации цифр)
- Auth (Phase 5) — локально можно без логина или с заглушкой
- Полноценный T-Invest sync (Phase 4 / R3)
- Реализация парсера Сбера (только место в API/registry)
## Acceptance criteria

- [ ] Пользователь проходит путь: выбрать брокера (`tbank`) → файл → summary без API брокера
- [x] `POST /brokers/sber/imports` возвращает предсказуемую ошибку «ещё не поддерживается», а не падает
- [ ] Summary за период совпадает с пересчётом FIFO/tax на тех же данных
- [ ] Svelte читает только OpenAPI-контракт, без дублирования формул налога
- [ ] Ошибки парсинга показываются в UI (какие строки/секции не распознаны)

## Задачи

- [x] Imports handler с path-param `{broker}` (этап 1)
- [x] `GET /brokers` + OpenAPI enum/codes (этап 1)
- [ ] Хранение исходного файла + статус импорта — [followups F1–F3](./followups.md)
- [ ] `POST /brokers/{broker}/reports` + summary API
- [ ] Svelte: выбор брокера + загрузка файла + остальные экраны
- [ ] Placeholder market value (null / last price stub)
## Phase 3.5 — Выходной PDF отчёта Investorize (опционально)

Не путать с **входным** PDF брокера.

- HTML→PDF или pdfcpu
- Только после сверки цифр с Phase 2

## Детальная аналитика

> Шаблон: [_template-analysis.md](./_template-analysis.md).

### Контекст и мотивация

Пользователь уже умеет скачивать «Отчёт о сделках и операциях» в личном кабинете Т-Банка. Не требуем сразу API-токен: достаточно файла → ценность продукта за один шаг.

### Сценарий «файл → отчёт»

```text
POST /brokers/{broker}/reports  (или /imports)
  → resolve BrokerImporter(broker)   // tbank | sber | …
  → parse file → LedgerEvent[] (idempotent upsert)
  → FIFO full rebuild
  → tax 13%
  → ReportSummary (+ positions, events)
```

TODO: синхронный one-shot vs async job+polling (для больших PDF — заложить job_id уже в контракте).

### Контракт summary

TODO: точная JSON-схема полей отчёта, таймзона периода, валюта отчёта.

### UX Svelte

TODO: селект брокера, drag-and-drop, прогресс, пустые состояния, partial success.

### API / контракт для Svelte

| Method | Path | Notes |
|--------|------|-------|
| GET | `/brokers` | каталог брокеров для UI |
| GET | `/accounts` | |
| GET | `/accounts/{id}/positions` | |
| GET | `/accounts/{id}/events` | pagination TODO |
| GET | `/accounts/{id}/reports/summary` | `from`, `to` |
| POST | `/brokers/{broker}/imports` | multipart; `import_id`, счётчик событий |
| POST | `/brokers/{broker}/reports` | multipart; one-shot import+summary |

`broker`: `tbank` (v1), `sber` (coming_soon), …

### Риски и открытые вопросы

| Риск / вопрос | Статус | Решение / владелец |
|---------------|--------|--------------------|
| Монорепо vs отдельный frontend-репозиторий | open | По умолчанию: отдельный репозиторий |
| Market price в MVP | open | Placeholder до Phase 4/8 |
| Синхронный reports vs очередь | open | MVP: sync с лимитом размера файла; иначе job |
| Коды брокеров: `tbank` vs `t_bank` | decided | `tbank`, `sber` — lowercase slug |
### Референсы

- OpenAPI: `api/swagger/`, UI `/swagger` (Phase 0)
- Входной формат PDF: [04-tbank-ingest.md](./04-tbank-ingest.md)
- Brokers: `internal/brokers/`
