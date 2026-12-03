# План разработки Investorize

Сводный roadmap. Детали — в [docs/roadmap/](./roadmap/). Термины — в [GLOSSARY.md](./GLOSSARY.md). Как расширять аналитику — в [docs/README.md](./README.md).

## Продукт

Составление финансовой отчётности по портфелю инвестиций: сырые данные брокера → данные в БД → аналитика, графики, юридически корректные отчёты.

### Ключевой сценарий: отчёт из файла

Пользователь выбирает брокера и загружает брокерский отчёт (PDF и/или CSV) → система парсит операции в **ledger в Postgres** → на этих данных позже строятся аналитика, графики, FIFO, НДФЛ 13%, сводные отчёты.

**API загрузки — отдельная ручка на брокера:**

```http
POST /brokers/{broker}/imports
POST /brokers/{broker}/reports   # later: one-shot + summary
```

| `{broker}` | Статус |
|------------|--------|
| `tbank` | **done (этап 1):** PDF §1.1 parse + persist в `ledger_events` |
| `sber` | reserved (stub в registry → `501`) |
| … | по мере поддержки |

Автоопределение брокера по файлу **не делаем**: брокер задаётся явно в path.

| Параметр | Решение |
|----------|---------|
| Брокер (реализация) | Т-Банк (`tbank`) |
| Контракт API | multi-broker ready: `/brokers/{broker}/…` |
| Вход | Файл брокерского отчёта (**PDF** основной; CSV — [доработки](./roadmap/followups.md)) |
| Налог | НДФЛ **13%** (этап 2+) |
| Backend | Go |
| Frontend | Svelte (после FIFO/tax) |
| Деньги / qty | `shopspring/decimal` |
| БД | PostgreSQL |

## Текущее состояние репозитория

**Phase 0 / 1 / 4 (MVP) — done. Этап 1 / R1 — done.**  
Следующий крупный шаг: **FIFO + НДФЛ 13%** ([02-fifo-tax](./roadmap/02-fifo-tax.md)).  
Хвосты ingest (import job, CSV, остальные секции PDF, e2e PDF): [followups](./roadmap/followups.md).

| Есть | Нет (следующее) |
|------|-----------------|
| chi, middleware, `/healthcheck` с ping Postgres | **FIFO + tax 13%** |
| pgx pool + envconfig, `cmd/api` wiring | Summary / reports API |
| OpenAPI / `/swagger` | Svelte, auth |
| `GET /brokers` каталог (`available` / `coming_soon`) | |
| `POST /brokers/sber/imports` → стабильный `501` | |
| `tbank` PDF §1.1 → persist (id, side, ticker, traded_at, qty/price/amount, fees, НКД) | |

## Принцип приоритетов

### Этап 1 — данные в БД (**done**)

**Загрузка отчёта → нормализация → запись в Postgres.**  
Срез: **[roadmap/stage-01-ingest-persist.md](./roadmap/stage-01-ingest-persist.md)**.

### Этап 2+ — ценность на данных (**сейчас**)

FIFO, НДФЛ, сводные отчёты, графики, Svelte, API брокера, auth, risk, what-if, очереди.

```mermaid
flowchart LR
  subgraph stage1 [Stage 1 done]
    Upload["POST /brokers/tbank/imports"]
    Parser[tbank parser]
    DB[(ledger_events)]
  end
  subgraph stage2 [Stage 2 plus]
    FIFO[FIFO and tax]
    Charts[Analytics and charts]
    Summary[Summary reports]
  end
  Upload --> Parser --> DB
  DB --> FIFO
  DB --> Charts
  DB --> Summary
```

## Фазы (детализация)

| Фаза | Название | Документ | Этап | Статус |
|------|----------|----------|------|--------|
| 0 | Фундамент | [00-foundation](./roadmap/00-foundation.md) | **1** | **done** |
| 1 | Ledger событий | [01-ledger](./roadmap/01-ledger.md) | **1** | **done** |
| 4 | Ingest брокеров | [04-tbank-ingest](./roadmap/04-tbank-ingest.md) | **1** | **done** (MVP) |
| — | Доработки ingest | [followups](./roadmap/followups.md) | backlog | backlog |
| 2 | FIFO + НДФЛ 13% | [02-fifo-tax](./roadmap/02-fifo-tax.md) | 2+ | **planned (next)** |
| 3 | Отчётность + Svelte | [03-reports-svelte](./roadmap/03-reports-svelte.md) | 2+ | planned |
| 5 | Auth и аудит | [05-auth-audit](./roadmap/05-auth-audit.md) | 2+ | planned |
| 6 | Tax Loss Harvesting | [06-tax-harvest](./roadmap/06-tax-harvest.md) | 2+ | planned |
| 7 | Risk и What-If / графики | [07-risk-whatif](./roadmap/07-risk-whatif.md) | 2+ | planned |
| 8 | Async и внешние API | [08-async-fx](./roadmap/08-async-fx.md) | 2+ | planned |

## Релизы

| Релиз | Содержание | Ценность |
|-------|------------|----------|
| **R1** | **Этап 1:** DB + ledger + `POST /brokers/tbank/imports` + `GET .../events` | Данные в БД для дальнейшей аналитики |
| **R2** | FIFO + tax 13% + summary API | Финансовая отчётность |
| **R3** | Svelte MVP + one-shot `/brokers/{broker}/reports` | UX «файл → отчёт» |
| **R4** | T-Invest API sync | Автоматизация |
| **R5** | Auth + audit | Многопользовательский контур |
| **R6** | Графики / harvest / risk / what-if | Аналитика и дифференциация |
| **R7** | Queue + FX + PDF polish | Масштаб |

## Зафиксированные технические решения

Полный журнал: [roadmap/decisions.md](./roadmap/decisions.md).

- **Этап 1 = upload + persist**, не FIFO/графики — **закрыт**
- Сразу `ledger_events` как source of truth
- Baseline DDL в `migrations/000001_init.up.sql`
- Деньги/qty: `shopspring/decimal`; даты: `timestamptz`
- Идемпотентность: `(account_id, external_id)`
- Registry `BrokerImporter`; ручки `/brokers/{broker}/imports`
- FIFO later: full rebuild
- Образцы выписок в git — только анонимизированные

## Сознательно отложено

- FIFO, НДФЛ, сводный tax-report, графики → этап 2+
- Парсер Сбера, CSV, import job, остальные секции PDF → [followups](./roadmap/followups.md)
- T-Invest sync, auth, Kafka/Rabbit, автодетект брокера
- Прогрессия 15%, ИИС, 3-НДФЛ XML
