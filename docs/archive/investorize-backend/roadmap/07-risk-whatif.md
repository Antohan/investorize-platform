# Phase 7 — Risk и What-If

| Поле | Значение |
|------|----------|
| Статус | `planned` |
| Релиз | R5 |
| Цели продукта | #6 моделирование и риск; #7 сценарии What-If |

## Цель

Метрики риска портфеля и мгновенный прогноз «что будет, если продам…».

## Scope

### Входит

- Daily prices → time series equity
- Метрики: volatility, max drawdown, Sharpe (risk-free rate из config)
- What-if: `POST /accounts/{id}/scenarios/sell` — dry-run FIFO + tax, без записи в ledger

### Не входит

- Полноценный Monte-Carlo / факторные модели
- Автоматическая ребалансировка

## Acceptance criteria

- [ ] Метрики считаются на сохранённой истории цен (или явно ошибка, если истории нет)
- [ ] What-if использует тот же FIFO/tax engine, что и боевой пересчёт
- [ ] What-if не мутирует lots/events

## Задачи

- [ ] Хранение daily prices / equity snapshots
- [ ] Risk service (vol, MDD, Sharpe)
- [ ] Scenario service (sell fraction / qty)
- [ ] Svelte: экран метрик + форма what-if

## Детальная аналитика

> Шаблон: [_template-analysis.md](./_template-analysis.md).

### Контекст и мотивация

TODO

### Формулы метрик

TODO: окно volatility, annualization, определение equity curve, Sharpe.

### What-If семантика

TODO: «половина» = qty vs market value; комиссии в симуляции; налог.

### API / контракт для Svelte

| Method | Path | Notes |
|--------|------|-------|
| GET | `/accounts/{id}/risk` | from/to, benchmark optional |
| POST | `/accounts/{id}/scenarios/sell` | dry-run |

### Риски и открытые вопросы

| Риск / вопрос | Статус | Решение / владелец |
|---------------|--------|--------------------|
| Источник risk-free rate | open | Config / ЦБ ключевая |
| Недостаточно истории цен | open | Явная ошибка в API |

### Референсы

TODO
