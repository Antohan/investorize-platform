# Phase 1 — Ledger событий

| Поле | Значение |
|------|----------|
| Статус | `done` |
| Релиз | **R1 / этап 1** (схема + repos + list API); типы событий расширяются по мере парсера |
| Цели продукта | #3 классификация; **база данных для аналитики и графиков** |

## Цель

Любая операция брокера — типизированное событие в Postgres. На этапе 1 схема и запись событий обязательны; FIFO/lots engine — этап 2+.

См. [stage-01-ingest-persist.md](./stage-01-ingest-persist.md).

## Scope

### Входит

Типы событий (`investorize.ledger_event_type`):

| Тип | Назначение |
|-----|------------|
| `buy` / `sell` | Сделки |
| `coupon` | Купон |
| `dividend` | Дивиденд |
| `commission` | Комиссия вне сделки |
| `aci` (НКД) | НКД при облигациях |
| `tax_withholding` | Удержанный налог брокером |
| `deposit` / `withdrawal` | Движение денег |
| `fx_conversion` | Обмен валют (заложить в модель) |

Сущности:

- **`LedgerEvent`** (`ledger/domain.Event`) — source of truth (`account`, `asset` optional, type, qty, price, fees, currency, `traded_at`, `external_id`, `broker_code`, raw payload).
- **`Lot` / `LotClose`** — DDL можно заранее; заполнение — этап 2 (FIFO). Пока **не** в `000001`.

На **этапе 1** обязательно: enum типов, insert/list events, unique `(account_id, external_id)`, индексы `(account_id, traded_at)`, `(asset_id, traded_at)`, `event_type` — под будущие графики и агрегаты.

Сервис классификации сырых операций → `LedgerEvent` живёт в adapter-слое (не в domain).

**Одна таблица событий.** Таблиц `transactions` / `cash_flow` в DDL нет. Legacy Go-типы `Transaction` / `CashFlow` удалены.

### Не входит (этап 1)

- Полный FIFO engine (Phase 2)
- Реализация парсера файла — в Phase 4 того же этапа 1; здесь схема и repos

## Acceptance criteria

- [x] Миграция с `ledger_events` (lots — позже)
- [x] Domain-типы событий и валидация обязательных полей по типу
- [x] Repository: upsert + list by account; unique `(account_id, external_id)`
- [x] Невозможно «тихо» записать неизвестный тип операции

## Задачи

- [x] Спроектировать DDL и enum типов (`migrations/000001_init.up.sql`)
- [x] Domain `Event` / `EventDraft` (+ validation) в `internal/features/ledger/domain`
- [x] Политика миграции со старых таблиц: удалены из baseline (пустая БД)
- [x] Repository ledger (upsert/list) + `GET /accounts/{accountID}/events`
- [x] Фикстуры событий для последующих golden-тестов FIFO (`testdata/fifo_events.json`)
- [x] Удалить legacy `Transaction`/`CashFlow` из `internal/core/domain`

## Детальная аналитика

> Шаблон: [_template-analysis.md](./_template-analysis.md).

### Контекст и мотивация

Buy/sell/deposit и прочие операции — строки `ledger_events` с разным `event_type`, а не отдельные таблицы.

### Модель данных

Актуально в `migrations/000001_init.up.sql`:

- `accounts`, `assets` (+ optional `ticker`)
- `ledger_events`: `event_type`, `external_id`, `broker_code`, `traded_at`, money/qty/fees/`aci`, `currency`, `raw` JSONB
- `UNIQUE (account_id, external_id)`
- индексы: `(account_id, traded_at)`, `(asset_id, traded_at)`, `event_type`, `broker_code`

### LedgerEvent: типы, поля и required/nullable

В `ledger_events` следующие поля имеют различную обязательность (с точки зрения DDL):

- **NOT NULL в DDL**: `account_id`, `event_type`, `external_id`, `broker_code`, `traded_at`, `fee_broker`, `fee_exchange`, `fee_clearing`, `aci`, `currency`, `raw`
- **NULLABLE в DDL**: `asset_id`, `quantity`, `price`, `amount`

