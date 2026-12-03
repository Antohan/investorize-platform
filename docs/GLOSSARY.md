# Глоссарий Investorize

Краткие определения терминов продукта и кода. Термины ledger, FIFO и налогов
пришли из прежних этапов (документация — в `archive/investorize-backend/`);
термины экранов и API — в `ARCHITECTURE.md` и `TINVEST-REFERENCE.md`.

## Домен и данные

### Account
Брокерский счёт пользователя. Таблица `investorize.accounts`: брокер, номер счёта, валюта. События ledger всегда привязаны к `account_id`.

### Asset
Инструмент (акция, облигация, фонд). Таблица `investorize.assets`: `isin`, `ticker`, `asset_type`. У события `asset_id` может быть NULL (например, комиссия счёта или перевод денег).

### Ledger / ledger_events
Журнал нормализованных операций. **Source of truth** портфеля: одна таблица `investorize.ledger_events`, без отдельных `transactions` / `cash_flow`.

### LedgerEvent
Доменная запись одной операции брокера (`internal/features/ledger/domain.Event`): тип, количество, цена, комиссии, НКД, валюта, время, ключ идемпотентности. Пишется после парсинга отчёта; FIFO и отчёты читают уже сохранённые события. См. [01-ledger.md](archive/investorize-backend/roadmap/01-ledger.md).

### Event type (`ledger_event_type`)
Тип операции в ledger:

| Тип | Смысл |
|-----|--------|
| `buy` / `sell` | Сделка |
| `coupon` | Купон по облигации |
| `dividend` | Дивиденд |
| `commission` | Комиссия вне сделки |
| `aci` | НКД (отдельное событие или поле в сделке) |
| `tax_withholding` | Налог, удержанный брокером |
| `deposit` / `withdrawal` | Ввод / вывод денег |
| `fx_conversion` | Обмен валют |

### EventDraft
Промежуточный результат парсера брокера (`brokers.EventDraft`) до маппинга в `LedgerEvent`. Живёт в слое adapters, не в domain. MVP `tbank` §1.1: `ExternalID` + `EventType` (`buy`/`sell`); остальные поля ledger — следующий шаг.

### external_id
Идентификатор операции у брокера (например, номер сделки Т-Банка). Вместе с `account_id` образует уникальный ключ upsert: повторный импорт не создаёт дубликаты.

### broker_code
Код брокера в API и в событиях: `tbank`, `sber`, … Задаётся явно в path (`/brokers/{broker}/…`), не угадывается по файлу.

### traded_at
Момент операции (`timestamptz`). Ось времени для списков, графиков и FIFO.

### raw
JSONB с исходным фрагментом/полями брокера. Для отладки и эволюции mapper’а без потери данных.

### ACI / НКД
Accumulated Coupon Income — накопленный купонный доход по облигации. В DDL: поле `aci` у события и/или тип `aci`.

### ISIN / ticker
Идентификаторы актива. ISIN — международный; ticker — биржевой код (например `SBER`). В отчётах Т-Банка часто есть код актива без ISIN.

---

## Импорт и брокеры

### Importer (`BrokerImporter`)
Интерфейс адаптера брокера: `Code()` + `ParseReport(...) → ParseResult`. Реализации: `tbank`, stub `sber`. Не пишет в БД и не считает FIFO.

### Registry
Карта `broker_code → Importer`. Собирается в `cmd/api`; HTTP use-case резолвит импортёра по path-параметру.

### ParseResult
Результат парсинга: список `EventDraft` + `warnings` (пропущенные секции/строки без падения всего импорта).

### Import / imports feature
Use-case загрузки отчёта: `POST /brokers/{broker}/imports` → parse → (далее) persist в ledger. Пакет `internal/features/imports` (`service` + `transport/http`). Сейчас ответ — распарсенные drafts без записи в БД.

### import_id
Идентификатор задания/факта импорта (планируется в ответе API и метаданных job). Нужен для трассировки файла и статуса загрузки.

