---
name: tinvest-reference
description: Точные REST-шаблоны T-Invest API для Investorize — использовать при любой работе с клиентом Т-Банка, чтобы не выдумывать методы, поля и лимиты
---

# T-Invest Reference (compact)

Full reference: `docs/TINVEST-REFERENCE.md` — open one method's section (`§2.N`),
never the whole file. Below are the minimal skeletons for the iteration-1
methods. Rule: a method, field, enum value or limit that appears neither here
nor there does NOT exist — ask the user.

## Transport

`POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.<Service>/<Method>`
`Authorization: Bearer <token>` (read-only token, from `TINVEST_TOKEN` only),
`Content-Type: application/json`. Success — HTTP 200. Error body:
`{"code": "40003", "message": "…"}` → `ErrTokenInvalid`.

Field names in *requests* are camelCase (portal). The case in *responses* and
the enum encoding are confirmed only by the live fixtures (scenario S-R1);
until then the DTO tags are camelCase too.

## Limits

5 requests per second per source. `InstrumentsService/Shares`,
`InstrumentsService/Bonds`, `InstrumentsService/Etfs` — 15 per minute, one call
each per sync. Retry only on 429, 5xx and network errors: at most three times
with a growing pause (≥ 4 s for the catalog methods).

## Money

`MoneyValue { currency, units, nano }`, `Quotation { units, nano }` → one
decoder into `decimal`: value = `units + nano × 10⁻⁹` (nano may be negative).
The scale of `nano` is verified on the live fixtures.

## Skeletons (request bodies)

UsersService/GetAccounts:
```json
{}
```

OperationsService/GetPortfolio:
```json
{"accountId": "<account id>", "currency": "RUB"}
```

OperationsService/GetPositions:
```json
{"accountId": "<account id>"}
```

InstrumentsService/Shares, InstrumentsService/Bonds, InstrumentsService/Etfs,
InstrumentsService/Currencies:
```json
{}
```

InstrumentsService/GetInstrumentBy:
```json
{"idType": "INSTRUMENT_ID_TYPE_UID", "id": "<uid>"}
```
`InstrumentIdType`: `INSTRUMENT_ID_TYPE_FIGI`, `INSTRUMENT_ID_TYPE_TICKER`
(needs `classCode`), `INSTRUMENT_ID_TYPE_UID`, `INSTRUMENT_ID_TYPE_POSITION_UID`.

MarketDataService/GetLastPrices:
```json
{"instrumentId": ["<uid>", "<uid>"]}
```

## Enums seen in iteration 1

`AccountStatus`: `ACCOUNT_STATUS_NEW`, `ACCOUNT_STATUS_OPEN`,
`ACCOUNT_STATUS_CLOSED`, `ACCOUNT_STATUS_ALL` (filter), plus
`ACCOUNT_STATUS_UNSPECIFIED`.
`AccountType`: `ACCOUNT_TYPE_TINKOFF`, `ACCOUNT_TYPE_TINKOFF_IIS`,
`ACCOUNT_TYPE_INVEST_BOX`, `ACCOUNT_TYPE_INVEST_FUND`, `ACCOUNT_TYPE_DEBIT`,
`ACCOUNT_TYPE_SAVING`.
`AccessLevel`: `ACCOUNT_ACCESS_LEVEL_FULL_ACCESS`,
`ACCOUNT_ACCESS_LEVEL_READ_ONLY`, `ACCOUNT_ACCESS_LEVEL_NO_ACCESS`.
`BondType`: `BOND_TYPE_REPLACED` (замещающая облигация).
`LastPriceType`: `LAST_PRICE_EXCHANGE`, `LAST_PRICE_DEALER`.

## Traps

- Bond prices come in points (percent of nominal): `price / 100 × nominal`.
- A replaced bond has a USD nominal with RUB settlement: its formula is fixed
  by the R-1 decision — never guess it.
- `expectedYield` / `expectedYieldFifo` are in the instrument's currency.
- The USD rate instrument is the `Currencies` entry with `currency = "USD"`;
  rubles per dollar = price / nominal.
- An operation id may change over time: the operations sync is a full refresh
  with reconciliation.
- An empty list stays `[]`, never `null`.
