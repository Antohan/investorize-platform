# Итерация 1 — экран «Общее»

> **Статус:** план активный. Работы — в ветке `dev` репозитория
> `investorize-platform`, сессии — в opencode. Спека: `docs/ARCHITECTURE.md`
> (утверждена 03.12.2026), `docs/UI-BRIEF.md`, `docs/TINVEST-REFERENCE.md`,
> `docs/GO-BEST-PRACTICES.md`. По ходу не дополняется: новая задача — только
> спекой до сессии. После релиза — «ВЫПОЛНЕНА» и замораживается.
>
> ID задач — буквы, дефис, цифры (`I-1`, `C-2`): так требует `close-task.sh`.
> Соответствие пакетам `ARCHITECTURE.md` §9 и `ROADMAP.md`: S-1 → I-1…I-4,
> D-1 → D-1, D-2, S-2 → C-1…C-3, R-1 → R-1, S-3 → B-1, B-2, S-4 → A-1…A-3,
> S-5 → U-1, U-2, S-6 → U-3, U-4.

## 1. Журнал решений (CHANGELOG.md)

После каждой завершённой задачи запись дописывается в НАЧАЛО `CHANGELOG.md`:

```markdown
## <дата> · iter1:<ID> · <тема>

- Сделано: <1–2 фразы>
- Решения: <нестандартный выбор и почему> (или «нет»)
- Отклонения от плана/золотых правил: <что и почему> (или «нет»)
```

Одна запись на задачу. Любое отклонение — только через журнал; существенное —
записать и спросить владельца. Задача, закрытая руками, получает пометку
«вручную» в строке «Сделано».

## 2. Цель

Открыть страницу и увидеть свои позиции из Т-Банка: стоимость, вложено,
прибыль, изменение за день, таблицу позиций и распределение по классам — в виде
утверждённого макета. Проверяется автотестами на эталонах (инвариант: сумма
позиций и остатков равна числу брокера) и живой сверкой владельца с
приложением Т-Банка.

## 3. Задачи

**Порядок обязателен.** P-0 и I-3 сделаны. Дальше: I-1 → I-2 → I-4 → C-1 →
C-2 → C-3 → R-1 → B-1 → B-2 → A-1 → A-2 → A-3 → U-1 → U-2 → U-3 → U-4.

Ворота: R-1 раньше B-1; «ок» владельца на D-1 раньше U-1; «ок» на D-2 раньше
U-4. D-1 можно запускать уже сейчас — параллельно с I-x и C-x.

Пометки: **[_sec]** — ревью `security-reviewer` до коммита; **[виз]** —
визуальная, снимки и «ок» владельца; **[руки]** — подходит владельцу, чтобы
закрыть самому.

### Подготовка

- [x] **P-0. Репозиторий — сделано 03.12.2026.** Клон `investorize-platform`,
      коммит на `main` (`README.md`, `.gitignore`), ветка `dev`, обе ветки на
      GitHub, `.env` в `backend/.env`. Открыто одно — проверить в opencode
      `whoami` (Figma MCP) до D-1.

### Репозиторий и агентская инфраструктура

- [ ] **I-1. Перенос бэкенда.**
      Что делает: в новом репозитории `backend/` собирается, тесты зелёные,
      прежние ручки отвечают — поведение не меняется.
      Затронуто: создать `backend/` копией рабочего дерева
      `/Users/antohan/projects/investorize-backend` — вместе с
      незафиксированными правками и `.golangci.yaml`, без `.env`, `.cursor/`,
      `docs/`, `.github/`, `.git`. В `backend/go.mod` — `module
      github.com/Antohan/investorize-platform/backend`; заменить старый путь
      модуля во всех `import` и в `api/swagger/docs.go`. В корне: `README.md`,
      `.gitignore` (`.env`, `backend/bin/`, `frontend/node_modules/`,
      `frontend/dist/`, `backend/testdata/live/`, `tmp/`).
      Проверка: `cd backend && go build ./... && go test ./...`;
      `grep -rn "investorize-backend" backend` — пусто; smoke S-0
      (`docs/TESTING.md` §5).
      Ограничение: `.env` агент не читает и не копирует.

- [ ] **I-2. Имена пакетов без подчёркиваний.**
      Что делает: имена пакетов по `GO-BEST-PRACTICES.md` §1, поведение то же.
      Затронуто: `package`-строки и `import` во всех `backend/**/*.go`; пути
      папок не меняются. Соответствие: `core_errors→apperr`,
      `core_logger→logger`, `core_postgres_pool→pool`, `core_http_server→httpserver`,
      `core_http_response→httpresponse`, `brokers_tbank→tbank`,
      `accounts_service→accountsvc`, `accounts_repository_postgres→accountrepo`,
      `assets_repository_postgres→assetrepo`, `imports_service→importsvc`,
      `imports_http→importhttp`, `ledger_service→ledgersvc`,
      `ledger_repository_postgres→ledgerrepo`, `ledger_http→ledgerhttp`. Без
      изменений: `domain`, `ledger`, `brokers`, `sber`, `swagger`. Псевдонимы
      импортов, совпадающие с именем пакета, убираются.
      Проверка: `go build ./... && go test ./...`;
      `grep -rnE "^package [a-z_]*_" backend --include=*.go` — пусто;
      `gofmt -l backend` — пусто.

