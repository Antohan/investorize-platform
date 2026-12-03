# Investorize Backend

Backend для финансовой отчётности по инвестиционному портфелю (брокер v1 — Т-Банк, НДФЛ 13%).

**Этап 1 — done:** выбор брокера → загрузка отчёта → запись в `ledger_events`.  
Дальше: FIFO + НДФЛ ([docs/roadmap/02-fifo-tax.md](./docs/roadmap/02-fifo-tax.md)); хвосты ingest — [followups](./docs/roadmap/followups.md).

Ручка: `POST /brokers/{broker}/imports` (`file` + optional `account_id`).
Чтение: `GET /accounts/{accountID}/events`. Каталог: `GET /brokers`.

## Документация и план

- [Сводный roadmap](./docs/ROADMAP.md)
- [Глоссарий](./docs/GLOSSARY.md) (LedgerEvent, FIFO, НКД, …)
- [Этап 1 — upload + persist](./docs/roadmap/stage-01-ingest-persist.md) (done)
- [Доработки после этапа 1](./docs/roadmap/followups.md)
- [Как добавлять аналитику по фазам](./docs/README.md)
- [Журнал решений](./docs/roadmap/decisions.md)

## Stack

Go, chi, PostgreSQL, `shopspring/decimal`.

## Local commands

```bash
make test   # go test ./...
make run-app
```

## Swagger

API docs and Try it out UI: `/swagger` (после `make run-app`).

Спека генерируется из swag-аннотаций над хендлерами. После изменения аннотаций:

```bash
make swagger
```

Сгенерированные файлы: `api/swagger/` (`docs.go`, `swagger.json`, `swagger.yaml`) — коммитятся в репозиторий.
