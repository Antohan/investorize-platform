# Phase 4 — Ingest брокеров (файл + API)

| Поле | Значение |
|------|----------|
| Статус | `done` (MVP этапа 1); расширение — [followups](./followups.md) |
| Релиз | **R1 / этап 1** — `POST /brokers/tbank/imports` + persist; API sync и one-shot reports — позже |
| Цели продукта | #1 ввод данных; фундамент для аналитики |

## Цель

Загрузка отчёта брокера и запись нормализованных событий в БД. Аналитика/графики/FIFO потребляют эти данные на следующих этапах.

См. [stage-01-ingest-persist.md](./stage-01-ingest-persist.md). Хвосты MVP — [followups.md](./followups.md).

## Scope

### HTTP (зафиксировано)

| Method | Path | Назначение | Этап | Статус |
|--------|------|------------|------|--------|
| GET | `/brokers` | каталог | 1 | **done** |
| POST | `/brokers/{broker}/imports` | загрузка файла → parse → ledger | **1** | **done** (`tbank`; `sber` → `501`) |
| GET | `/accounts/{id}/events` | чтение для проверки / будущих графиков | **1** | **done** (Phase 1) |
| POST | `/brokers/{broker}/reports` | one-shot import + FIFO/tax + summary | 2+ | later |

Неизвестный `{broker}` → `404`. Известный, но без реализации → `501`.

### Порядок внедрения (этап 1 — закрыт)

1. Registry `BrokerImporter` + stub `sber` — **done**
2. Wiring HTTP + OpenAPI `POST /brokers/{broker}/imports` — **done**
3. `tbank` PDF extract + §1.1 → `EventDraft` — **done**
4. Draft: дата, тикер, qty, price, fees/НКД — **done**
5. Persist `ledger_events` — **done**
6. Анонимизированные фикстуры + unit-тесты парсера — **done**
7. `GET /brokers` — **done**

**Вынесено в доработки / следующие релизы:** остальные секции PDF, CSV, import job, T-Invest sync, полный Сбер — [followups.md](./followups.md).

Пакеты (факт):

```text
internal/brokers/
  broker.go          # Code, Importer, ParseResult, EventDraft
  catalog.go         # BrokerInfo + List
  registry.go
  tbank/
    parse_pdf.go     # extractPDFRows (ledongthuc/pdf)
    section11.go     # §1.1: merge rows → TradeRow → drafts
    trade_fields.go  # money / fees / ACI
    parser_report.go # TBankImporter.ParseReport
    testdata/        # anonymized §1.1 fixture
  sber/stub.go       # StubImporter → ErrNotImplemented → HTTP 501
internal/features/imports/
  service/           # Import: parse → account/asset → UpsertEvent
  transport/http/    # GET /brokers, POST /brokers/{broker}/imports
```

Схема зависимостей: [architecture-dependencies.md](../architecture-dependencies.md).

Секреты API: token только в env/secret store. Исходники с ПДн не коммитить.

### Не входит (в MVP)

- Полный парсер Сбера / других брокеров (stub → `501`)
- Автодетект брокера по файлу
- Kafka/Rabbit для синка (очередь — Phase 8)
- CSV / T-Invest sync / import job — [followups](./followups.md)

## Acceptance criteria (MVP)

- [x] `POST /brokers/tbank/imports` принимает PDF и пишет сделки §1.1 в `ledger_events` (в т.ч. fees/НКД при наличии в extract)
- [x] Persist в `ledger_events` после parse
- [x] `POST /brokers/sber/imports` → `501` (или `coming_soon`), без 500
- [x] Повторная загрузка того же файла не дублирует события (upsert по `external_id`)
- [x] Бизнес-правила FIFO/tax не живут внутри `tbank` / imports transport

Критерии расширения (остальные секции, CSV↔API mapper, e2e PDF) — [followups](./followups.md) F5–F9, F4.

## Задачи (MVP — закрыты)