- [x] **I-3. Документация и агентская инфраструктура — сделано вне сессии
      03.12.2026.** В репозитории действует процесс `mailcat`: `AGENTS.md`,
      `opencode.json`, агенты (`implementer`, `tinvest-specialist`,
      `security-reviewer`), команды (`/stage`, `/check`, `/close`, `/design`,
      `/release`), навык `tinvest-reference`, скрипты (`check.sh` со сторожем
      навыка, `close-task.sh`, `env-check.sh`, `release-checks.sh`,
      `token-report.py`). Документация — в `docs/`: `ARCHITECTURE.md`,
      `SECURITY.md`, `TESTING.md`, `ROADMAP.md`, `GO-BEST-PRACTICES.md`,
      `UI-BRIEF.md`, `TINVEST-REFERENCE.md`, `PLAN-TEMPLATE.md`,
      `AI-AGENT-PRACTICES.md`, этот план, `research/`, `archive/`.
      Проверка: `./scripts/env-check.sh` зелёный; `cat docs/CURRENT` — одна
      строка; `./scripts/check-skill.sh` — OK.

- [ ] **I-4. Линтер, CI, таймауты.** **[sec]**
      Что делает: `/check` линтует и собирает; CI делает то же; сервер слушает
      только `127.0.0.1` и имеет таймауты.
      Затронуто: `backend/.golangci.yaml` (кандидаты по
      `GO-BEST-PRACTICES.md` §15.5 — включать по одному вместе с правкой кода);
      `.github/workflows/backend.yml` вместо `go.yml` (триггер `main`, фильтр
      `backend/**`: `go vet`, `golangci-lint`, `go test -race`, `go build`;
      версия Go из `go.mod`);
      `backend/internal/core/transport/http/server.go` (`ReadHeaderTimeout` 5 с,
      `ReadTimeout` 15 с, `WriteTimeout` 30 с, `IdleTimeout` 60 с) и
      `config.go` (`default:"127.0.0.1:8080"`), `backend/.env.example`;
      `backend/internal/core/repository/postgres/pool/{config.go,pool.go}`
      (`MaxConns` 10, `MinConns` 1, `MaxConnLifetime` 30 мин, `MaxConnIdleTime`
      5 мин).
      Проверка: `./scripts/check.sh` без вывода; smoke S-0.
      Ограничение: линтер, требующий спорной правки, не включается — запись в
      журнал.

### Дизайн

- [ ] **D-1. Макет: основной кадр.** **[виз]**
      Что делает: в Figma есть файл «Investorize — UI» со страницами «Токены»,
      «Стиль» и основным кадром экрана «Общее» в двух вариантах строки
      показателей.
      Как: команда `/design Общее` — `docs/UI-BRIEF.md` §9, шаги 2–5. `whoami`
      не отвечает — стоп и отчёт. Снимки (тёмная тема, оба варианта, светлая) —
      в отчёте, дальше ждать «ок».
      Затронуто: файл в Figma, `docs/UI-DESIGN.md` (ссылка, key, id кадров).
      Ограничение: ничего, кроме основного кадра, «заодно» не рисуется.

- [ ] **D-2. Макет: состояния, 1024, компоненты.** **[виз]**
      Что делает: остальные кадры `docs/UI-BRIEF.md` §6.2–6.3 и компоненты §7.
      Затронуто: файл в Figma, `docs/UI-DESIGN.md`.
      Проверка: снимки в отчёте; «ок» владельца.

### Клиент T-Invest

