# Архитектура и зависимости пакетов

Целевая схема зависимостей Investorize backend. Composition root — `cmd/api`.

## Диаграмма

```mermaid
flowchart TB
  MAIN["cmd/api<br/>composition root"]

  subgraph transport_core["core/transport/http"]
    ROUTER["NewRouter<br/>middleware, health, swagger"]
  end

  subgraph feature_imports["features/imports"]
    IMP_HTTP["transport/http"]
    IMP_SVC["service<br/>ImportReport"]
  end

  subgraph feature_ledger["features/ledger"]
    LED_HTTP["transport/http<br/>GET events"]
    LED_SVC["service"]
    LED_REPO["repository port"]
    LED_PG["repository/postgres"]
    LED_DOM["domain LedgerEvent"]
  end

  subgraph brokers_layer["brokers"]
    CONTRACT["Importer, Registry, ParseResult"]
    TBANK["tbank"]
    SBER["sber"]
  end

  MAIN --> ROUTER
  MAIN --> IMP_HTTP
  MAIN --> LED_HTTP
  MAIN --> TBANK
  MAIN --> SBER
  MAIN --> LED_PG
  MAIN --> IMP_SVC

  ROUTER --> IMP_HTTP
  ROUTER --> LED_HTTP

  IMP_HTTP --> IMP_SVC
  IMP_SVC --> CONTRACT
  IMP_SVC --> LED_REPO

  LED_HTTP --> LED_SVC
  LED_SVC --> LED_REPO
  LED_PG --> LED_REPO
  LED_PG --> LED_DOM
  LED_SVC --> LED_DOM

  TBANK --> CONTRACT
  SBER --> CONTRACT
```

`imports/service` parse → resolve account/assets → `ledger.UpsertEvent`. List API: `GET /accounts/{id}/events`.

## Границы пакетов

| Пакет | Роль | Не должен знать |
|-------|------|-----------------|
| `cmd/api` | Сборка зависимостей | — |
| `internal/core` | Инфра: logger, pool, HTTP server/middleware | `tbank`, `sber`, import/ledger use-cases |
| `internal/brokers` | Контракт `Importer` + registry; parse → drafts | chi handlers, postgres, ledger |
| `internal/brokers/tbank`, `sber` | Адаптеры форматов | HTTP, БД |
| `internal/features/imports` | Use-case upload: HTTP + оркестрация parse→persist | Детали PDF/CSV |
| `internal/features/ledger` | События ledger: domain, repo, list API | Форматы брокеров |

## Правила зависимостей

1. Стрелки только **вниз/внутрь**: adapters → контракты → domain.
2. Interface репозитория объявляет **потребитель** (service); postgres-реализация не импортирует service.
3. `core/transport/http` монтирует фичи через переданные `RouteMount`, без импорта конкретных брокеров.
4. Persist и FIFO/tax **не** живут в `brokers`.

## Поток импорта

```text
POST /brokers/{broker}/imports
  → features/imports/transport/http
  → imports/service.Import(broker, filename, reader, opts)
       → registry.Get(broker)
       → importer.ParseReport(...)
       → resolve account (account_id or get-or-create default)
       → for each draft: resolve asset by ticker → ledger.UpsertEvent
  → 200 JSON { broker, account_id, events_count, persisted_count, events, warnings }
```

См. также: [00-foundation.md](./roadmap/00-foundation.md), [04-tbank-ingest.md](./roadmap/04-tbank-ingest.md).
