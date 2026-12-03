# Phase 0 — Фундамент

| Поле | Значение |
|------|----------|
| Статус | `done` |
| Назначение | Каркас репозитория: структура пакетов и технологии |

Срез продукта (upload → БД): [stage-01-ingest-persist.md](./stage-01-ingest-persist.md).

## Технологии

| Слой | Стек |
|------|------|
| Язык | Go 1.26+ |
| HTTP | chi |
| БД | PostgreSQL, `pgx` pool |
| Конфиг | `envconfig` (`HTTP_*`, `POSTGRES_*`, `LOGGER_*`) |
| Деньги / qty | `shopspring/decimal` |
| Логи | zap |
| API docs | swag → `api/swagger/`, UI `/swagger` |
| Миграции | golang-migrate (`migrations/`) |
| Локально | Docker Compose (Postgres), `Makefile` (`run-app`, `test`, `migrate-*`, `swagger`) |
| CI | GitHub Actions: `go test ./...` + build |

Composition root: `cmd/api`. Позже — `cmd/worker` (очереди, Phase 8).

## Структура проекта

```text
cmd/api/                          # HTTP-сервер, wiring зависимостей
api/swagger/                      # сгенерированная OpenAPI-спека
migrations/                       # SQL baseline (accounts, assets, ledger_events)
internal/
  core/
    domain/                       # сущности (Account, Asset, …; LedgerEvent — Phase 1)
    errors/                       # общие sentinel-ошибки
    logger/
    repository/postgres/pool/     # pgx pool + config
    transport/http/               # server, router, middleware, healthcheck, swagger
  brokers/                        # Code, Importer, Registry
    tbank/                        # парсер — Phase 4
    sber/                         # stub
  features/
    accounts/                     # service interface + postgres repository
    ledger/                       # события (Phase 1)
    imports/                      # оркестрация upload (Phase 4)
docs/                             # roadmap и ADR
```

### Границы слоёв

| Пакет | Роль |
|-------|------|
| `internal/core` | Инфра и shared domain без брокерской/FIFO-логики |
| `internal/brokers` | Адаптеры форматов брокеров (parse → drafts) |
| `internal/features/*` | Use-case вертикали: transport / service / repository |
| `cmd/api` | Только сборка зависимостей |

Interface репозитория объявляет **потребитель** (service); postgres-реализация не импортирует service.

Диаграмма зависимостей и поток импорта: [architecture-dependencies.md](../architecture-dependencies.md).

### Конфиг (env)

- HTTP: `HTTP_ADDR`, `HTTP_SHUTDOWN_TIMEOUT`
- Postgres: `POSTGRES_HOST`, `POSTGRES_PORT`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `POSTGRES_TIMEOUT`
- Logger: `LOGGER_LEVEL`, `LOGGER_FOLDER`

Пример: `.env.example`.