- [ ] **C-1. Транспорт и счета.** **[sec]**
      Что делает: клиент ходит в T-Invest только по белому списку, с лимитом
      частоты и повторами; токен есть только в заголовке — не в адресе, теле,
      ошибке.
      Затронуто — создать `backend/internal/brokers/tbank/api/`: `client.go`,
      `errors.go`, `ratelimit.go`, `whitelist.go`, `money.go`, `accounts.go`;
      тесты `client_test.go`, `whitelist_test.go`, `money_test.go`;
      `testdata/{get_accounts.json,err_token_invalid.json,whitelist.txt}`.
      Отдаёт:
      ```go
      func New(token string, opts ...Option) *Client
      func WithBaseURL(url string) Option // умолчание https://invest-public-api.tbank.ru/rest/
      func WithHTTPClient(c *http.Client) Option
      func WithRetry(max int, base time.Duration) Option // умолчание 3 и 500 мс
      func (c *Client) GetAccounts(ctx context.Context, req GetAccountsRequest) (GetAccountsResponse, error)
      type GetAccountsRequest struct{ Status AccountStatus `json:"status,omitempty"` }
      type GetAccountsResponse struct{ Accounts []Account `json:"accounts"` }
      type MoneyValue struct{ Currency string `json:"currency"`; Units int64 `json:"units"`; Nano int32 `json:"nano"` }
      type Quotation struct{ Units int64 `json:"units"`; Nano int32 `json:"nano"` }
      func (m MoneyValue) Decimal() decimal.Decimal
      func (q Quotation) Decimal() decimal.Decimal
      var ErrTokenInvalid, ErrRateLimited, ErrUnavailable, ErrNotConfigured, ErrInvalidResponse error
      type APIError struct{ Code, Message string; HTTPStatus int }
      ```
      Правила: путь `tinkoff.public.invest.api.contract.v1.<Service>/<Method>`;
      POST JSON; заголовок `Authorization: Bearer`; таймаут 15 с; повторы —
      только на 429, 5xx и сетевые ошибки; 5 запросов в секунду; метод — только
      из констант `whitelist.go`. Теги JSON — camelCase (предположение,
      проверяется в R-1).
      Тесты: `TestGetAccounts_Golden`, `TestClient_TokenInvalid` (ответ
      `{"code":"40003",…}` → `errors.Is(err, ErrTokenInvalid)`),
      `TestClient_RetriesOn429` (два 429, затем 200 — три вызова),
      `TestClient_GivesUpAfterMaxRetries`, `TestClient_TokenOnlyInHeader`,
      `TestClient_ErrorsDoNotLeakToken`, `TestWhitelist_MatchesApprovedList`,
      `TestMoney_Decimal` (`1234`+`560000000` → `1234.56`;
      `-1`+`-500000000` → `-1.5`).
      Проверка: `./scripts/check.sh`.

- [ ] **C-2. Портфель, остатки, справочник, цены.** **[sec]**
      Что делает: клиент отдаёт все методы итерации 1; справочники — не чаще
      15 вызовов в минуту.
      Затронуто: `portfolio.go`, `positions.go`, `instruments.go`, `prices.go`;
      `testdata/{get_portfolio,get_positions,shares,bonds,etfs,currencies,get_instrument_by,get_last_prices}.json`
      (синтетические по схеме портала, живые — R-1) и `testdata/README.md`;
      `whitelist.go`, `testdata/whitelist.txt` дополняются.
      Отдаёт (поля DTO — только потребляемые ниже; остальные — по
      `TINVEST-REFERENCE.md` §2):
      ```go
      func (c *Client) GetPortfolio(ctx context.Context, req PortfolioRequest) (PortfolioResponse, error) // {AccountID, Currency}
      type PortfolioPosition struct{ FIGI, InstrumentType, InstrumentUID, Ticker, ClassCode string; Quantity Quotation; AveragePositionPriceFIFO, CurrentPrice MoneyValue; ExpectedYieldFIFO Quotation; Blocked bool }
      type PortfolioResponse struct{ AccountID string; TotalAmountPortfolio MoneyValue; DailyYield MoneyValue; DailyYieldRelative Quotation; Positions []PortfolioPosition }
      func (c *Client) GetPositions(ctx context.Context, req PositionsRequest) (PositionsResponse, error) // {AccountID}; {Money []MoneyValue; Blocked []MoneyValue}
      func (c *Client) Shares(ctx context.Context, req InstrumentsRequest) (SharesResponse, error) // и так же Bonds, Etfs, Currencies
      type Bond struct{ FIGI, Ticker, ClassCode, ISIN, Name, Currency string; Lot int32; Nominal MoneyValue; UID, PositionUID string; BondType BondType }
      type Share struct; type Etf struct; type Currency struct // как Bond, без BondType
      func (c *Client) GetInstrumentBy(ctx context.Context, req InstrumentRequest) (InstrumentResponse, error) // {IDType, ClassCode, ID}
      func (c *Client) GetLastPrices(ctx context.Context, req GetLastPricesRequest) (GetLastPricesResponse, error) // {InstrumentIDs []string}
      type LastPrice struct{ FIGI, InstrumentUID string; Price Quotation; Time time.Time }
      ```
      Тесты: по golden-тесту на метод (деньги, количество, `BondType` и
      `Nominal.Currency` у замещающей облигации),
      `TestRateLimiter_WaitsWhenExhausted` (общий 5/с и справочники 15/мин),
      `TestWhitelist_MatchesApprovedList`; навык
      `.opencode/skills/tinvest-reference/SKILL.md` дополнить новыми методами —
      сторож `scripts/check-skill.sh` в `check.sh` держит его в согласии со
      справочником.
      Проверка: `./scripts/check.sh`.

