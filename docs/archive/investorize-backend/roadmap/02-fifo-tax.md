# Phase 2 — Cost Basis FIFO + НДФЛ 13%

| Поле | Значение |
|------|----------|
| Статус | `planned` (**следующий крупный шаг** после этапа 1) |
| Релиз | R2 |
| Цели продукта | #2 cost basis; часть #0 и #4 (налог) |
| Зависит от | [этап 1](./stage-01-ingest-persist.md) **done** — события в `ledger_events` |

## Цель

Юридически осмысленный realized P&L и расчёт НДФЛ 13% на базе FIFO-лотов.

## Scope

### Входит

1. FIFO engine: `buy` → открыть lot(s); `sell` → закрыть по FIFO.
2. Комиссии и НКД в cost basis — по правилам РФ (зафиксировать в аналитике + тестах).
3. Tax engine v1:
   - `taxable_income = max(0, realized_pnl + coupons + dividends - deductible_costs)`
   - `tax_due = taxable_income * 0.13`
   - учесть `tax_withholding` → `tax_balance`
4. Поле/срез `tax_year` (логика переноса убытков — позже).
5. Golden tests: buy→buy→sell partial; sell с НКД; купон без продажи.

### Не входит

- ИИС А/Б, прогрессия 15%, перенос убытков между годами
- Tax loss harvesting UI/алгоритм подбора (Phase 6)
- What-if (Phase 7)

## Acceptance criteria

- [ ] Full rebuild позиций/лотов по событиям счёта даёт детерминированный результат
- [ ] Realized P&L на фикстурах совпадает с ожидаемым (golden)
- [ ] Налог 13% и учёт удержанного брокером считаются в summary за период
- [ ] Деньги только через `decimal`, без `float64`

## Задачи

- [ ] `Lot` / `LotClose` persistence или пересчёт in-memory + snapshot
- [ ] FIFO service + tax service
- [ ] Golden fixtures в `testdata/`
- [ ] Документировать правила НКД/комиссий в аналитике ниже **до** спорных кейсов в коде

## Детальная аналитика

> Шаблон: [_template-analysis.md](./_template-analysis.md). Критичная фаза — сюда в первую очередь писать разбор правил.

### Контекст и мотивация

TODO

### Алгоритм FIFO

TODO: псевдокод открытия/закрытия лотов, partial sell, нулевая позиция.

### Правила РФ: комиссии, НКД, купоны

TODO: что входит в расход при продаже; НКД при покупке/продаже; купон vs курсовая разница.

### Формулы НДФЛ v1

```text
taxable_income = max(0, realized_pnl + coupons + dividends - deductible_costs)
tax_due        = taxable_income * 0.13
tax_balance    = tax_due - tax_withheld
```

TODO: уточнить `deductible_costs`; округление (копейки).

### Граничные случаи

| Кейс | Ожидаемое поведение |
|------|---------------------|
| Sell больше, чем позиция | TODO: ошибка |
| Corporate actions / сплит | out of scope MVP — зафиксировать |
| Валютный актив, налог в RUB | TODO / Phase 8 FX |

### Тест-план

- Unit: чистый FIFO без БД
- Golden: YAML/JSON цепочки событий → lots + tax
- Integration: rebuild после импорта

### Риски и открытые вопросы

| Риск / вопрос | Статус | Решение / владелец |
|---------------|--------|--------------------|
| Расхождение с расчётом брокера | open | Сверять на реальной выписке Т-Банка |
| Full rebuild vs incremental | decided | MVP: full rebuild (см. decisions.md) |

### Референсы

TODO: статьи НК РФ / разъяснения; документация Т-Банка по налогам.
