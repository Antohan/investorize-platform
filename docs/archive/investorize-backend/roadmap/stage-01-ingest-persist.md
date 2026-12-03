# Этап 1 — Загрузка отчёта и сохранение в БД

| Поле | Значение |
|------|----------|
| Статус | `done` |
| Релиз | **R1** (первый поставленный инкремент) |
| Состав | Phase [0](./00-foundation.md) **done** + [1](./01-ledger.md) **done** + [4](./04-tbank-ingest.md) **done** (MVP) |
| Хвосты | [followups.md](./followups.md) |
| Дальше | [02-fifo-tax.md](./02-fifo-tax.md) |

## Цель этапа

Сделать работающий контур:

**выбор брокера → загрузка файла отчёта → разбор → запись нормализованных операций в Postgres.**

Данные в БД — фундамент для следующих этапов: аналитика, графики, FIFO, налог, сводные отчёты. На этапе 1 **не** считаем FIFO/НДФЛ и **не** строим графики — только надёжно складываем сырьё в удобную для запросов форму.

```mermaid
flowchart LR
  UI[Client or curl]
  API["POST /brokers/tbank/imports"]
  Parser[tbank parser]
  DB[(Postgres ledger_events)]
  Later[Этап 2 plus: analytics charts FIFO tax]
  UI --> API --> Parser --> DB
  DB -.-> Later
```

## Что входит (факт)

1. **Инфра:** pgx, config, migrate, healthcheck с БД ([00](./00-foundation.md)) — **done**.
2. **Схема под аналитику:** `ledger_events` (+ accounts/assets) в `000001` — **done**; domain/repo ledger + `GET .../events` — **done** ([01](./01-ledger.md)).
3. **Ручка загрузки:** `POST /brokers/{broker}/imports` (`tbank` + stub `sber` → `501`) — **done** ([04](./04-tbank-ingest.md)).
4. **Парсер Т-Банк:** §1.1 → buy/sell, `external_id`, ticker, traded_at, qty/price/amount, fees, НКД — **done**.
5. **Persist:** upsert в `ledger_events`, resolve assets, get-or-create default account / optional `account_id` — **done**.
6. **Чтение для проверки:** `GET /accounts/{id}/events` — **done**.
7. **Каталог:** `GET /brokers` (`available` / `coming_soon`) — **done**.

Незакрытые желательные пункты (import job, исходник файла, CSV, e2e PDF, остальные секции) — в [followups.md](./followups.md).

## Что не входит (следующие этапы)

- FIFO, НДФЛ, `POST /brokers/{broker}/reports` (one-shot с summary)
- Графики, time-series equity, risk-метрики
- Svelte UI (достаточно curl/Postman или минимальной проверки)
- T-Invest API sync, auth, очереди

## Acceptance criteria этапа 1

- [x] `POST /brokers/tbank/imports` принимает PDF §1.1 и пишет сделки в `ledger_events` (buy/sell, `external_id`, money/qty/fees/НКД)
- [x] После импорта в Postgres есть строки с датами, qty, price, типом операции
- [x] Повторный импорт того же отчёта не плодит дубликаты (upsert по `(account_id, external_id)`)
- [x] `GET /accounts/{id}/events` отдаёт сохранённые события в хронологическом порядке
- [x] Схема и поля достаточны для агрегатов «по дням / по активу / по типу» без ломки модели
- [x] `POST /brokers/sber/imports` → предсказуемый `501` / coming_soon

## Критерий «готово к аналитике»

Модель позволяет SQL/сервисом ответить на вопросы вида:

- какие сделки были за период;
- объём покупок/продаж по тикеру;
- комиссии за период;
- временной ряд событий для графика активности.

Точные endpoint’ы графиков и FIFO — **этап 2+**, но поля `traded_at`, `asset_id`, `event_type`, money/qty уже на месте в DDL.

## Порядок работ (закрыт)

1. [x] pgx + migrate + каркас пакетов (Phase 0)
2. [x] DDL `ledger_events` (и связанные) в `000001`
3. [x] domain `LedgerEvent` + repos + `GET .../events`
4. [x] `BrokerImporter` registry + `POST /brokers/{broker}/imports` (parse → persist)
5. [x] парсер §1.1 (`external_id`, buy/sell, ticker, traded_at, qty/price/amount)
6. [x] persist → `ledger_events` (account get-or-create, asset by ticker)
7. [x] анонимизированная фикстура §1.1 (`testdata/section11_anonymized.json`)
8. [x] `GET /brokers` каталог (`code`, `title`, `status`)
9. [x] fees/НКД из §1.1 (`fee_broker` / `fee_exchange` / `fee_clearing` / `aci`)
10. [x] `POST /brokers/sber/imports` → стабильный `501`

## Решения этапа

| Вопрос | Статус | Решение |
|--------|--------|---------|
| Писать ли ещё в старые `transactions` | decided | Нет; только `ledger_events` |
| PDF vs CSV | decided | PDF — основной путь; CSV → [followups F8](./followups.md) |
| Автосоздание account при импорте | decided | get-or-create default; optional form `account_id` |