- [ ] **C-3. Утилита tinvest-record.**
      Что делает: владелец одной командой записывает живые ответы в папку вне
      git и получает разбор облигаций для R-1.
      Затронуто: `backend/cmd/tinvest-record/main.go` — флаги `--out` (умолчание
      `testdata/live`), `--accounts`, `--portfolio <id>`, `--positions <id>`,
      `--catalog` (четыре справочника целиком), `--last-prices <id,…>`,
      `--inspect` (по записанным файлам, без запросов: таблица облигаций —
      тикер, количество, `currentPrice`, `nominal`, валюта, `bondType`,
      стоимость по трём формулам; ниже Σ позиций + остатки против
      `totalAmountPortfolio`);
      цель `record` в `backend/Makefile` (грузит `.env` через `set -a; .
      ./.env`). Тесты с живыми ответами: `*_test.go` с суффиксом `_Live` — skip,
      если `testdata/live` пуст.
      Тест: `TestConfig_MissingToken` — без `TINVEST_TOKEN` конфигурация
      клиента возвращает ошибку с текстом «TINVEST_TOKEN не задан».
      Проверка: `./scripts/check.sh`. Агенту запускать утилиту запрещено
      (`opencode.json`): живой запуск — сценарий S-R1, владелец.

- [ ] **R-1. Живые эталоны — вручную, владелец.** **[руки]**
      Что делает: записаны живие ответы; подтверждены регистр имён JSON,
      кодирование денег и enum, формат времени; выбрана формула замещающей
      облигации.
      Шаги (`docs/TESTING.md §5`, сценарий S-R1): `make -C backend record` (набор
      флагов — по подсказке утилиты; для `--last-prices` — идентификатор
      инструмента USD из записанного справочника валют); `go test
      ./internal/brokers/tbank/api -run Live -v`; `go run ./cmd/tinvest-record
      --inspect`; сверить с приложением Т-Банка стоимость одной рублёвой и одной
      замещающей облигации, итог портфеля и курс доллара.
      Результат — запись `iter1:R-1` в `CHANGELOG.md` (какая формула совпала,
      входит ли остаток в итог, реальные имена полей) и правка
      `docs/ARCHITECTURE.md §5.7` и `docs/TINVEST-REFERENCE.md §4`.
      Если регистр ответов не camelCase — задача-поправка тегов DTO до B-1.
      Коммит `iter1:R-1: живые эталоны и формула замещающей облигации`.

### Хранение и синхронизация

- [ ] **B-1. Схема и репозитории.** **[руки]**
      Что делает: база хранит счета Т-Банка, справочник инструментов и снимки;
      PDF-импорт работает как раньше.
      Затронуто: `backend/migrations/000001_init.up.sql` и `.down.sql` —
      переписать на месте по `ARCHITECTURE.md §5.4` (новые столбцы `accounts` и
      `assets`, `isin` → nullable; таблицы `cash_snapshots`,
      `portfolio_snapshots`, `position_snapshots` — с валютой каждой цены — и
      `sync_runs`);
      `backend/internal/core/domain/{account.go,asset.go}` (новые поля,
      конструктор `NewInstrument`); `internal/features/accounts/repository/postgres/{upsert_broker_account.go,list_synced.go,touch_sync.go}`;
      `internal/features/assets/repository/postgres/{upsert_instruments.go,list_by_uids.go,resolve.go}`;
      новый `internal/features/snapshots/{domain.go,repository/postgres/{repository.go,save.go,latest.go}}`.
      Отдаёт:
      ```go
      func (r *accountrepo.AccountRepository) UpsertBrokerAccount(ctx context.Context, a domain.Account) (domain.Account, error)
      func (r *accountrepo.AccountRepository) ListSynced(ctx context.Context) ([]domain.Account, error)
      func (r *accountrepo.AccountRepository) TouchSync(ctx context.Context, id int, at time.Time) error
      func (r *assetrepo.AssetRepository) UpsertInstruments(ctx context.Context, in []domain.Asset) (int, error)
      func (r *assetrepo.AssetRepository) ListByUIDs(ctx context.Context, uids []string) ([]domain.Asset, error)
      func (r *assetrepo.AssetRepository) ResolveByFIGI(ctx context.Context, figi string) (domain.Asset, error)
      func (r *assetrepo.AssetRepository) GetCurrencyInstrument(ctx context.Context, code string) (domain.Asset, error) // asset_type = 'currency', currency = code
      // package snapshots — типы; package snapshotsrepo — репозиторий
      type Batch struct{ AccountID int; TakenOn time.Time; Cash []CashSnapshot; Portfolio PortfolioSnapshot; Positions []PositionSnapshot }
      func (r *snapshotsrepo.Repository) Save(ctx context.Context, b snapshots.Batch) error // одна транзакция; за тот же день перезапись
      func (r *snapshotsrepo.Repository) LatestPortfolio(ctx context.Context, accountID int) (snapshots.PortfolioSnapshot, error)
      func (r *snapshotsrepo.Repository) LatestPositions(ctx context.Context, accountID int) ([]snapshots.PositionSnapshot, error)
      func (r *snapshotsrepo.Repository) LatestCash(ctx context.Context, accountID int) ([]snapshots.CashSnapshot, error)
      ```
      Проверка: `make migrate-up`, `migrate-down`, `migrate-up` на пустой базе;
      тесты с `INVESTORIZE_TEST_DSN` (`TestUpsertInstruments_Idempotent`,
      `TestSave_OverwritesSameDay`, `TestLatest_ReturnsNewest`), без DSN — skip.
      Ограничение: `ledger_events` не трогается (итерация «Сделки»).