### §1.1 (section 1.1)
Секция PDF-отчёта Т-Банка «Совершённые и исполненные сделки». Первый целевой кусок парсера `tbank`. MVP: merge разорванных PDF-строк → номер сделки + buy/sell; полный набор колонок (цена, qty, комиссии, НКД) — в работе.

### Persist
Идемпотентная запись нормализованных событий в Postgres (upsert по `(account_id, external_id)`). Этап 1; без расчёта налога.

### Upsert
Insert или обновление при конфликте уникального ключа. Для ledger — повторная загрузка того же отчёта не плодит строки.

---

## Налоги и cost basis (этап 2+)

### FIFO
First In, First Out — метод списания лотов: при продаже закрываются самые ранние покупки. База для cost basis и realized P&L. В MVP — **full rebuild** по событиям ledger, не инкрементальный патч. См. [02-fifo-tax.md](archive/investorize-backend/roadmap/02-fifo-tax.md).

### Lot / LotClose
Открытая позиция (лот) после покупок и закрытие лота при продаже. Заполняются FIFO engine; в baseline DDL этапа 1 могут отсутствовать.

### Cost basis
Себестоимость позиции/продажи с учётом цены покупки, комиссий и (по правилам РФ) НКД. Нужна для расчёта финансового результата.

### Realized P&L
Признанный финансовый результат по закрытым сделкам (в отличие от нереализованной переоценки открытых позиций).

### НДФЛ 13%
Налог на доходы физлиц v1: ставка **0.13**. Этап 2+ ([02-fifo-tax](archive/investorize-backend/roadmap/02-fifo-tax.md)).

### taxable_income / tax_due / tax_balance
- **taxable_income** — база налога (realized P&L + купоны/дивиденды − вычитаемые расходы, не ниже 0)
- **tax_due** — `taxable_income * 0.13`
- **tax_balance** — к доплате/возврату с учётом уже удержанного (`tax_withholding`)

### Tax Loss Harvesting
Подбор сделок (продажа в убыток), чтобы уменьшить налогооблагаемую базу. Phase 6; опирается на FIFO-лоты и актуальные цены.

### Full rebuild (FIFO)
Полный пересчёт лотов и налога с нуля по chronologically упорядоченным `ledger_events`, а не точечное обновление после каждого импорта.

---

## Отчётность и UX

### Summary / report
Сводный финансовый результат за период (P&L, купоны, налог и т.п.).  
`POST /brokers/{broker}/reports` — one-shot «файл → import + FIFO/tax + summary» (этап 2+).

### Composition root
`cmd/api`: единственное место сборки конкретных зависимостей (registry, services, mounts). См. [architecture-dependencies.md](archive/investorize-backend/architecture-dependencies.md).

### Decimal
Тип денег и количеств: `shopspring/decimal` в Go, `DECIMAL` в Postgres. Float для денег запрещён (ADR).

---

## Риск и аналитика (позже)

### Max Drawdown
Максимальная просадка капитала от пика до минимума за период.

### Sharpe ratio
Мера доходности с поправкой на риск (доходность сверх безрисковой / волатильность).

### What-If
Сценарный анализ: «что будет с портфелем/налогом, если…».

---

## Связанные документы

| Тема | Документ |
|------|----------|
| План и этапы | [ROADMAP.md](archive/investorize-backend/ROADMAP.md) |
| Ledger | [roadmap/01-ledger.md](archive/investorize-backend/roadmap/01-ledger.md) |
| FIFO + налог | [roadmap/02-fifo-tax.md](archive/investorize-backend/roadmap/02-fifo-tax.md) |
| Ingest брокеров | [roadmap/04-tbank-ingest.md](archive/investorize-backend/roadmap/04-tbank-ingest.md) |
| ADR | [roadmap/decisions.md](archive/investorize-backend/roadmap/decisions.md) |
