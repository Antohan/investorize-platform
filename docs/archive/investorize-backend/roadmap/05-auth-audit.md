# Phase 5 — Авторизация и аудит

| Поле | Значение |
|------|----------|
| Статус | `planned` |
| Релиз | R4 |
| Цели продукта | #8 авторизация и аудит |

## Цель

Пользователи, владение счетами, логирование критических действий.

## Scope

### Входит

- Users + `user_id` / ownership на accounts
- JWT или session cookies + middleware chi
- Audit log: кто / когда / что (import, пересчёт FIFO, ручная правка события)
- Svelte: login; привязка токена Т-Банка (encrypted at rest)

### Не входит

- SSO / OAuth провайдеры (можно позже)
- Полноценный RBAC для организаций

## Acceptance criteria

- [ ] Чужой `account_id` недоступен без ownership
- [ ] Критические действия пишутся в audit с user id и timestamp
- [ ] Токен Т-Банка не отдаётся в API responses и не логируется plaintext

## Задачи

- [ ] Миграции users, credentials, account_users, audit_log
- [ ] Auth middleware + handlers
- [ ] Шифрование broker token
- [ ] Svelte login flow

## Детальная аналитика

> Шаблон: [_template-analysis.md](./_template-analysis.md).

### Контекст и мотивация

TODO

### Модель данных

TODO: users, sessions/refresh, audit_log schema.

### Угрозы и меры

TODO: brute force, token leakage, IDOR на accounts.

### API / контракт для Svelte

| Method | Path | Notes |
|--------|------|-------|
| POST | `/auth/register` | TODO: нужен ли register в v1 |
| POST | `/auth/login` | |
| POST | `/auth/logout` | |
| PUT | `/accounts/{id}/broker-token` | write-only |

### Риски и открытые вопросы

| Риск / вопрос | Статус | Решение / владелец |
|---------------|--------|--------------------|
| JWT vs cookie sessions | open | |
| Нужен ли self-register | open | |

### Референсы

TODO