- [ ] **B-2. Синхронизация.**
      Что делает: при старте бэкенда счета, справочник и снимки загружаются;
      ошибка одного счёта не мешает остальным; неверный токен останавливает всё.
      Затронуто: `internal/features/sync/{service.go,mapper.go}`,
      `internal/features/sync/repository/postgres/runs.go`, `cmd/api/main.go`,
      `backend/internal/brokers/tbank/api/config.go` (`TINVEST_TOKEN`; пустой —
      клиента нет, предупреждение в лог); `backend/.env.example` (`TINVEST_TOKEN=`).
      Отдаёт:
      ```go
      // package syncsvc
      type Report struct{ Accounts, Instruments, Positions int; Runs []RunResult; StartedAt, FinishedAt time.Time }
      type RunResult struct{ Kind string; AccountID int; Status string; Items int; Err string }
      func New(tb TBank, accounts AccountRepo, assets AssetRepo, snaps SnapshotRepo, runs RunRepo, log *logger.Logger) *Service
      func (s *Service) SyncAll(ctx context.Context) (Report, error) // каталог один раз, затем каждый счёт: портфель + остатки → snapshots.Batch
      func (s *Service) LastRun(ctx context.Context) (RunResult, bool, error)
      ```
      Порты — интерфейсы в `service.go` с методами C-2 и B-1. В `main.go`:
      `SyncAll` в горутине с таймаутом 2 минуты, при остановке владелец её
      дожидается; ошибки — в лог, не фатальны.
      Тесты (фейки портов): `TestSyncAll_HappyPath` (по одному вызову каждого
      справочника, по одному `Save` на счёт), `TestSyncAll_AccountErrorContinues`,
      `TestSyncAll_TokenInvalidStops`, `TestMapper_ReplacedBondKeepsNominal`.
      Проверка: `./scripts/check.sh`; smoke S-0 — в `portfolio_snapshots`
      появилась строка.

### API

- [ ] **A-1. Счета, синхронизация, конверт ошибок.** **[руки]**
      Что делает: `GET /api/accounts`, `POST /api/sync`; ошибки — конвертом
      `code` + `message` без внутренностей; вторая синхронизация не идёт
      параллельно с первой.
      Затронуто: `internal/core/transport/http/response/handler.go` (`Error(status
      int, code, message string)`, `Fail(err error)`; `errorResponse` с
      `err.Error()` удалить); обработчики
      `internal/features/{ledger,imports}/transport/http/mount.go` — перейти на
      `Fail`; новые `internal/features/accounts/transport/http/mount.go` и
      `internal/features/sync/transport/http/mount.go`; параметры `Mount` —
      интерфейсы `AccountLister` и `Synchronizer`, чтобы тесты подставляли
      фейки; `AccountLister` реализует `accountrepo.AccountRepository` —
      отдельного сервиса счетов нет; `internal/features/sync/service.go`
      (`ErrInProgress` под `sync.Mutex`); `cmd/api/main.go` (`r.Route("/api", …)`).
      Коды: `not_found` 404, `invalid_argument` 400, `conflict` 409,
      `sync_in_progress` 409, `tbank_token_missing` 409, `tbank_token_invalid`
      502, `tbank_unavailable` 502, `internal` 500. Тексты на русском:
      «Токен Т-Банка не задан — добавьте TINVEST_TOKEN в .env», «Токен Т-Банка
      неактуален — выпустите новый».
      Форматы: `GET /api/accounts` → `{"accounts":[{"id":1,"broker":"tbank","name":"Основной","type":"TINKOFF","status":"ACCOUNT_STATUS_OPEN","synced_at":"2026-12-03T17:42:00Z"}]}`;
      `POST /api/sync` → 200 с телом `Report` (snake_case, время RFC 3339 UTC).
      Пустой список — `[]`, не `null`.
      Тесты: `TestAccounts_EmptyArrayNotNull`, `TestSync_TokenMissing`,
      `TestSync_InProgress`, `TestFail_NotFound`, `TestFail_InternalHidesDetail`.
      Проверка: `./scripts/check.sh`; smoke S-0: `curl 127.0.0.1:8080/api/accounts`.