Доменная модель (`EventDraft.Validate`) отражает эту семантику.

Рекомендуемая матрица заполнения:

#### `buy` / `sell`
- `asset_id`: required
- `quantity`: required
- `price`: required
- `amount`: required (сумма сделки в расчетной логике)
- `fee_broker` / `fee_exchange` / `fee_clearing`: optional (если в отчёте есть — заполняем, иначе 0)
- `aci`: optional (если есть в отчёте — заполняем, иначе 0)

#### `coupon` / `dividend`
- `asset_id`: обычно required (для событий по конкретному инструменту)
- `amount`: required
- `quantity` / `price`: NULL
- `fee_*`: optional (обычно 0)
- `aci`: 0

#### `commission`
- `asset_id`: NULL (комиссия вне сделки)
- `quantity` / `price` / `amount`: обычно NULL (или 0/NULL по выбранной логике)
- `fee_broker` / `fee_exchange` / `fee_clearing`: требуются как источник комиссии (могут быть 0)
- `aci`: 0

#### `aci` (НКД при облигациях)
- `asset_id`: required
- `aci`: required (поле; ненулевая семантика на уровне use-case)
- `quantity` / `price` / `amount`: обычно NULL
- `fee_*`: 0

#### `tax_withholding`
- `asset_id`: nullable (может быть без ISIN/инструмента)
- `amount`: required
- `quantity` / `price`: NULL
- `fee_*` / `aci`: 0

#### `deposit` / `withdrawal`
- `asset_id`: NULL
- `amount`: required
- `quantity` / `price`: NULL
- `fee_*` / `aci`: 0

#### `fx_conversion`
- `asset_id`: NULL
- `amount` / `quantity` / `price`: заполняются согласно выбранной интерпретации маппинга (если информации не хватает — фиксируйте детали в `raw`)
- `fee_*` / `aci`: 0 по умолчанию

### Repository contract (минимум для Phase 1)

Минимальные методы репозитория:

1. Idempotent upsert событий по ключу `(account_id, external_id)`.
2. List by account:
   - сортировка: `ORDER BY traded_at ASC, id ASC`
   - выход: события в хронологическом порядке для `GET /accounts/{accountID}/events`.

### Классификация операций

Матрица «сырой тип Т-Банка → LedgerEvent» живёт в Phase 4 adapters. Неизвестные типы парсера → `warnings` / skip; в domain неизвестный `event_type` → `ErrUnknownEventType` / `ErrInvalidEvent`.

### НКД и комиссии

В DDL: `aci`, `fee_broker`, `fee_exchange`, `fee_clearing` на событии; отдельно `event_type = commission | aci` — по мере парсера.

### Граничные случаи

| Кейс | Ожидаемое поведение |
|------|---------------------|
| Повторный импорт того же `external_id` | upsert / no-op по unique `(account_id, external_id)` |
| Событие без ISIN (комиссия счёта) | `asset_id` NULL |
| Дробные quantity | `DECIMAL(28,10)` + domain `decimal` |

### Риски и открытые вопросы

| Риск / вопрос | Статус | Решение / владелец |
|---------------|--------|--------------------|
| Удалять ли `transactions`/`cash_flow` сразу | decided | Удалены из `000001` (БД была пустая) |
| Хранить ли raw payload всегда | decided | `raw JSONB NOT NULL DEFAULT '{}'` |
| Legacy Go `Transaction`/`CashFlow` | decided | Удалены; SoT — `ledger/domain.Event` |

### Референсы

- Схема: `migrations/000001_init.up.sql`
- Domain: `internal/features/ledger/domain/`
- Service: `internal/features/ledger/service/`
- Postgres repo: `internal/features/ledger/repository/postgres/`
- HTTP: `internal/features/ledger/transport/http/`
- FIFO fixtures: `internal/features/ledger/testdata/fifo_events.json`