- [x] `Code` + `Importer` + registry; sber stub
- [x] Wiring registry в chi router + OpenAPI (`POST /brokers/{broker}/imports`)
- [x] PDF text extract (`extractPDFRows`)
- [x] Mapper §1.1: merge строк → trades (+ dedupe); money fields via currency-bounded parse
- [x] Анонимизированные TextRow-фикстуры §1.1 + unit-тест
- [x] fees/НКД из колонок PDF
- [x] Persist drafts → `ledger_events` (+ resolve account/assets)
- [x] `GET /brokers` каталог (`code`, `title`, `status`)

## Детальная аналитика

> Шаблон: [_template-analysis.md](./_template-analysis.md).

### Контекст и мотивация

Разные брокеры = разные форматы выписок. Явный `{broker}` в URL упрощает поддержку и UX. Ядро ledger общее.

### Контракт Importer

```go
type Importer interface {
    Code() Code
    ParseReport(ctx context.Context, filename string, r io.Reader) (*ParseResult, error)
}
```

См. `internal/brokers/broker.go`. `EventDraft` несёт поля сделки до domain `LedgerEvent` (в т.ч. money/fees/НКД как decimal-строки).

### Формат PDF брокерского отчёта Т-Банка

| Элемент | Содержание |
|---------|------------|
| Шапка | Брокер, ИНН/КПП, инвестор, договор, период отчёта, дата расчёта |
| § 1.1 | Совершённые и исполненные сделки на конец периода — **парсится в MVP** |

Колонки сделок (§ 1.1), релевантные ledger:

- Номер сделки / номер поручения → `external_id`
- Дата/время заключения, площадка → `traded_at` (площадка — в warnings/позже)
- Вид сделки (Покупка / Продажа) → `buy` / `sell` (префиксы `покупк`/`продаж`)
- Код актива → ticker / asset
- Цена, валюта, количество, сумма, **НКД**, комиссии брокера / биржи / клир.

Полный перечень секций → типы LedgerEvent — [followups F5](./followups.md).

### Сбер и следующие брокеры

До появления образца — stub в registry (`501`). Полный парсер — [followups F10](./followups.md).

### Стратегия парсинга PDF (tbank)

**Факт (MVP §1.1):**

1. `ledongthuc/pdf` → `GetTextByRow` → `[]TextRow` (`Page`, `Y`, `Cells`).
2. Границы секции: заголовок «1.1 … совершенн… сделк…» → следующая секция (`1.2` / `2.` …).
3. PDF рвёт одну строку таблицы на несколько `TextRow` → `mergeSection11Rows`; settlement-хвосты отбрасываются.
4. Money: после тикера `price CCY qty sum_wo_aci aci sum CCY fee_broker CCY …`; thousands с `,` (`5,280.0`).
5. Фикстура без ПДн: `internal/brokers/tbank/testdata/section11_anonymized.json`.
6. Dedupe по `external_id` внутри parse; persist — upsert по `(account_id, external_id)`.
7. Нераспознанные блоки → `warnings`, без падения всего импорта.

Версионирование parser / CSV / golden PDF e2e — [followups](./followups.md) F4, F7, F8.

### Идемпотентность

- Ключ: `(account_id, external_id)`; для сделки Т-Банка — номер сделки
- Import job + `broker_code` в метаданных — [followups F1–F3](./followups.md)

### Связь с отчётом

После parse — pipeline Phase 2–3. См. [02-fifo-tax.md](./02-fifo-tax.md), [03-reports-svelte.md](./03-reports-svelte.md).

### Риски и открытые вопросы

| Риск / вопрос | Статус | Решение / владелец |
|---------------|--------|--------------------|
| Смена вёрстки PDF Т-Банка | open | Версионировать parser — [F7](./followups.md) |
| Обрезка слов PDF (`Продаж`) | mitigated | Префиксы side; merge строк |
| Тикер без ISIN | open | `assets.ticker`; справочник позже — [F14](./followups.md) |
| ПДн в исходном PDF | decided | Не коммитить |
| `account_id` в multipart | decided | Optional form field; иначе get-or-create default |

### Референсы

- [T-Invest API](https://developer.tbank.ru/invest)
- `internal/brokers/`
- `internal/features/imports/`
- DDL: `migrations/000001_init.up.sql`
- Доработки: [followups.md](./followups.md)