- [ ] **A-2. Расчёт «портфель сейчас».**
      Что делает: из последнего снимка, справочника и курса доллара считается
      обзор экрана; каждая сумма объясняется формулой.
      Затронуто: `internal/features/portfolio/{domain.go,calc.go}`. Формулы —
      `ARCHITECTURE.md §5.7` и решение R-1. Позиция не в рублях — `InRub=false`,
      `Note="нужен пересчёт"`, в итоги не входит.
      Отдаёт:
      ```go
      // package portfoliodomain
      type Overview struct{ AccountID int; AccountName, Currency string; TakenAt time.Time; TotalValue, Invested, Profit, ProfitPercent, DailyYield, DailyYieldPercent decimal.Decimal; Unconverted int; Groups []Group; Cash []CashBalance; Positions []Position }
      type Group struct{ Kind string; Count int; Value, Invested, Profit, ProfitPercent, Share decimal.Decimal }
      type Position struct{ InstrumentUID, FIGI, Ticker, Name, Kind string; Quantity, Price, AveragePriceFIFO, Value, Invested, Profit, ProfitPercent, Share decimal.Decimal; InRub bool; Note string }
      type OverviewInput struct{ Account domain.Account; Portfolio snapshots.PortfolioSnapshot; Positions []snapshots.PositionSnapshot; Cash []snapshots.CashSnapshot; Instruments map[string]domain.Asset /* по instrument_uid */; USDRate decimal.Decimal /* 1, если не нужен */ }
      func PositionValue(p snapshots.PositionSnapshot, instr domain.Asset, usdRate decimal.Decimal) (value decimal.Decimal, inRub bool, err error)
      func Build(in OverviewInput) (Overview, error) // группы, итоги, проценты, доли
      ```
      Тесты (`calc_test.go`): `TestPositionValue_Stock`, `_RubBond`,
      `_ReplacedBond` (формула R-1), `_ForeignCurrencyFlagged`;
      `TestBuild_GroupsAndShares` (демо-числа `UI-BRIEF.md` §6.1: сумма групп
      равна стоимости); `TestBuild_ZeroInvestedNoPanic`;
      `TestBuild_ForeignNotSummed`; `TestBuild_Invariant_Live` — только когда
      в `backend/testdata/live/` есть `get_portfolio.json`, `get_positions.json`,
      `bonds.json` и, если нужна формула с курсом, `currencies.json` с
      `get_last_prices.json`: |Σ позиций + остатки − `totalAmountPortfolio`| ≤
      0,01; иначе skip.
      Проверка: `./scripts/check.sh`.

- [ ] **A-3. Ручка `/api/portfolio`.** **[руки]**
      Что делает: интерфейс получает обзор одного счёта или всех счетов.
      Затронуто: `internal/features/portfolio/{service.go,transport/http/mount.go}`,
      `cmd/api/main.go`.
      Отдаёт: `func New(snaps SnapshotReader, assets AssetReader, accounts
      AccountReader, tb PriceGetter) *Service`; `func (s *Service)
      Overview(ctx, accountID int) (portfoliodomain.Overview, error)` — `0` —
      все счета суммой; нет снимка → `apperr.ErrNotFound`. Курс доллара:
      инструмент — `GetCurrencyInstrument(ctx, "USD")`, цена —
      `tb.GetLastPrices([uid])`; рублей за доллар = цена / номинал (формула
      валюты `TINVEST-REFERENCE.md` §1.6; проверена в R-1). Ручка
      `GET /api/portfolio?account_id=`: 200 JSON snake_case, деньги и проценты
      строками (`"67680.00"`, `"7.94"`), `taken_at` RFC 3339; `account_id` не
      число → 400; неизвестный счёт или нет снимка → 404.
      Тесты: `TestPortfolio_DecimalsAsStrings`, `TestPortfolio_UnknownAccount404`,
      `TestPortfolio_BadID400`, `TestPortfolio_AllAccountsSums`.
      Проверка: `./scripts/check.sh`; smoke S-1…S-3 (владелец).

### Интерфейс

- [ ] **U-1. Каркас приложения.** **[виз]**
      Что делает: приложение открывается на пустой вкладке «Общее» с боковой
      панелью, шапкой, сегмент-контролом, переключателем счёта и темы; без
      бэкенда — состояние ошибки.
      Затронуто: `frontend/` — `package.json`, `vite.config.ts`, `tsconfig.json`,
      `eslint.config.ts`, `.prettierrc.json`, `index.html`, `src/main.ts`,
      `src/app/{App.vue,AppShell.vue,SidebarNav.vue,PageHeader.vue,SegmentedControl.vue,AccountSwitcher.vue,router/index.ts,stores/theme.ts,styles/{tokens.css,base.css}}`,
      `src/shared/ui/{AppIcon.vue,IconButton.vue}`, `src/shared/api/{client.ts,types.ts}`,
      `src/shared/lib/format.ts`, `src/features/portfolio/stores/portfolio.ts`,
      `src/pages/CommonPage.vue` (заглушка). Зависимости — `ARCHITECTURE.md`
      `SECURITY.md`, правило 6. История маршрутов — `createWebHistory`. Токены темы —
      переменные из Figma в `tokens.css` под `data-theme="dark|light"`.
      Отдаёт:
      ```ts
      request<T>(path: string, init?: RequestInit): Promise<T>
      getAccounts(): Promise<Account[]>; runSync(): Promise<Report>; getPortfolio(accountId: number): Promise<Overview>
      formatMoney(value: string | null, currency: string): string // "213824.36", RUB → «213 824,36 ₽»; "-2400.00" → «−2 400,00 ₽»; null → «—»; знак валюты — по словарю
      formatPercent(value: string | null): string // "7.94" → «7,94%»
      formatQuantity(value: string): string // "15" → «15»; "0.000125" → «0,000125»
      // store: accounts, accountId (0 — все), status: 'idle'|'loading'|'ready'|'error', errorCode; loadAccounts(), selectAccount(id), refresh()
      ```
      Тесты: `format.spec.ts`, `client.spec.ts` (конверт ошибки → `{code,
      message}`), `theme.spec.ts` (умолчание — dark; переключение меняет
      `data-theme`).
      Проверка: `npm --prefix frontend run typecheck`, `lint`, `test -- --run`;
      снимки шела dark и light в отчёте.

- [ ] **U-2. Сборка, статика, `/check`, снимки.**
      Что делает: `make dev` поднимает всё; `make build` собирает приложение,
      которое раздаёт бэкенд; `/check` проверяет фронтенд; снимок экрана —
      одной командой.
      Затронуто: корневой `Makefile` (`dev`, `build`, `test`, `lint`; Postgres —
      `backend/docker-compose.yaml`, цели `backend/Makefile` вызываются с `-C`);
      `internal/core/transport/http/static.go` (`MountSPA(r chi.Router, dir
      string)`: файлы из `frontend/dist`, GET вне `/api` без расширения →
      `index.html`; каталога нет — не монтируется), `config.go`
      (`HTTP_STATIC_DIR`, умолчание `../frontend/dist`), `cmd/api/main.go`;
      `scripts/check.sh` (блок `frontend/`: typecheck, lint, test, build);
      `scripts/shoot.mjs` (`node scripts/shoot.mjs <url> <out.png> --width 1440
      --theme dark`, Playwright); `opencode.json` (разрешить `npm*`, `npx*`,
      `node*`).
      Тесты: `TestMountSPA_FallbackToIndex`, `TestMountSPA_ApiNotFoundJson`.
      Проверка: `./scripts/check.sh` без вывода; после `make build` адрес
      `http://127.0.0.1:8080/analytics/common` отдаёт `index.html`.

- [ ] **U-3. Виджеты экрана «Общее».** **[виз]**
      Что делает: строка показателей, «Портфель», «Валюта», таблица позиций —
      по макету Figma, на демо-данных.
      Затронуто: `src/widgets/kpi/{KpiRow.vue,KpiCard.vue,DeltaPill.vue}`,
      `src/widgets/portfolio/{PortfolioCard.vue,PortfolioRing.vue,GroupRow.vue}`,
      `src/widgets/cash/CashRow.vue`,
      `src/widgets/positions/{PositionsCard.vue,PositionsTable.vue,AssetCell.vue}`,
      `src/shared/ui/{Card.vue,SkeletonBlock.vue,EmptyState.vue,AlertBanner.vue,SearchField.vue,ShareBar.vue}`,
      `src/features/portfolio/demo.ts` (числа `UI-BRIEF.md` §6.1),
      `src/pages/CommonPage.vue`. Виджеты получают данные пропсами и в API не
      ходят. `PortfolioRing` — свой SVG (четыре дуги `stroke-dasharray`), без
      библиотеки. Таблица: поиск по названию и тикеру, сортировка по клику,
      умолчание — текущая стоимость по убыванию.
      Тесты: `KpiCard.spec.ts` (значение, вариант плашки, прочерк для `null`),
      `PositionsTable.spec.ts` (8 строк, две строки в ячейке, поиск «сбер» → 1
      строка, сортировка), `PortfolioRing.spec.ts` (доли дуг 60,79 / 21,57 /
      11,90 / 5,74), `GroupRow.spec.ts`.
      Проверка: `./scripts/check.sh`; снимки dark и light рядом с макетом —
      «ок» владельца.

- [ ] **U-4. Данные и состояния.** **[виз]**
      Что делает: экран показывает живые данные и все состояния `UI-BRIEF.md`
      §6.2.
      Затронуто: `src/pages/CommonPage.vue` (store вместо `demo.ts` — он
      остаётся для тестов), `src/features/portfolio/stores/portfolio.ts`
      (`overview`, `syncing`, `refresh`), `src/app/composables/useTweenedNumber.ts`,
      `src/app/PageHeader.vue` (время, точка статуса, вращение значка).
      Состояния: `loading` → скелеты; `tbank_token_missing` → «Токен Т-Банка не
      задан»; `tbank_token_invalid` → «неактуален»; ошибка при готовых данных →
      красная полоса и «Обновить»; пустой счёт; «Ничего не найдено». Число
      пересчитывается за 400 мс; при `prefers-reduced-motion` — без анимации.
      Тесты (`CommonPage.spec.ts`, мок `src/shared/api/client`): по тесту на
      каждое состояние.
      Проверка: `./scripts/check.sh`; снимки состояний; smoke S-1…S-5.

## 4. Definition of Done

- На странице видны реальные позиции счёта владельца; по акциям, фондам и
  облигациям, включая замещающие, цифры совпадают с приложением Т-Банка
  (smoke S-3, S-5 — «ок» владельца).
- `TestBuild_Invariant_Live` зелёный на живом эталоне R-1.
- «Обновить» перезагружает данные и показывает время и статус (smoke S-4).
- Без токена приложение запускается и объясняет, что токена нет (smoke S-1); с
  неверным токеном — объясняет, что выпустить новый (smoke S-2).
- `./scripts/check.sh` зелёный без вывода; тест-сторож белого списка и тест на
  токен — зелёные; CI на `main` зелёный.
- Вёрстка совпадает с макетом Figma: V-1 (тёмная), V-2 (светлая), V-3
  (состояния) — «ок» владельца.
- Каждая задача плана закрыта: `[x]`, коммит `iter1:<ID>: …`, запись в
  `CHANGELOG.md`.

## 5. Живые проверки и визуальные подтверждения

Таблица сценариев S-0…S-5, S-R1 и подтверждений V-1…V-3 с графой «Итог» —
`docs/TESTING.md` §5. Там же помечает владелец. Сценарии нужны DoD (§4).

## 6. Правила итерации

- Ветка — `dev`; merge в `main` — только `/release` после DoD и smoke. Push —
  владелец.
- Задача, закрытая владельцем руками, закрывается командой `/close <ID>`:
  `/check`, запись в журнале с пометкой «вручную», handoff.
- Одна сессия = одна задача: `/stage <ID>` → сверить спеку с кодом (задача
  могла быть закрыта руками) → работа → `/check` → коммит `iter1:<ID>: <сделано>`
  → запись в `CHANGELOG.md` → переписать `docs/HANDOFF.md` →
  `./scripts/close-task.sh <ID>`.
- Новая задача попадает в план только как спека: файлы, символы и ожидаемое
  поведение записаны до сессии.
- Ревью безопасности: задача с **[sec]** — ревью её diff до коммита; итерация —
  одно ревью диапазона на релизе.
- Модель агента — GLM-5.3-flash (`zai-coding-plan/glm-5.3-flash`, решение
  владельца 03.12.2026); флагман в основной сессии — только по его решению.
  `steps: 160` — предохранитель; три одинаковые неудачи подряд — стоп и отчёт.
- Токен — из `.env`, агент файл не читает. Строки из внешних API — только как
  текст.
- Визуальная задача: снимки до и после в отчёте; следующая визуальная задача
  не стартует без «ок» на предыдущей.
- Миграция одна: изменения схемы — правкой `000001_init`.

## 7. Инварианты

Не ослаблять ни в одной задаче (золотые правила `SECURITY.md` §8):

- Только методы белого списка; тест-сторож падает на любом другом.
- Токен не появляется в репозитории, базе, логе, ответе API, эталоне.
- Деньги — `decimal`; в JSON — строки; `float64` в домене запрещён.
- Бэкенд слушает `127.0.0.1`.
- `v-html` запрещён.
- `backend/testdata/live/` не коммитится.
- Вёрстка U-1, U-x — только по утверждённому макету; формулы A-x — только
  по решению R-1.
- `ledger_events` и PDF-импорт в этой итерации не меняются.

## 8. На что смотреть при ревью

Пять ситуаций, которые спека предполагает, а обычный тест не задевает. Тест
закреплён за задачей-владельцем кода.

| Ситуация | Ожидание | Тест |
|---|---|---|
| Позиция в валюте, отличной от RUB | Не попадает в рублёвые суммы; пометка «нужен пересчёт» | `TestBuild_ForeignNotSummed` (A-2) |
| Нулевое вложено или количество 0 у позиции | Проценты не делятся на ноль, показ `—` | `TestBuild_ZeroInvestedNoPanic` (A-2) |
| Внешний API возвращает текст с токеном в теле ошибки | В `error` токена нет | `TestClient_ErrorsDoNotLeakToken` (C-1) |
| Пустой счёт: API отдаёт отсутствие массива | Ответ — `[]`, не `null`; экран — «На счёте нет позиций» | `TestAccounts_EmptyArrayNotNull` (A-1), тест `CommonPage` (U-4) |
| Два «Обновить» подряд | Одна выгрузка; вторая — 409 `sync_in_progress` | `TestSync_InProgress` (A-1) |
