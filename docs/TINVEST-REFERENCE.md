# T-Invest API: справочник

> **Статус:** черновик от 03.12.2026.
> **Источник истины:** локальные копии proto-контрактов официального репозитория `RussianInvestments/investAPI` (каталог `src/docs/contracts/`, ветка `main`, скачаны 02.12.2026; хеш коммита не записан) и локальные сохранённые тексты страниц портала T-Bank Invest API.
> **Правило:** «нет в справочнике — спросить, не выдумывать». Всё, чего нет в источниках, помечено «не описано в источниках» либо «проверить на живом токене (R-N)». Поля, типы, значения перечислений, пути, лимиты и описания скопированы из источников дословно; пустой комментарий в proto обозначается «—».

---

## 1. Общее

### 1.1. Адрес и REST

**Base URL** (воспроизведён со страниц конкретных методов портала, например `api_users-service-get-accounts.txt`):

```
https://invest-public-api.tbank.ru/rest/
```

**Формирование пути метода** — по всем имеющимся страницам методов путь строится одинаково:

```
POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.<Service>/<Method>
```

Примеры из страниц портала (дословно):

| Метод | Адрес со страницы портала |
|---|---|
| `UsersService.GetAccounts` | `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.UsersService/GetAccounts` |
| `OperationsService.GetPortfolio` | `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.OperationsService/GetPortfolio` |
| `OperationsService.GetPositions` | `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.OperationsService/GetPositions` |
| `OperationsService.GetOperationsByCursor` | `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.OperationsService/GetOperationsByCursor` |
| `MarketDataService.GetCandles` | `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.MarketDataService/GetCandles` |
| `InstrumentsService.GetDividends` | `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/GetDividends` |
| `InstrumentsService.GetBondCoupons` | `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/GetBondCoupons` |

- HTTP-метод: `POST` — на всех страницах методов портала.
- Content-Type запроса: `application/json` — на всех страницах методов портал указывает «Request body schema application/json».
- Тело запроса: JSON-объект с полями запроса соответствующего proto-сообщения. Пустой запрос передаётся как пустой JSON-объект `{}` — в источниках явно не описано; проверить на живом токене (R-1).
- Как HTTP-запрос транслируется во внутренний gRPC-вызов — в `restapi.txt` не описано.

**Что дословно говорит `restapi.txt`** (страница портала «Протоколы → REST»):

> «Для работы c использованием REST можно использовать API. C помощью него вы можете тестировать методы API для Т-Банк Инвестиций.»
> «Успешный ответ будет иметь статус 200. Данные в успешном ответе можно раскрыть, нажать на +. Часто структура ответа имеет большую вложенность.»
> «В случае ошибки в блоке Ответ отобразится код ошибки и описание.»
> «В ответе сервера также есть заголовки. Они содержат информацию о трекинге запроса, статусе ответа, лимитах и другие данные. Для просмотра заголовков в блоке Ответ нажмите на вкладку Headers.»
> «Для REST API характерны отдельные коды ошибок.»
> «Поддерживаемые протоколы — gRPC и REST.» (это из `intro_developer_eol_v1.txt`)

Страница `restapi.txt` описывает встроенный в документацию интерактивный инструмент («API») и Swagger UI; общего описания маппинга полей она не содержит.

**Имена JSON-полей.** Общего правила об именовании (camelCase / snake_case / proto-имена) ни `restapi.txt`, ни другие источники не формулируют. Фактически, на страницах конкретных методов портала поля запроса показаны в **camelCase**, производном от proto-имён (snake_case):

| Proto-поле | JSON-имя на странице портала | Метод |
|---|---|---|
| `account_id` | `accountId` | GetPortfolio, GetPositions, GetOperationsByCursor |
| `instrument_id` | `instrumentId` | GetOperationsByCursor, GetCandles, GetDividends, GetBondCoupons |
| `operation_types` | `operationTypes` | GetOperationsByCursor |
| `without_commissions` | `withoutCommissions` | GetOperationsByCursor |
| `without_trades` | `withoutTrades` | GetOperationsByCursor |
| `without_overnights` | `withoutOvernights` | GetOperationsByCursor |
| `candle_source_type` | `candleSourceType` | GetCandles |
| `status` | `status` | GetAccounts |
| `from`, `to`, `cursor`, `limit`, `interval` | без изменений | GetOperationsByCursor, GetCandles |

Имена полей **ответа** в JSON в локальных источниках не показаны (примеров ответа нет) — проверить на живом токене (R-1). До проверки считать, что действует то же правило camelCase, что и в запросах.

**Enum-значения в JSON.** На страницах методов портал передаёт и принимает enum-значения **строками с proto-именами значений**. Примеры дословно:

- GetAccounts: `status` — «String (v1AccountStatus)», «Requirements: [ACCOUNT_STATUS_UNSPECIFIED, ACCOUNT_STATUS_NEW, ACCOUNT_STATUS_OPEN, ACCOUNT_STATUS_CLOSED, ACCOUNT_STATUS_ALL]», «Default: ACCOUNT_STATUS_UNSPECIFIED».
- GetPortfolio: `currency` — «Requirements: [RUB, USD, EUR]», «Default: RUB».
- GetCandles: `interval` — «Requirements: [CANDLE_INTERVAL_UNSPECIFIED, CANDLE_INTERVAL_1_MIN, …, CANDLE_INTERVAL_30_SEC]», «Default: CANDLE_INTERVAL_UNSPECIFIED».
- GetOperationsByCursor: `state` — «String (v1OperationState)», «Requirements: [OPERATION_STATE_UNSPECIFIED, OPERATION_STATE_EXECUTED, OPERATION_STATE_CANCELED, OPERATION_STATE_PROGRESS]».

Как enum-значения приходят в **ответе** (имя строки или число) — в источниках не показано — проверить на живом токене (R-1).

**Типы даты/времени в JSON.** Для полей `google.protobuf.Timestamp` портал указывает `String<date-time>` (примеры: `from`, `to` в GetOperationsByCursor и GetCandles). Конкретный формат строки (RFC 3339 и т.п.) в источниках не описан — проверить на живом токене (R-1).

**Представление `MoneyValue`/`Quotation` в JSON.** В источниках не описано (объект `{currency, units, nano}` или строка) — проверить на живом токене (R-1).

**Какие сервисы/методы доступны по REST.** Списка REST-методов в `restapi.txt` нет. В навигации раздела «API» портала (сохранена в `api_*.txt`) перечислены сервисы: `InstrumentsService`, `MarketDataService`, `OperationsService`, `OrdersService`, `SandboxService`, `StopOrdersService`, `UsersService`, а также `MarketDataStreamService`, `OperationsStreamService`, `OrdersStreamService`, `SignalService`. Доступны ли stream-сервисы по REST — в источниках не описано — проверить на живом токене (R-1). В таблице лимитов (`intro_intro_limits.txt`) у большинства сервисов указан способ интеграции «gRPC REST» (см. 1.3); исключения: «Формирование отчетов в сервисе операций — gRPC» (REST не указан) и «Метод getHistory — REST» (gRPC не указан).

### 1.2. Авторизация и токен

**Передача токена.** По `restapi.txt` и страницам методов портал использует схему **Bearer**: «Security: Bearer API Token»; в Swagger-примере токен передаётся со словом `Bearer` перед значением. Формат заголовка: `Authorization: Bearer <токен>` — само имя заголовка «Authorization» в тексте `restapi.txt` дословно не названо — проверить на живом токене (R-1). Пример значения токена из источника здесь не воспроизводится.

По странице токена (`intro_intro_token.txt`): «В процессе работы с T‑Invest API токен нужно передавать в metadata каждого unary-запроса, а также в запросах на установление всех видов stream-соединений. … Работать без токена нельзя.»

**Виды токенов** (дословно из `intro_intro_token.txt`):

- «Read-only token — токен для получения информации: например, состояние портфеля, расписание торгов различных торговых площадок, текущие котировки, исторические данные. С этим типом токена нельзя выставлять торговые поручения.»
- «Full-access token — токен для работы со всеми методами T‑Invest API. Это основной тип токена для реальной работы с API.»
- «Transfer-access token — это full-access токен, позволяющий осуществлять переводы между счетами. Можно выпустить только с правами на все счета.»
- «Токен с доступом к конкретному счету — токен для получения доступа только к одному конкретному счету пользователя. Уровень прав доступа (readonly, full-access) также можно настроить.»
- «Sandbox token — токен для работы с песочницей. … Если использовать этот токен для обычных методов и стримов, вернется ошибка.»

Также: «Для Инвесткопилки, Счета под ключ и Смарт-счета нельзя выпустить токен с доступом к конкретному счету. Просматривать информацию по таким счетам можно только используя токен с доступом ко всем счетам.»

**Срок жизни** (дословно из `intro_intro_token.txt`):

- «Срок жизни токена — три месяца с даты последнего использования.»
- «Полученный токен необходимо использовать в течении 7 дней с момента выпуска, иначе он будет отозван.»
- «Токен доступен для сохранения только один раз, получить его позже не получится. Вы можете выпускать неограниченное количество токенов.»

**Что происходит при невалидном токене** (дословно):

- «Убедитесь, что ваши обращения выполняются с актуальным токеном. Если вы получили ошибку 40003 — токен неактуальный.» Пример ошибки из источника:
  ```json
  "code": "40003"
  "message": "authentication token is missing or invalid"
  ```
- «Токен может перестать быть актуальным, если: пользователь перестал быть клиентом Т‑Инвестиций; пользователь завершил активные сессии для всех устройств; аккаунт пользователя заблокировали; карту пользователя заблокировали; токен отозвали; запрос с токеном от песочницы выполняется к реальному контуру.»
- На странице GetAccounts среди кодов ответа есть `401 Unauthorized` (см. 1.5).

Связь уровня прав токена с полем `Account.access_level` — описана в proto: «Уровень доступа к текущему счeту (определяется токеном)» (см. 2.1).

### 1.3. Лимиты

Источник: `intro_intro_limits.txt`. Дословные вводные положения:

- «Для всех запросов с одного адреса установлено суммарное ограничение. Мы рекомендуем разрабатывать роботов таким образом, чтобы общее число запросов по всем счетам и токенам в секунду не превышало 50.»
- «Значение лимита конкретного сервиса включает в себя суммарное количество допустимых запросов по всем методам этого сервиса. Лимитная политика распространяется на все аккаунты (cчета) пользователя.»

**Таблица лимитов unary-методов** (скопирована из источника; в исходнике это единая таблица с колонками «Сервисы / Способ интеграции / Лимит unary-запросов в минуту»):

| Сервис/метод | Способ интеграции | Лимит unary-запросов в минуту |
|---|---|---|
| Сервис инструментов | gRPC, REST | 200 |
| Методы Bonds, Shares, Options, Futures, Etfs GetAssets | gRPC, REST | 15 |
| Сервис счетов | gRPC, REST | 100 |
| Сервис операций | gRPC, REST | 200 |
| Формирование отчетов в сервисе операций | gRPC | 5 |
| Сервис котировок | gRPC, REST | 600 |
| Сервис стоп-ордеров | gRPC, REST | 50 |
| Песочницы | gRPC, REST | 200 |
| Сервис ордеров | gRPC, REST | 100 |
| Сервис сигналов | gRPC, REST | 100 |
| Сервис автоследования | gRPC, REST | 100 |
| Метод getHistory | REST | 30 |
| Метод getOrders | gRPC, REST | 200 |
| Метод postOrder | gRPC, REST | 15 в секунду (900 в минуту) |
| Метод cancelOrder | gRPC, REST | 300 |
| Метод replaceOrder | gRPC, REST | 300 |
| Метод postOrderAsync | gRPC, REST | 600 |
| Метод getStopOrders | gRPC, REST | 60 |

Примечание: строка «Методы Bonds, Shares, Options, Futures, Etfs GetAssets» скопирована как в источнике (перенос строки в исходнике); по смыслу это отдельный лимит 15/мин для перечисленных методов. Для методов белого списка это значит: `Shares`, `Bonds`, `Etfs` — 15/мин (не 200/мин как «сервис инструментов» в целом).

**Стрим-соединения** (дословно из `intro_intro_limits.txt`):

- «сервис котировок — 32; сервис ордеров — 16 на каждый тип стрим-соединения; сервис операций — 11 на каждый тип стрим-соединения.»
- «В рамках одного stream-соединения сервиса котировок есть ограничение в 300 одновременных подписок на свечи, стаканы и ленту обезличенных сделок. … Максимальное количество запросов подписки в минуту — 100.»
- «Счетчик количества стрим-соединений обновляется каждые 2 минуты.»
- «Лимита на количество активных заявок нет.»
- «Превышения не будет, если количество запросов с IP-адреса клиента не превышает 1000 в минуту.»

**Ограничения по доставке данных в стримах** (та же страница, значения в миллисекундах): Trades — «Без ограничений», Orderbook — 100, Candles — 100, LastPrice — «Без ограничений», Info — «Без ограничений».

**Свечи: окна запроса и глубина истории** (источник `intro_intro_load_history.txt`, дословно):

- «Дата начала истории по одному и тому же инструменту может отличаться на разных интервалах свечей, а глубина исторических данных может быть разной для разных инструментов — это связано с особенностями получения исторических данных в Т-Инвестициях.»
- «В API для Т-Банк Инвестиций есть ограничение на максимальную длину запрашиваемого интервала — это нужно, чтобы сократить нагрузку на инфраструктуру системы. Ограничение зависит от интервала свечи. Максимальное значение интервала ориентировочное и может отличаться в большую сторону в зависимости от параметров запроса.»

| Интервал свечи | Допустимый период |
|---|---|
| 1 минута | От 1 минуты до 1 дня. Максимальное значение limit — 2400. |
| 2 минуты | От 2 минут до 1 дня. Максимальное значение limit — 1200. |
| 3 минуты | От 3 минут до 1 дня. Максимальное значение limit — 750. |
| 5 минут | От 5 минут до недели. Максимальное значение limit — 2400. |
| 10 минут | От 10 минут до недели. Максимальное значение limit — 1200. |
| 15 минут | От 15 минут до 3 недель. Максимальное значение limit — 2400. |
| 30 минут | От 30 минут до 3 недель. Максимальное значение limit — 1200. |
| 1 час | От 1 часа до 3 месяцев. Максимальное значение limit — 2400. |
| 2 часа | От 2 часов до 3 месяцев. Максимальное значение limit — 2400. |
| 4 часа | От 4 часов до 3 месяцев. Максимальное значение limit — 700. |
| 1 день | От 1 дня до 6 лет. Максимальное значение limit — 2400. |
| 1 неделя | От 1 недели до 5 лет. Максимальное значение limit — 300. |
| 1 месяц | От 1 месяца до 10 лет. Максимальное значение limit — 120. |
| 5 секунд | От 5 секунд до 200 минут. Максимальное значение limit — 2500. |
| 10 секунд | От 10 секунд до 200 минут. Максимальное значение limit — 1250. |
| 30 секунд | От 30 секунд до 20 часов. Максимальное значение limit — 2500. |

- «Свечи секундных интервалов доступны только за последний месяц.»
- «В методах сервиса инструментов для получения информации о дате начала истории добавлены параметры first_1min_candle_date и first_1day_candle_date.»

### 1.4. Деньги и котировки

**MoneyValue** — «Денежная сумма в определенной валюте» (`common.proto`):

| № | Поле | Тип | Описание (комментарий proto) |
|---|---|---|---|
| 1 | currency | string | Строковый ISO-код валюты. |
| 2 | units | int64 | Целая часть суммы, может быть отрицательным числом. |
| 3 | nano | int32 | Дробная часть суммы, может быть отрицательным числом. |

**Quotation** — «Котировка — денежная сумма без указания валюты» (`common.proto`):

| № | Поле | Тип | Описание (комментарий proto) |
|---|---|---|---|
| 1 | units | int64 | Целая часть суммы, может быть отрицательным числом. |
| 2 | nano | int32 | Дробная часть суммы, может быть отрицательным числом. |

Формула значения (`units + nano × 10⁻⁹`) в локальных источниках **не записана словами** — источники дают только комментарии «целая часть» / «дробная часть». Точное значение масштаба дробной части — проверить на живом токене (R-1).

Известные особенности из источников (только дословные утверждения):

- «Все цены в сервисе котировок предоставляются за одну ценную бумагу. Это правило касается методов GetLastPrice и GetCandles, а также подписки на эти данные в рамках stream-соединений сервиса.» (`services_quotes_faq_marketdata.txt`)
- Комментарий proto (многократно): «Цена … за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента.»
- «Цены облигаций и фьючерсов в API для Т-Банк Инвестиций предоставляются в пунктах.» (см. 1.6)
- «В параметрах positions.expectedYield и positions.expectedYieldFifo возвращается значение текущей рассчитанной доходности позиции — это значение в валюте инструмента.» (`services_operations_faq_operations.txt`)

### 1.5. Коды ошибок

Дедицированная страница «Коды ошибок» портала в локальных источниках отсутствует. Найдено в источниках:

**HTTP-коды ответов** — единый список на страницах методов портала (`api_users-service-get-accounts.txt`, `api_operations-service-get-portfolio.txt`, `api_operations-service-get-positions.txt`, `api_operations-service-get-operations-by-cursor.txt`, `api_market-data-service-get-candles.txt`, `api_instruments-service-get-dividends.txt`, `api_instruments-service-get-bond-coupons.txt`):

| Код | Название из источника |
|---|---|
| 200 | A successful response |
| 400 | Bad Request |
| 401 | Unauthorized |
| 403 | Forbidden |
| 404 | Not Found |
| 408 | Request Timeout |
| 415 | Unsupported Media Type |
| 429 | Too Many Requests |
| 500 | Internal Server Error |
| 501 | Not Implemented |
| 503 | Service Unavailable |
| 504 | Gateway Timeout |
| default | An unexpected error response |

**Код 40003** (`intro_intro_token.txt`): «authentication token is missing or invalid» — возвращается, когда токен неактуальный (см. 1.2).

**Структура описания ошибки** (`common.proto`):

| № | Поле | Тип | Описание |
|---|---|---|---|
| 1 | code | string | Код ошибки. |
| 3 | message | string | Описание ошибки. |

**Статусы подписок со значениями ошибок** (`marketdata.proto`, стрим-сервис): `SUBSCRIPTION_STATUS_INSTRUMENT_NOT_FOUND`, `SUBSCRIPTION_STATUS_SUBSCRIPTION_ACTION_IS_INVALID`, `SUBSCRIPTION_STATUS_DEPTH_IS_INVALID`, `SUBSCRIPTION_STATUS_INTERVAL_IS_INVALID`, `SUBSCRIPTION_STATUS_LIMIT_IS_EXCEEDED`, `SUBSCRIPTION_STATUS_INTERNAL_ERROR`, `SUBSCRIPTION_STATUS_TOO_MANY_REQUESTS`, `SUBSCRIPTION_STATUS_SUBSCRIPTION_NOT_FOUND`, `SUBSCRIPTION_STATUS_SOURCE_IS_INVALID` — см. полный enum в proto; для unary-методов белого списка не применяются.

Кроме перечисленного, коды ошибок в локальных источниках не описаны — при необходимости смотреть живую страницу «Коды ошибок» портала (в снапшот не попала).

### 1.6. Частные случаи

**Цены облигаций и фьючерсов в пунктах** (дословно, `services_quotes_faq_marketdata.txt`):

> «Цены облигаций и фьючерсов в API для Т-Банк Инвестиций предоставляются в пунктах. Методика расчета стоимости лота в валюте отличается в зависимости от типа биржевого инструмента.»

Формулы из того же источника (обозначения: price — текущая котировка ценной бумаги; nominal — номинал облигации; min_price_increment — шаг цены; min_price_increment_amount — стоимость шага цены; lot — лотность инструмента):

- Акции: «Формула расчета: price * lot.»
- Облигации: «Пункты цены для котировок облигаций — это проценты номинала облигации. Формула для пересчета пунктов в валюту: price / 100 * nominal.»
- Валюта: «Формула расчета: price * lot / nominal. При торговле валютой учитывайте, что у таких валют, как иена, армянский драм и тенге nominal отличный от 1.»
- Фьючерсы: «Стоимость фьючерсов предоставляется в пунктах. Формула расчета: price / min_price_increment * min_price_increment_amount.»
- Также: «Все цены в сервисе котировок предоставляются за одну ценную бумагу.» и «Если вы получаете данные по стакану или сделкам, объем этих сделок отображается в лотах.»

**Валюта ожидаемой доходности** (дословно, `services_operations_faq_operations.txt`):

> «В параметрах positions.expectedYield и positions.expectedYieldFifo возвращается значение текущей рассчитанной доходности позиции — это значение в валюте инструмента.»

**Фильтрация GetDividends / GetBondCoupons** (комментарии proto + страницы портала, дословно):

- GetDividends: «Начало запрашиваемого периода по UTC. Фильтрация происходит по параметру `record_date` — дата фиксации реестра.» (аналогично для `to`).
- GetBondCoupons: «Начало запрашиваемого периода по UTC. Фильтрация по `coupon_date` — дата выплаты купона.» (аналогично для `to`).

**Индексы и индикативные инструменты:**

- RPC `Indicatives` (`instruments.proto`): комментарий запроса — «Запрос справочника индексов и товаров», ответа — «Справочник индексов и товаров» (см. 3.4).
- Дословно из `services_quotes_faq_marketdata.txt`: «По биржевым индексам, таким как IMOEX, возможно получить последнюю цену, которая рассчитывается и публикуется биржей.» и «Внебиржевые стаканы, например, TRRE, не транслируются в режиме стриминга.»
- Тип `INSTRUMENT_TYPE_INDEX = 9; //Индекс.` присутствует в enum `InstrumentType` (`common.proto`); `AssetType` содержит `ASSET_TYPE_INDEX = 3; //Индекс.`

**Прочее из FAQ операций** (дословно, `services_operations_faq_operations.txt`):

- «В рамках сервиса операций параметр quantity всегда передается в количестве штук инструмента.»
- «Такое может быть у операций внесения денежных средств и подобных — у них нет связанного с операцией биржевого инструмента.» (про пустой FIGI)
- «Метод getOperations возвращает только последнюю тысячу операций.» про старый метод; «Мы рекомендуем использовать getOperationsByCursor.»

### 1.7. Общие типы контрактов (common.proto)

Типы, на которые ссылаются методы разделов 2 и 3.

**enum InstrumentType** — «Тип инструмента»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | INSTRUMENT_TYPE_UNSPECIFIED | — |
| 1 | INSTRUMENT_TYPE_BOND | Облигация. |
| 2 | INSTRUMENT_TYPE_SHARE | Акция. |
| 3 | INSTRUMENT_TYPE_CURRENCY | Валюта. |
| 4 | INSTRUMENT_TYPE_ETF | Exchange-traded fund. Фонд. |
| 5 | INSTRUMENT_TYPE_FUTURES | Фьючерс. |
| 6 | INSTRUMENT_TYPE_SP | Структурная нота. |
| 7 | INSTRUMENT_TYPE_OPTION | Опцион. |
| 8 | INSTRUMENT_TYPE_CLEARING_CERTIFICATE | Clearing certificate. |
| 9 | INSTRUMENT_TYPE_INDEX | Индекс. |
| 10 | INSTRUMENT_TYPE_COMMODITY | Товар. |

**enum InstrumentStatus** — «Статус запрашиваемых инструментов»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | INSTRUMENT_STATUS_UNSPECIFIED | Значение не определено. |
| 1 | INSTRUMENT_STATUS_BASE | По умолчанию — базовый список инструментов, которыми можно торговать через T-Invest API. Сейчас списки доступных бумаг в API и других интерфейсах совпадают — кроме внебиржевых бумаг, но в будущем списки могут различаться. |
| 2 | INSTRUMENT_STATUS_ALL | Список всех инструментов. |

**enum SecurityTradingStatus** — «Режим торгов инструмента»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | SECURITY_TRADING_STATUS_UNSPECIFIED | Торговый статус не определен. |
| 1 | SECURITY_TRADING_STATUS_NOT_AVAILABLE_FOR_TRADING | Недоступен для торгов. |
| 2 | SECURITY_TRADING_STATUS_OPENING_PERIOD | Период открытия торгов. |
| 3 | SECURITY_TRADING_STATUS_CLOSING_PERIOD | Период закрытия торгов. |
| 4 | SECURITY_TRADING_STATUS_BREAK_IN_TRADING | Перерыв в торговле. |
| 5 | SECURITY_TRADING_STATUS_NORMAL_TRADING | Нормальная торговля. |
| 6 | SECURITY_TRADING_STATUS_CLOSING_AUCTION | Аукцион закрытия. |
| 7 | SECURITY_TRADING_STATUS_DARK_POOL_AUCTION | Аукцион крупных пакетов. |
| 8 | SECURITY_TRADING_STATUS_DISCRETE_AUCTION | Дискретный аукцион. |
| 9 | SECURITY_TRADING_STATUS_OPENING_AUCTION_PERIOD | Аукцион открытия. |
| 10 | SECURITY_TRADING_STATUS_TRADING_AT_CLOSING_AUCTION_PRICE | Период торгов по цене аукциона закрытия. |
| 11 | SECURITY_TRADING_STATUS_SESSION_ASSIGNED | Сессия назначена. |
| 12 | SECURITY_TRADING_STATUS_SESSION_CLOSE | Сессия закрыта. |
| 13 | SECURITY_TRADING_STATUS_SESSION_OPEN | Сессия открыта. |
| 14 | SECURITY_TRADING_STATUS_DEALER_NORMAL_TRADING | Доступна торговля в режиме внутренней ликвидности брокера. |
| 15 | SECURITY_TRADING_STATUS_DEALER_BREAK_IN_TRADING | Перерыв торговли в режиме внутренней ликвидности брокера. |
| 16 | SECURITY_TRADING_STATUS_DEALER_NOT_AVAILABLE_FOR_TRADING | Недоступна торговля в режиме внутренней ликвидности брокера. |

**enum RealExchange** — «Реальная площадка исполнения расчетов»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | REAL_EXCHANGE_UNSPECIFIED | Тип не определен. |
| 1 | REAL_EXCHANGE_MOEX | Московская биржа. |
| 2 | REAL_EXCHANGE_RTS | Санкт-Петербургская биржа. |
| 3 | REAL_EXCHANGE_OTC | Внебиржевой инструмент. |
| 4 | REAL_EXCHANGE_DEALER | Инструмент, торгуемый на площадке брокера. |

**message BrandData** — «Информация о бренде» (используется в Share/Bond/Etf/Currency/Instrument):

| № | Поле | Тип | Описание |
|---|---|---|---|
| 1 | logo_name | string | Логотип инструмента. Имя файла для получения логотипа. |
| 2 | logo_base_color | string | Цвет бренда. |
| 3 | text_color | string | Цвет текста для цвета логотипа бренда. |

`google.protobuf.Timestamp` — внешний тип (RFC 3339-подобный момент времени); его JSON-представление на портале обозначено `String<date-time>`, точный формат — проверить на живом токене (R-1).

---

## 2. Методы белого списка — итерация 1

Обозначения: «REQUIRED» — в proto поле помечено `(google.api.field_behavior) = REQUIRED`; «deprecated» — помечено `[deprecated = true]`; «optional» — proto3 field presence (`optional`).

### 2.1. UsersService.GetAccounts

- **Итерация:** 1. **Для чего:** получить список счетов пользователя и выбрать `account_id` для остальных запросов.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.UsersService/GetAccounts` — путь и заголовки взяты со страницы портала (`api_users-service-get-accounts.txt`); авторизация «Bearer API Token».

**Запрос** (`GetAccountsRequest`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | status *(optional)* | AccountStatus | Статус счета. |

На странице портала поле показано как `status`, String (v1AccountStatus), Default: ACCOUNT_STATUS_UNSPECIFIED, Requirements: полный список значений enum (см. ниже).

**Ответ** (`GetAccountsResponse`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | accounts | repeated Account | Массив счетов клиента. |

**Типы и enum:**

`Account` — «Информация о счeте»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | id | string | Идентификатор счeта. |
| 2 | type | AccountType | Тип счeта. |
| 3 | name | string | Название счeта. |
| 4 | status | AccountStatus | Статус счeта. |
| 5 | opened_date | google.protobuf.Timestamp | Дата открытия счeта в часовом поясе UTC. |
| 6 | closed_date | google.protobuf.Timestamp | Дата закрытия счeта в часовом поясе UTC. |
| 7 | access_level | AccessLevel | Уровень доступа к текущему счeту (определяется токеном). |

`enum AccountType` — «Тип счeта»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | ACCOUNT_TYPE_UNSPECIFIED | Тип аккаунта не определeн. |
| 1 | ACCOUNT_TYPE_TINKOFF | Брокерский счeт Т-Инвестиций. |
| 2 | ACCOUNT_TYPE_TINKOFF_IIS | ИИС. |
| 3 | ACCOUNT_TYPE_INVEST_BOX | Инвесткопилка. |
| 4 | ACCOUNT_TYPE_INVEST_FUND | Фонд денежного рынка. |
| 5 | ACCOUNT_TYPE_DEBIT | Дебетовый карточный счeт. |
| 6 | ACCOUNT_TYPE_SAVING | Накопительный счeт. |

`enum AccountStatus` — «Статус счeта»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | ACCOUNT_STATUS_UNSPECIFIED | Статус счeта не определeн. |
| 1 | ACCOUNT_STATUS_NEW | Новый, в процессе открытия. |
| 2 | ACCOUNT_STATUS_OPEN | Открытый и активный счeт. |
| 3 | ACCOUNT_STATUS_CLOSED | Закрытый счeт. |
| 4 | ACCOUNT_STATUS_ALL | Все счета. |

`enum AccessLevel` — «Уровень доступа к счeту»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | ACCOUNT_ACCESS_LEVEL_UNSPECIFIED | Уровень доступа не определeн. |
| 1 | ACCOUNT_ACCESS_LEVEL_FULL_ACCESS | Полный доступ к счeту. |
| 2 | ACCOUNT_ACCESS_LEVEL_READ_ONLY | Доступ с уровнем прав «только чтение». |
| 3 | ACCOUNT_ACCESS_LEVEL_NO_ACCESS | Доступа нет. |

- **Примечания** (`services_accounts_faq_users.txt`): «Обычно новый счет становится доступен для работы через API для Т-Банк Инвестиций в течение часа после открытия. В редких случаях эта задержка может составлять до двух часов.» Лимит: «Сервис счетов — 100/мин» (см. 1.3).

### 2.2. OperationsService.GetPortfolio

- **Итерация:** 1. **Для чего:** агрегаты портфеля по счету (стоимости по классам активов, доходность, список позиций).
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.OperationsService/GetPortfolio` — путь и заголовки взяты со страницы портала (`api_operations-service-get-portfolio.txt`).

**Запрос** (`PortfolioRequest`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | account_id *(REQUIRED)* | string | Идентификатор счета пользователя. |
| 2 | currency *(optional)* | CurrencyRequest (вложенный enum) | Валюта, в которой нужно рассчитать портфель. |

`enum PortfolioRequest.CurrencyRequest` (вложен в запрос):

| № | Значение | Комментарий |
|---|---|---|
| 0 | RUB | Рубли |
| 1 | USD | Доллары |
| 2 | EUR | Евро |

На странице портала: `currency` — Requirements: [RUB, USD, EUR], Default: RUB.

**Ответ** (`PortfolioResponse` — «Текущий портфель по счету»):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | total_amount_shares | MoneyValue | Общая стоимость акций в портфеле. |
| 2 | total_amount_bonds | MoneyValue | Общая стоимость облигаций в портфеле. |
| 3 | total_amount_etf | MoneyValue | Общая стоимость фондов в портфеле. |
| 4 | total_amount_currencies | MoneyValue | Общая стоимость валют в портфеле. |
| 5 | total_amount_futures | MoneyValue | Общая стоимость фьючерсов в портфеле. |
| 6 | expected_yield | Quotation | Текущая относительная доходность портфеля в %. |
| 7 | positions | repeated PortfolioPosition | Список позиций портфеля. |
| 8 | account_id | string | Идентификатор счета пользователя. |
| 9 | total_amount_options | MoneyValue | Общая стоимость опционов в портфеле. |
| 10 | total_amount_sp | MoneyValue | Общая стоимость структурных нот в портфеле. |
| 11 | total_amount_portfolio | MoneyValue | Общая стоимость портфеля. |
| 12 | virtual_positions | repeated VirtualPortfolioPosition | Массив виртуальных позиций портфеля. |
| 15 | daily_yield | MoneyValue | Рассчитанная доходность портфеля за день в рублях. |
| 16 | daily_yield_relative | Quotation | Относительная доходность в день в %. |

(Номера 13–14 в proto отсутствуют — скопировано как в источнике.)

**Типы и enum:**

`PortfolioPosition` — «Позиции портфеля»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор инструмента. |
| 2 | instrument_type | string | Тип инструмента. |
| 3 | quantity | Quotation | Количество инструмента в портфеле в штуках. |
| 4 | average_position_price | MoneyValue | Средневзвешенная цена позиции. Для пересчета возможна задержка до одной секунды. |
| 5 | expected_yield | Quotation | Текущая рассчитанная доходность позиции. |
| 6 | current_nkd | MoneyValue | Текущий НКД. |
| 7 | average_position_price_pt *(deprecated)* | Quotation | Deprecated Средняя цена позиции в пунктах (для фьючерсов). Для пересчета возможна задержка до одной секунды. |
| 8 | current_price | MoneyValue | Текущая цена за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента. |
| 9 | average_position_price_fifo | MoneyValue | Средняя цена позиции по методу FIFO. Для пересчета возможна задержка до одной секунды. |
| 10 | quantity_lots *(deprecated)* | Quotation | Deprecated Количество лотов в портфеле. |
| 21 | blocked | bool | Заблокировано на бирже. |
| 22 | blocked_lots | Quotation | Количество бумаг, заблокированных выставленными заявками. |
| 24 | position_uid | string | Уникальный идентификатор позиции. |
| 25 | instrument_uid | string | Уникальный идентификатор инструмента. |
| 26 | var_margin | MoneyValue | Вариационная маржа. |
| 27 | expected_yield_fifo | Quotation | Текущая рассчитанная доходность позиции. |
| 31 | daily_yield | MoneyValue | Рассчитанная доходность портфеля за день. |
| 32 | ticker | string | Тикер инструмента. |
| 33 | class_code | string | Класс-код (секция торгов). |

`VirtualPortfolioPosition`:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | position_uid | string | Уникальный идентификатор позиции. |
| 2 | instrument_uid | string | Уникальный идентификатор инструмента. |
| 3 | figi | string | FIGI-идентификатор инструмента. |
| 4 | instrument_type | string | Тип инструмента. |
| 5 | quantity | Quotation | Количество инструмента в портфеле в штуках. |
| 6 | average_position_price | MoneyValue | Средневзвешенная цена позиции. Для пересчета возможна задержка до одной секунды. |
| 7 | expected_yield | Quotation | Текущая рассчитанная доходность позиции. |
| 8 | expected_yield_fifo | Quotation | Текущая рассчитанная доходность позиции. |
| 9 | expire_date | google.protobuf.Timestamp | Дата, до которой нужно продать виртуальные бумаги. После этой даты виртуальная позиция «сгораетт». |
| 10 | current_price | MoneyValue | Текущая цена за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента. |
| 11 | average_position_price_fifo | MoneyValue | Средняя цена позиции по методу FIFO. Для пересчета возможна задержка до одной секунды. |
| 31 | daily_yield | MoneyValue | Рассчитанная доходность портфеля за день. |
| 32 | ticker | string | Тикер инструмента. |
| 33 | class_code | string | Класс-код (секция торгов). |

MoneyValue/Quotation — см. 1.4.

- **Примечания** (`services_operations_faq_operations.txt`, дословно): «В параметрах positions.expectedYield и positions.expectedYieldFifo возвращается значение текущей рассчитанной доходности позиции — это значение в валюте инструмента.»; «positions.blocked_lots — количество заблокированных бумаг на счете. Используется при выставлении лимитных заявок. positions.blocked — булевый параметр. Отображает, заблокирован ли инструмент депозитарием.»; «В методах getPortfolio и getPositions есть специальные булевы параметры exchange_blocked и blocked. Они принимают значение true, если инструмент заблокирован депозитарием.»; FAQ упоминает параметр `var_margin_settled` метода getPortfolio — в локальном proto `PortfolioPosition` такого поля нет (есть только `var_margin = 26`); расхождение источников — проверить на живом токене (R-1). Лимит: «Сервис операций — 200/мин» (см. 1.3).

### 2.3. OperationsService.GetPositions

- **Итерация:** 1. **Для чего:** валютные и ценно-бумажные позиции, фьючерсы и опционы счета.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.OperationsService/GetPositions` — путь и заголовки взяты со страницы портала (`api_operations-service-get-positions.txt`).

**Запрос** (`PositionsRequest`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | account_id *(REQUIRED)* | string | Идентификатор счета пользователя. |

**Ответ** (`PositionsResponse` — «Список позиций по счету»):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | money | repeated MoneyValue | Массив валютных позиций портфеля. |
| 2 | blocked | repeated MoneyValue | Массив заблокированных валютных позиций портфеля. |
| 3 | securities | repeated PositionsSecurities | Список ценно-бумажных позиций портфеля. |
| 4 | limits_loading_in_progress | bool | Признак идущей выгрузки лимитов в данный момент. |
| 5 | futures | repeated PositionsFutures | Список фьючерсов портфеля. |
| 6 | options | repeated PositionsOptions | Список опционов портфеля. |
| 15 | account_id | string | Идентификатор счёта пользователя. |

**Типы и enum:**

`PositionsSecurities` — «Баланс позиции ценной бумаги»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор бумаги. |
| 2 | blocked | int64 | Количество бумаг, заблокированных выставленными заявками. |
| 3 | balance | int64 | Текущий незаблокированный баланс. |
| 4 | position_uid | string | Уникальный идентификатор позиции. |
| 5 | instrument_uid | string | Уникальный идентификатор инструмента. |
| 6 | ticker | string | Тикер инструмента. |
| 7 | class_code | string | Класс-код (секция торгов). |
| 11 | exchange_blocked | bool | Заблокировано на бирже. |
| 16 | instrument_type | string | Тип инструмента. |

`PositionsFutures` — «Баланс фьючерса»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор фьючерса. |
| 2 | blocked | int64 | Количество бумаг, заблокированных выставленными заявками. |
| 3 | balance | int64 | Текущий незаблокированный баланс. |
| 4 | position_uid | string | Уникальный идентификатор позиции. |
| 5 | instrument_uid | string | Уникальный идентификатор  инструмента. |
| 6 | ticker | string | Тикер инструмента. |
| 7 | class_code | string | Класс-код (секция торгов). |

`PositionsOptions` — «Баланс опциона»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | position_uid | string | Уникальный идентификатор позиции опциона. |
| 2 | instrument_uid | string | Уникальный идентификатор  инструмента. |
| 3 | ticker | string | Тикер инструмента. |
| 4 | class_code | string | Класс-код (секция торгов). |
| 11 | blocked | int64 | Количество бумаг, заблокированных выставленными заявками. |
| 21 | balance | int64 | Текущий незаблокированный баланс. |

- **Примечания** (`services_operations_faq_operations.txt`): про `exchange_blocked`/`blocked` — см. примечания 2.2; «Подпишитесь на PortfolioStream. В стриме не отображаются бумаги, заблокированные биржей. Используйте методы GetPortfolio и GetPossitions. Через них также можно получить бумаги, заблокированные биржей.» Лимит: «Сервис операций — 200/мин».

### 2.4. InstrumentsService.Shares

- **Итерация:** 1. **Для чего:** полный справочник акций для каталога инструментов БД.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/Shares` — по схеме портала; путь сверить на портале (отдельной сохранённой страницы метода в источниках нет).

**Запрос** (`InstrumentsRequest`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | instrument_status *(optional)* | InstrumentStatus | Статус запрашиваемых инструментов. [Возможные значения](#17-общие-типы-контрактов-commonproto). |
| 2 | instrument_exchange *(optional)* | InstrumentExchangeType | Тип площадки торговли. |

**Ответ** (`SharesResponse`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | instruments | repeated Share | Массив акций. |

**Типы и enum:**

`Share` — «Объект передачи информации об акции» (полный список, порядок и нумерация proto):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор инструмента. |
| 2 | ticker | string | Тикер инструмента. |
| 3 | class_code | string | Класс-код (секция торгов). |
| 4 | isin | string | ISIN-идентификатор инструмента. |
| 5 | lot | int32 | Лотность инструмента. Возможно совершение операций только на количества ценной бумаги, кратные параметру `lot`. |
| 6 | currency | string | Валюта расчетов. |
| 7 | klong *(deprecated)* | Quotation | Коэффициент ставки риска длинной позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 8 | kshort *(deprecated)* | Quotation | Коэффициент ставки риска короткой позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 9 | dlong | Quotation | Ставка риска начальной маржи для КСУР лонг. |
| 10 | dshort | Quotation | Ставка риска начальной маржи для КСУР шорт. |
| 11 | dlong_min | Quotation | Ставка риска начальной маржи для КПУР лонг. |
| 12 | dshort_min | Quotation | Ставка риска начальной маржи для КПУР шорт. |
| 13 | short_enabled_flag | bool | Признак доступности для операций в шорт. |
| 15 | name | string | Название инструмента. |
| 16 | exchange | string | Tорговая площадка (секция биржи). |
| 17 | ipo_date | google.protobuf.Timestamp | Дата IPO акции по UTC. |
| 18 | issue_size | int64 | Размер выпуска. |
| 19 | country_of_risk | string | Код страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 20 | country_of_risk_name | string | Наименование страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 21 | sector | string | Сектор экономики. |
| 22 | issue_size_plan | int64 | Плановый размер выпуска. |
| 23 | nominal | MoneyValue | Номинал. |
| 25 | trading_status | SecurityTradingStatus | Текущий режим торгов инструмента. |
| 26 | otc_flag | bool | Флаг, используемый ранее для определения внебиржевых инструментов. На данный момент не используется для торгуемых через API инструментов. Может использоваться как фильтр для операций, совершавшихся некоторое время назад на ОТС площадке. |
| 27 | buy_available_flag | bool | Признак доступности для покупки. |
| 28 | sell_available_flag | bool | Признак доступности для продажи. |
| 29 | div_yield_flag | bool | Признак наличия дивидендной доходности. |
| 30 | share_type | ShareType | Тип акции. Возможные значения — `ShareType`. |
| 31 | min_price_increment | Quotation | Шаг цены. |
| 32 | api_trade_available_flag | bool | Возможность торговать инструментом через API. |
| 33 | uid | string | Уникальный идентификатор инструмента. |
| 34 | real_exchange | RealExchange | Реальная площадка исполнения расчетов (биржа). |
| 35 | position_uid | string | Уникальный идентификатор позиции инструмента. |
| 36 | asset_uid | string | Уникальный идентификатор актива. |
| 37 | instrument_exchange | InstrumentExchangeType | Тип площадки торговли. |
| 38 | required_tests | repeated string | Тесты, которые необходимо пройти клиенту, чтобы совершать сделки по инструменту. |
| 46 | for_iis_flag | bool | Признак доступности для ИИС. |
| 47 | for_qual_investor_flag | bool | Флаг, отображающий доступность торговли инструментом только для квалифицированных инвесторов. |
| 48 | weekend_flag | bool | Флаг, отображающий доступность торговли инструментом по выходным. |
| 49 | blocked_tca_flag | bool | Флаг заблокированного ТКС. |
| 50 | liquidity_flag | bool | Флаг достаточной ликвидности. |
| 56 | first_1min_candle_date | google.protobuf.Timestamp | Дата первой минутной свечи. |
| 57 | first_1day_candle_date | google.protobuf.Timestamp | Дата первой дневной свечи. |
| 60 | brand | BrandData | Информация о бренде. |
| 90 | dlong_client | Quotation | Ставка риска в лонг с учетом текущего уровня риска портфеля клиента. |
| 91 | dshort_client | Quotation | Ставка риска в шорт с учетом текущего уровня риска портфеля клиента. |

`enum ShareType` — «Тип акций»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | SHARE_TYPE_UNSPECIFIED | Значение не определено. |
| 1 | SHARE_TYPE_COMMON | Обыкновенная. |
| 2 | SHARE_TYPE_PREFERRED | Привилегированная. |
| 3 | SHARE_TYPE_ADR | Американские депозитарные расписки. |
| 4 | SHARE_TYPE_GDR | Глобальные депозитарные расписки. |
| 5 | SHARE_TYPE_MLP | Товарищество с ограниченной ответственностью. |
| 6 | SHARE_TYPE_NY_REG_SHRS | Акции из реестра Нью-Йорка. |
| 7 | SHARE_TYPE_CLOSED_END_FUND | Закрытый инвестиционный фонд. |
| 8 | SHARE_TYPE_REIT | Траст недвижимости. |

InstrumentStatus — 1.7; InstrumentExchangeType — ниже (2.5); SecurityTradingStatus, RealExchange, BrandData — 1.7; MoneyValue/Quotation — 1.4.

- **Примечания:** лимит для Shares — 15/мин (строка «Методы Bonds, Shares, Options, Futures, Etfs GetAssets», см. 1.3). Навигация портала: «Shares — список акций».

### 2.5. InstrumentsService.Bonds

- **Итерация:** 1. **Для чего:** полный справочник облигаций для каталога инструментов БД.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/Bonds` — по схеме портала; путь сверить на портале.

**Запрос:** `InstrumentsRequest` — та же таблица, что в 2.4.
**Ответ** (`BondsResponse`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | instruments | repeated Bond | Массив облигаций. |

**Типы и enum:**

`Bond` — «Объект передачи информации об облигации» (полный список):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор инструмента. |
| 2 | ticker | string | Тикер инструмента. |
| 3 | class_code | string | Класс-код (секция торгов). |
| 4 | isin | string | ISIN-идентификатор инструмента. |
| 5 | lot | int32 | Лотность инструмента. Возможно совершение операций только на количества ценной бумаги, кратные параметру `lot`. |
| 6 | currency | string | Валюта расчетов. |
| 7 | klong *(deprecated)* | Quotation | Коэффициент ставки риска длинной позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 8 | kshort *(deprecated)* | Quotation | Коэффициент ставки риска короткой позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 9 | dlong | Quotation | Ставка риска начальной маржи для КСУР лонг. |
| 10 | dshort | Quotation | Ставка риска начальной маржи для КСУР шорт. |
| 11 | dlong_min | Quotation | Ставка риска начальной маржи для КПУР лонг. |
| 12 | dshort_min | Quotation | Ставка риска начальной маржи для КПУР шорт. |
| 13 | short_enabled_flag | bool | Признак доступности для операций в шорт. |
| 15 | name | string | Название инструмента. |
| 16 | exchange | string | Tорговая площадка (секция биржи). |
| 17 | coupon_quantity_per_year | int32 | Количество выплат по купонам в год. |
| 18 | maturity_date | google.protobuf.Timestamp | Дата погашения облигации по UTC. |
| 19 | nominal | MoneyValue | Номинал облигации. |
| 20 | initial_nominal | MoneyValue | Первоначальный номинал облигации. |
| 21 | state_reg_date | google.protobuf.Timestamp | Дата выпуска облигации по UTC. |
| 22 | placement_date | google.protobuf.Timestamp | Дата размещения по UTC. |
| 23 | placement_price | MoneyValue | Цена размещения. |
| 24 | aci_value | MoneyValue | Значение НКД (накопленного купонного дохода) на дату. |
| 25 | country_of_risk | string | Код страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 26 | country_of_risk_name | string | Наименование страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 27 | sector | string | Сектор экономики. |
| 28 | issue_kind | string | Форма выпуска. Возможные значения: **documentary** — документарная; **non_documentary** — бездокументарная. |
| 29 | issue_size | int64 | Размер выпуска. |
| 30 | issue_size_plan | int64 | Плановый размер выпуска. |
| 31 | trading_status | SecurityTradingStatus | Текущий режим торгов инструмента. |
| 32 | otc_flag | bool | Флаг, используемый ранее для определения внебиржевых инструментов. На данный момент не используется для торгуемых через API инструментов. Может использоваться как фильтр для операций, совершавшихся некоторое время назад на ОТС площадке. |
| 33 | buy_available_flag | bool | Признак доступности для покупки. |
| 34 | sell_available_flag | bool | Признак доступности для продажи. |
| 35 | floating_coupon_flag | bool | Признак облигации с плавающим купоном. |
| 36 | perpetual_flag | bool | Признак бессрочной облигации. |
| 37 | amortization_flag | bool | Признак облигации с амортизацией долга. |
| 38 | min_price_increment | Quotation | Шаг цены. |
| 39 | api_trade_available_flag | bool | Параметр указывает на возможность торговать инструментом через API. |
| 40 | uid | string | Уникальный идентификатор инструмента. |
| 41 | real_exchange | RealExchange | Реальная площадка исполнения расчетов. (биржа) |
| 42 | position_uid | string | Уникальный идентификатор позиции инструмента. |
| 43 | asset_uid | string | Уникальный идентификатор актива. |
| 44 | required_tests | repeated string | Тесты, которые необходимо пройти клиенту, чтобы совершать сделки по инструменту. |
| 51 | for_iis_flag | bool | Признак доступности для ИИС. |
| 52 | for_qual_investor_flag | bool | Флаг, отображающий доступность торговли инструментом только для квалифицированных инвесторов. |
| 53 | weekend_flag | bool | Флаг, отображающий доступность торговли инструментом по выходным. |
| 54 | blocked_tca_flag | bool | Флаг заблокированного ТКС. |
| 55 | subordinated_flag | bool | Признак субординированной облигации. |
| 56 | liquidity_flag | bool | Флаг достаточной ликвидности. |
| 61 | first_1min_candle_date | google.protobuf.Timestamp | Дата первой минутной свечи. |
| 62 | first_1day_candle_date | google.protobuf.Timestamp | Дата первой дневной свечи. |
| 63 | risk_level | RiskLevel | Уровень риска. |
| 64 | brand | BrandData | Информация о бренде. |
| 65 | bond_type | BondType | Тип облигации. |
| 69 | call_date | google.protobuf.Timestamp | Дата погашения облигации. |
| 90 | dlong_client | Quotation | Ставка риска в лонг с учетом текущего уровня риска портфеля клиента. |
| 91 | dshort_client | Quotation | Ставка риска в шорт с учетом текущего уровня риска портфеля клиента. |

`enum BondType`:

| № | Значение | Комментарий |
|---|---|---|
| 0 | BOND_TYPE_UNSPECIFIED | Тип облигации не определен. |
| 1 | BOND_TYPE_REPLACED | Замещающая облигация. |

`enum RiskLevel` — «Уровень риска облигации»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | RISK_LEVEL_UNSPECIFIED | Не указан. |
| 1 | RISK_LEVEL_LOW | Низкий уровень риска. |
| 2 | RISK_LEVEL_MODERATE | Средний уровень риска. |
| 3 | RISK_LEVEL_HIGH | Высокий уровень риска. |

- **Примечания:** лимит 15/мин (см. 2.4). Навигация портала: «Bonds — список облигаций». Цены облигаций — в пунктах (см. 1.6).

### 2.6. InstrumentsService.Etfs

- **Итерация:** 1. **Для чего:** полный справочник фондов для каталога инструментов БД.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/Etfs` — по схеме портала; путь сверить на портале.

**Запрос:** `InstrumentsRequest` — см. 2.4.
**Ответ** (`EtfsResponse`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | instruments | repeated Etf | Массив фондов. |

**Типы и enum:**

`Etf` — «Объект передачи информации об инвестиционном фонде» (полный список):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор инструмента. |
| 2 | ticker | string | Тикер инструмента. |
| 3 | class_code | string | Класс-код (секция торгов). |
| 4 | isin | string | ISIN-идентификатор инструмента. |
| 5 | lot | int32 | Лотность инструмента. Возможно совершение операций только на количества ценной бумаги, кратные параметру `lot`. |
| 6 | currency | string | Валюта расчетов. |
| 7 | klong *(deprecated)* | Quotation | Коэффициент ставки риска длинной позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 8 | kshort *(deprecated)* | Quotation | Коэффициент ставки риска короткой позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 9 | dlong | Quotation | Ставка риска начальной маржи для КСУР лонг. |
| 10 | dshort | Quotation | Ставка риска начальной маржи для КСУР шорт. |
| 11 | dlong_min | Quotation | Ставка риска начальной маржи для КПУР лонг. |
| 12 | dshort_min | Quotation | Ставка риска начальной маржи для КПУР шорт. |
| 13 | short_enabled_flag | bool | Признак доступности для операций в шорт. |
| 15 | name | string | Название инструмента. |
| 16 | exchange | string | Tорговая площадка (секция биржи). |
| 17 | fixed_commission | Quotation | Размер фиксированной комиссии фонда. |
| 18 | focus_type | string | Возможные значения: **equity** — акции; **fixed_income** — облигации; **mixed_allocation** — смешанный; **money_market** — денежный рынок; **real_estate** — недвижимость; **commodity** — товары; **specialty** — специальный; **private_equity** — private equity; **alternative_investment** — альтернативные инвестиции. |
| 19 | released_date | google.protobuf.Timestamp | Дата выпуска по UTC. |
| 20 | num_shares | Quotation | Количество паев фонда в обращении. |
| 21 | country_of_risk | string | Код страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 22 | country_of_risk_name | string | Наименование страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 23 | sector | string | Сектор экономики. |
| 24 | rebalancing_freq | string | Частота ребалансировки. |
| 25 | trading_status | SecurityTradingStatus | Текущий режим торгов инструмента. |
| 26 | otc_flag | bool | Флаг, используемый ранее для определения внебиржевых инструментов. На данный момент не используется для торгуемых через API инструментов. Может использоваться как фильтр для операций, совершавшихся некоторое время назад на ОТС площадке. |
| 27 | buy_available_flag | bool | Признак доступности для покупки. |
| 28 | sell_available_flag | bool | Признак доступности для продажи. |
| 29 | min_price_increment | Quotation | Шаг цены. |
| 30 | api_trade_available_flag | bool | Параметр указывает на возможность торговать инструментом через API. |
| 31 | uid | string | Уникальный идентификатор инструмента. |
| 32 | real_exchange | RealExchange | Реальная площадка исполнения расчетов (биржа). |
| 33 | position_uid | string | Уникальный идентификатор позиции инструмента. |
| 34 | asset_uid | string | Уникальный идентификатор актива. |
| 35 | instrument_exchange | InstrumentExchangeType | Тип площадки торговли. |
| 36 | required_tests | repeated string | Тесты, которые необходимо пройти клиенту, чтобы совершать сделки по инструменту. |
| 41 | for_iis_flag | bool | Признак доступности для ИИС. |
| 42 | for_qual_investor_flag | bool | Флаг, отображающий доступность торговли инструментом только для квалифицированных инвесторов. |
| 43 | weekend_flag | bool | ФлагФлаг, отображающий доступность торговли инструментом по выходным. |
| 44 | blocked_tca_flag | bool | Флаг заблокированного ТКС. |
| 45 | liquidity_flag | bool | Флаг достаточной ликвидности. |
| 56 | first_1min_candle_date | google.protobuf.Timestamp | Дата первой минутной свечи. |
| 57 | first_1day_candle_date | google.protobuf.Timestamp | Дата первой дневной свечи. |
| 60 | brand | BrandData | Информация о бренде. |
| 90 | dlong_client | Quotation | Ставка риска в лонг с учетом текущего уровня риска портфеля клиента. |
| 91 | dshort_client | Quotation | Ставка риска в шорт с учетом текущего уровня риска портфеля клиента. |

(Комментарий поля 43 в источнике содержит опечатку «ФлагФлаг» — скопировано дословно.)

- **Примечания:** лимит 15/мин. Навигация портала: «Etfs — список инвестиционных фондов».

### 2.7. InstrumentsService.Currencies

- **Итерация:** 1. **Для чего:** полный справочник валют для каталога инструментов БД.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/Currencies` — по схеме портала; путь сверить на портале.

**Запрос:** `InstrumentsRequest` — см. 2.4.
**Ответ** (`CurrenciesResponse`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | instruments | repeated Currency | Массив валют. |

**Типы и enum:**

`Currency` — «Объект передачи информации о валюте» (полный список):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор инструмента. |
| 2 | ticker | string | Тикер инструмента. |
| 3 | class_code | string | Класс-код (секция торгов). |
| 4 | isin | string | ISIN-идентификатор инструмента. |
| 5 | lot | int32 | Лотность инструмента. Возможно совершение операций только на количества ценной бумаги, кратные параметру `lot`. |
| 6 | currency | string | Валюта расчетов. |
| 7 | klong *(deprecated)* | Quotation | Коэффициент ставки риска длинной позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 8 | kshort *(deprecated)* | Quotation | Коэффициент ставки риска короткой позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 9 | dlong | Quotation | Ставка риска начальной маржи для КСУР лонг. |
| 10 | dshort | Quotation | Ставка риска начальной маржи для КСУР шорт. |
| 11 | dlong_min | Quotation | Ставка риска начальной маржи для КПУР лонг. |
| 12 | dshort_min | Quotation | Ставка риска начальной маржи для КПУР шорт. |
| 13 | short_enabled_flag | bool | Признак доступности для операций в шорт. |
| 15 | name | string | Название инструмента. |
| 16 | exchange | string | Tорговая площадка (секция биржи). |
| 17 | nominal | MoneyValue | Номинал. |
| 18 | country_of_risk | string | Код страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 19 | country_of_risk_name | string | Наименование страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 20 | trading_status | SecurityTradingStatus | Текущий режим торгов инструмента. |
| 21 | otc_flag | bool | Флаг, используемый ранее для определения внебиржевых инструментов. На данный момент не используется для торгуемых через API инструментов. Может использоваться как фильтр для операций, совершавшихся некоторое время назад на ОТС площадке. |
| 22 | buy_available_flag | bool | Признак доступности для покупки. |
| 23 | sell_available_flag | bool | Признак доступности для продажи. |
| 24 | iso_currency_name | string | Строковый ISO-код валюты. |
| 25 | min_price_increment | Quotation | Шаг цены. |
| 26 | api_trade_available_flag | bool | Параметр указывает на возможность торговать инструментом через API. |
| 27 | uid | string | Уникальный идентификатор инструмента. |
| 28 | real_exchange | RealExchange | Реальная площадка исполнения расчетов (биржа). |
| 29 | position_uid | string | Уникальный идентификатор позиции инструмента. |
| 30 | required_tests | repeated string | Тесты, которые необходимо пройти клиенту, чтобы совершать сделки по инструменту. |
| 41 | for_iis_flag | bool | Признак доступности для ИИС. |
| 52 | for_qual_investor_flag | bool | Флаг, отображающий доступность торговли инструментом только для квалифицированных инвесторов. |
| 53 | weekend_flag | bool | Флаг, отображающий доступность торговли инструментом по выходным. |
| 54 | blocked_tca_flag | bool | Флаг заблокированного ТКС. |
| 56 | first_1min_candle_date | google.protobuf.Timestamp | Дата первой минутной свечи. |
| 57 | first_1day_candle_date | google.protobuf.Timestamp | Дата первой дневной свечи. |
| 60 | brand | BrandData | Информация о бренде. |
| 90 | dlong_client | Quotation | Ставка риска в лонг с учетом текущего уровня риска портфеля клиента. |
| 91 | dshort_client | Quotation | Ставка риска в шорт с учетом текущего уровня риска портфеля клиента. |

`enum InstrumentExchangeType` — «Площадка торговли» (общий для Bonds/Shares/Etfs/Currencies/GetInstrumentBy):

| № | Значение | Комментарий |
|---|---|---|
| 0 | INSTRUMENT_EXCHANGE_UNSPECIFIED | Площадка торговли не определена. |
| 1 | INSTRUMENT_EXCHANGE_DEALER | Бумага, торгуемая у дилера. |

- **Примечания** (`services_quotes_faq_marketdata.txt`): «Получить список доступных валют можно через метод getInstruments/currencies. Обратите внимание: лотность валют ограничена лотностью, которую предоставляет биржа. Например, операции с евро и долларами возможны только на количества, кратные 1000.» Лимит: «Сервис инструментов — 200/мин» (строка 15/мин в таблице лимитов относится к «Методы Bonds, Shares, Options, Futures, Etfs GetAssets», Currencies в ней не названы).

### 2.8. InstrumentsService.GetInstrumentBy

- **Итерация:** 1. **Для чего:** основная информация об одном инструменте по любому идентификатору (figi / ticker / uid / position_uid).
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/GetInstrumentBy` — по схеме портала; путь сверить на портале.

**Запрос** (`InstrumentRequest` — общий для By-методов сервиса инструментов):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | id_type *(REQUIRED)* | InstrumentIdType | Тип идентификатора инструмента. Возможные значения — `figi`, `ticker`. Подробнее об идентификации инструментов. |
| 2 | class_code *(optional)* | string | Идентификатор `class_code`. Обязательный, если `id_type = ticker`. |
| 3 | id *(REQUIRED)* | string | Идентификатор запрашиваемого инструмента. |

**Ответ** (`InstrumentResponse`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | instrument | Instrument | Основная информация об инструменте. |

**Типы и enum:**

`enum InstrumentIdType` — «Тип идентификатора инструмента»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | INSTRUMENT_ID_UNSPECIFIED | Значение не определено. |
| 1 | INSTRUMENT_ID_TYPE_FIGI | FIGI. |
| 2 | INSTRUMENT_ID_TYPE_TICKER | Ticker. |
| 3 | INSTRUMENT_ID_TYPE_UID | Уникальный идентификатор. |
| 4 | INSTRUMENT_ID_TYPE_POSITION_UID | Идентификатор позиции. |

`Instrument` — «Объект передачи основной информации об инструменте» (полный список):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI-идентификатор инструмента. |
| 2 | ticker | string | Тикер инструмента. |
| 3 | class_code | string | Класс-код инструмента. |
| 4 | isin | string | ISIN-идентификатор инструмента. |
| 5 | lot | int32 | Лотность инструмента. Возможно совершение операций только на количества ценной бумаги, кратные параметру `lot`. |
| 6 | currency | string | Валюта расчетов. |
| 7 | klong *(deprecated)* | Quotation | Коэффициент ставки риска длинной позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 8 | kshort *(deprecated)* | Quotation | Коэффициент ставки риска короткой позиции по клиенту. 2 – клиент со стандартным уровнем риска (КСУР); 1 – клиент с повышенным уровнем риска (КПУР). |
| 9 | dlong | Quotation | Ставка риска начальной маржи для КСУР лонг. |
| 10 | dshort | Quotation | Ставка риска начальной маржи для КСУР шорт. |
| 11 | dlong_min | Quotation | Ставка риска начальной маржи для КПУР лонг. |
| 12 | dshort_min | Quotation | Ставка риска начальной маржи для КПУР шорт. |
| 13 | short_enabled_flag | bool | Признак доступности для операций в шорт. |
| 14 | name | string | Название инструмента. |
| 15 | exchange | string | Tорговая площадка (секция биржи). |
| 16 | country_of_risk | string | Код страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 17 | country_of_risk_name | string | Наименование страны риска — то есть страны, в которой компания ведет основной бизнес. |
| 18 | instrument_type | string | Тип инструмента. |
| 19 | trading_status | SecurityTradingStatus | Текущий режим торгов инструмента. |
| 20 | otc_flag | bool | Флаг, используемый ранее для определения внебиржевых инструментов. На данный момент не используется для торгуемых через API инструментов. Может использоваться как фильтр для операций, совершавшихся некоторое время назад на ОТС площадке. |
| 21 | buy_available_flag | bool | Признак доступности для покупки. |
| 22 | sell_available_flag | bool | Признак доступности для продажи. |
| 23 | min_price_increment | Quotation | Шаг цены. |
| 24 | api_trade_available_flag | bool | Параметр указывает на возможность торговать инструментом через API. |
| 25 | uid | string | Уникальный идентификатор инструмента. |
| 26 | real_exchange | RealExchange | Реальная площадка исполнения расчетов (биржа). |
| 27 | position_uid | string | Уникальный идентификатор позиции инструмента. |
| 28 | asset_uid | string | Уникальный идентификатор актива. |
| 29 | required_tests | repeated string | Тесты, которые необходимо пройти клиенту, чтобы совершать сделки по инструменту. |
| 36 | for_iis_flag | bool | Признак доступности для ИИС. |
| 37 | for_qual_investor_flag | bool | Флаг, отображающий доступность торговли инструментом только для квалифицированных инвесторов. |
| 38 | weekend_flag | bool | Флаг, отображающий доступность торговли инструментом по выходным. |
| 39 | blocked_tca_flag | bool | Флаг заблокированного ТКС. |
| 40 | instrument_kind | InstrumentType | Тип инструмента. |
| 56 | first_1min_candle_date | google.protobuf.Timestamp | Дата первой минутной свечи. |
| 57 | first_1day_candle_date | google.protobuf.Timestamp | Дата первой дневной свечи. |
| 60 | brand | BrandData | Информация о бренде. |
| 490 | dlong_client | Quotation | Ставка риска в лонг с учетом текущего уровня риска портфеля клиента. |
| 491 | dshort_client | Quotation | Ставка риска в шорт с учетом текущего уровня риска портфеля клиента. |

- **Примечания:** «Какой идентификатор инструмента использовать для получения данных в сервисе котировок? В запросе всех методов сервиса котировок есть параметр instrumentId, в котором можно передать значение instrument_uid или FIGI.» (`services_quotes_faq_marketdata.txt`). Лимит: «Сервис инструментов — 200/мин».

### 2.9. MarketDataService.GetLastPrices

- **Итерация:** 1. **Для чего:** последние цены сделок по набору инструментов одним запросом.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.MarketDataService/GetLastPrices` — по схеме портала; путь сверить на портале.

**Запрос** (`GetLastPricesRequest`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi *(deprecated)* | repeated string | Deprecated FIGI-идентификатор инструмента. Используйте `instrument_id`. |
| 2 | instrument_id | repeated string | Массив идентификаторов инструмента. Принимает значения `figi`, `instrument_uid` или `ticker + '_' + class_code`. |
| 3 | last_price_type | LastPriceType | Тип запрашиваемой последней цены. |
| 9 | instrument_status *(optional)* | InstrumentStatus | Статус запрашиваемых инструментов. Возможные значения — enum InstrumentStatus (см. 1.7). |

Поддержка нескольких инструментов: да — поле `instrument_id` является `repeated` («Массив идентификаторов инструмента»); подтверждено FAQ (`services_quotes_faq_marketdata.txt`): «Как одним запросом получить последние цены по нескольким инструментам? Через метод GetLastPrices — в запросе передайте массив идентификаторов инструментов.» В ответе для каждого инструмента возвращается свой элемент массива `last_prices`.

**Ответ** (`GetLastPricesResponse`):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | last_prices | repeated LastPrice | Массив цен последних сделок. |

**Типы и enum:**

`LastPrice` — «Информация о цене последней сделки»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi | string | FIGI инструмента. |
| 2 | price | Quotation | Цена последней сделки за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента. |
| 3 | time | google.protobuf.Timestamp | Время получения последней цены в часовом поясе UTC по времени биржи. |
| 9 | ticker | string | Тикер инструмента. |
| 10 | class_code | string | Класс-код (секция торгов). |
| 11 | instrument_uid | string | UID инструмента. |
| 12 | last_price_type | LastPriceType | Тип последней цены. |

`enum LastPriceType` — «Тип последней цены»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | LAST_PRICE_UNSPECIFIED | Не определен. |
| 1 | LAST_PRICE_EXCHANGE | Цена биржи. |
| 2 | LAST_PRICE_DEALER | Цена дилера. |

- **Примечания:** «Все цены в сервисе котировок предоставляются за одну ценную бумагу.» (`services_quotes_faq_marketdata.txt`). Лимит: «Сервис котировок — 600/мин». Заполнение `ticker`/`class_code`/`instrument_uid`/`last_price_type` в ответе источниками не гарантировано — проверить на живом токене (R-1).

---

## 3. Методы следующих итераций

### 3.1. OperationsService.GetOperationsByCursor

- **Итерация:** 2. **Для чего:** полная история операций по счету с пагинацией; источник матрицы маппинга типов операций.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.OperationsService/GetOperationsByCursor` — путь и заголовки взяты со страницы портала (`api_operations-service-get-operations-by-cursor.txt`).
- Со страницы портала, дословно: «При работе с методом учитывайте особенности взаимодействия.»

**Запрос** (`GetOperationsByCursorRequest`) — JSON-имена полей со страницы портала даны в скобках:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | account_id *(REQUIRED)* (`accountId`) | string | Идентификатор счета клиента, обязательный параметр. Остальные параметры опциональны. |
| 2 | instrument_id *(optional)* (`instrumentId`) | string | Идентификатор инструмента — FIGI или UID инструмента. |
| 6 | from *(optional)* (`from`) | google.protobuf.Timestamp | Начало периода по UTC. |
| 7 | to *(optional)* (`to`) | google.protobuf.Timestamp | Окончание периода по UTC. |
| 11 | cursor *(optional)* (`cursor`) | string | Идентификатор элемента, с которого начать формировать ответ. |
| 12 | limit *(optional)* (`limit`) | int32 | Лимит количества операций. По умолчанию — `100`, максимальное значение — `1000`. |
| 13 | operation_types (`operationTypes`) | repeated OperationType | Тип операции. Принимает значение из списка `OperationType`. |
| 14 | state *(optional)* (`state`) | OperationState | Статус запрашиваемых операций. Возможные значения указаны в `OperationState`. |
| 15 | without_commissions *(optional)* (`withoutCommissions`) | bool | Флаг возврата комиссии. По умолчанию — `false`. |
| 16 | without_trades *(optional)* (`withoutTrades`) | bool | Флаг получения ответа без массива сделок. |
| 17 | without_overnights *(optional)* (`withoutOvernights`) | bool | Флаг показа overnight операций. |

(Номера 3–5, 8–10 в proto отсутствуют — скопировано как в источнике.)

Расхождение источников по `instrument_id`: proto — «Идентификатор инструмента — FIGI или UID инструмента.»; страница портала — «Идентификатор инструмента. Принимает значение figi, instrument_uid или ticker + '_' + class_code.» — проверить на живом токене (R-1).

**Ответ** (`GetOperationsByCursorResponse` — «Список операций по счету с пагинацией»):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | has_next | bool | Признак, есть ли следующий элемент. |
| 2 | next_cursor | string | Следующий курсор. |
| 6 | items | repeated OperationItem | Список операций. |

`OperationItem` — «Данные об операции» (полный список, включая пропуски нумерации proto):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | cursor | string | Курсор. |
| 6 | broker_account_id | string | Номер счета клиента. |
| 16 | id | string | Идентификатор операции, может меняться с течением времени. |
| 17 | parent_operation_id | string | Идентификатор родительской операции. Может измениться, если изменился ID родительской операции. |
| 18 | name | string | Название операции. |
| 21 | date | google.protobuf.Timestamp | Дата поручения. |
| 22 | type | OperationType | Тип операции. |
| 23 | description | string | Описание операции. |
| 24 | state | OperationState | Статус поручения. |
| 31 | instrument_uid | string | Уникальный идентификатор инструмента. |
| 32 | figi | string | FIGI. |
| 33 | instrument_type | string | Тип инструмента. |
| 34 | instrument_kind | InstrumentType | Тип инструмента. |
| 35 | position_uid | string | Уникальный идентификатор позиции. |
| 36 | ticker | string | Тикер инструмента. |
| 37 | class_code | string | Класс-код (секция торгов). |
| 41 | payment | MoneyValue | Сумма операции. |
| 42 | price | MoneyValue | Цена операции за 1 инструмент. |
| 43 | commission | MoneyValue | Комиссия. |
| 44 | yield | MoneyValue | Доходность. |
| 45 | yield_relative | Quotation | Относительная доходность. |
| 46 | accrued_int | MoneyValue | Накопленный купонный доход. |
| 51 | quantity | int64 | Количество единиц инструмента. |
| 52 | quantity_rest | int64 | Неисполненный остаток по сделке. |
| 53 | quantity_done | int64 | Исполненный остаток. |
| 56 | cancel_date_time | google.protobuf.Timestamp | Дата и время снятия заявки. |
| 57 | cancel_reason | string | Причина отмены операции. |
| 61 | trades_info | OperationItemTrades | Массив сделок. |
| 64 | asset_uid | string | Идентификатор актива. |
| 65 | child_operations | repeated ChildOperationItem | Массив дочерних операций. |

`OperationItemTrades` — «Массив с информацией о сделках»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 6 | trades | repeated OperationItemTrade | — |

`OperationItemTrade` — «Сделка по операции»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | num | string | Номер сделки. |
| 6 | date | google.protobuf.Timestamp | Дата сделки. |
| 11 | quantity | int64 | Количество в единицах. |
| 16 | price | MoneyValue | Цена. |
| 21 | yield | MoneyValue | Доходность. |
| 22 | yield_relative | Quotation | Относительная доходность. |

`ChildOperationItem`:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | instrument_uid | string | Уникальный идентификатор инструмента. |
| 2 | payment | MoneyValue | Сумма операции. |

`enum OperationState` — «Статус запрашиваемых операций»:

| № | Значение | Комментарий |
|---|---|---|
| 0 | OPERATION_STATE_UNSPECIFIED | Статус операции не определен. |
| 1 | OPERATION_STATE_EXECUTED | Исполнена частично или полностью. |
| 2 | OPERATION_STATE_CANCELED | Отменена. |
| 3 | OPERATION_STATE_PROGRESS | Исполняется. |

`enum OperationType` — «Тип операции» (полный список значений из proto; пропуски номеров 48, 49, 52 есть в самом proto — скопировано как в источнике). Матрица маппинга строится по этому списку:

| № | Значение | Комментарий |
|---|---|---|
| 0 | OPERATION_TYPE_UNSPECIFIED | Тип операции не определен. |
| 1 | OPERATION_TYPE_INPUT | Пополнение брокерского счета. |
| 2 | OPERATION_TYPE_BOND_TAX | Удержание НДФЛ по купонам. |
| 3 | OPERATION_TYPE_OUTPUT_SECURITIES | Вывод ЦБ. |
| 4 | OPERATION_TYPE_OVERNIGHT | Доход по сделке РЕПО овернайт. |
| 5 | OPERATION_TYPE_TAX | Удержание налога. |
| 6 | OPERATION_TYPE_BOND_REPAYMENT_FULL | Полное погашение облигаций. |
| 7 | OPERATION_TYPE_SELL_CARD | Продажа ЦБ с карты. |
| 8 | OPERATION_TYPE_DIVIDEND_TAX | Удержание налога по дивидендам. |
| 9 | OPERATION_TYPE_OUTPUT | Вывод денежных средств. |
| 10 | OPERATION_TYPE_BOND_REPAYMENT | Частичное погашение облигаций. |
| 11 | OPERATION_TYPE_TAX_CORRECTION | Корректировка налога. |
| 12 | OPERATION_TYPE_SERVICE_FEE | Удержание комиссии за обслуживание брокерского счета. |
| 13 | OPERATION_TYPE_BENEFIT_TAX | Удержание налога за материальную выгоду. |
| 14 | OPERATION_TYPE_MARGIN_FEE | Удержание комиссии за непокрытую позицию. |
| 15 | OPERATION_TYPE_BUY | Покупка ЦБ. |
| 16 | OPERATION_TYPE_BUY_CARD | Покупка ЦБ с карты. |
| 17 | OPERATION_TYPE_INPUT_SECURITIES | Перевод ценных бумаг из другого депозитария. |
| 18 | OPERATION_TYPE_SELL_MARGIN | Продажа в результате Margin-call. |
| 19 | OPERATION_TYPE_BROKER_FEE | Удержание комиссии за операцию. |
| 20 | OPERATION_TYPE_BUY_MARGIN | Покупка в результате Margin-call. |
| 21 | OPERATION_TYPE_DIVIDEND | Выплата дивидендов. |
| 22 | OPERATION_TYPE_SELL | Продажа ЦБ. |
| 23 | OPERATION_TYPE_COUPON | Выплата купонов. |
| 24 | OPERATION_TYPE_SUCCESS_FEE | Удержание комиссии SuccessFee. |
| 25 | OPERATION_TYPE_DIVIDEND_TRANSFER | Передача дивидендного дохода. |
| 26 | OPERATION_TYPE_ACCRUING_VARMARGIN | Зачисление вариационной маржи. |
| 27 | OPERATION_TYPE_WRITING_OFF_VARMARGIN | Списание вариационной маржи. |
| 28 | OPERATION_TYPE_DELIVERY_BUY | Покупка в рамках экспирации фьючерсного контракта. |
| 29 | OPERATION_TYPE_DELIVERY_SELL | Продажа в рамках экспирации фьючерсного контракта. |
| 30 | OPERATION_TYPE_TRACK_MFEE | Комиссия за управление по счету автоследования. |
| 31 | OPERATION_TYPE_TRACK_PFEE | Комиссия за результат по счету автоследования. |
| 32 | OPERATION_TYPE_TAX_PROGRESSIVE | Удержание налога по ставке 15%. |
| 33 | OPERATION_TYPE_BOND_TAX_PROGRESSIVE | Удержание налога по купонам по ставке 15%. |
| 34 | OPERATION_TYPE_DIVIDEND_TAX_PROGRESSIVE | Удержание налога по дивидендам по ставке 15%. |
| 35 | OPERATION_TYPE_BENEFIT_TAX_PROGRESSIVE | Удержание налога за материальную выгоду по ставке 15%. |
| 36 | OPERATION_TYPE_TAX_CORRECTION_PROGRESSIVE | Корректировка налога по ставке 15%. |
| 37 | OPERATION_TYPE_TAX_REPO_PROGRESSIVE | Удержание налога за возмещение по сделкам РЕПО по ставке 15%. |
| 38 | OPERATION_TYPE_TAX_REPO | Удержание налога за возмещение по сделкам РЕПО. |
| 39 | OPERATION_TYPE_TAX_REPO_HOLD | Удержание налога по сделкам РЕПО. |
| 40 | OPERATION_TYPE_TAX_REPO_REFUND | Возврат налога по сделкам РЕПО. |
| 41 | OPERATION_TYPE_TAX_REPO_HOLD_PROGRESSIVE | Удержание налога по сделкам РЕПО по ставке 15%. |
| 42 | OPERATION_TYPE_TAX_REPO_REFUND_PROGRESSIVE | Возврат налога по сделкам РЕПО по ставке 15%. |
| 43 | OPERATION_TYPE_DIV_EXT | Выплата дивидендов на карту. |
| 44 | OPERATION_TYPE_TAX_CORRECTION_COUPON | Корректировка налога по купонам. |
| 45 | OPERATION_TYPE_CASH_FEE | Комиссия за валютный остаток. |
| 46 | OPERATION_TYPE_OUT_FEE | Комиссия за вывод валюты с брокерского счета. |
| 47 | OPERATION_TYPE_OUT_STAMP_DUTY | Гербовый сбор. |
| 50 | OPERATION_TYPE_OUTPUT_SWIFT | SWIFT-перевод. |
| 51 | OPERATION_TYPE_INPUT_SWIFT | SWIFT-перевод. |
| 53 | OPERATION_TYPE_OUTPUT_ACQUIRING | Перевод на карту. |
| 54 | OPERATION_TYPE_INPUT_ACQUIRING | Перевод с карты. |
| 55 | OPERATION_TYPE_OUTPUT_PENALTY | Комиссия за вывод средств. |
| 56 | OPERATION_TYPE_ADVICE_FEE | Списание оплаты за сервис Советов. |
| 57 | OPERATION_TYPE_TRANS_IIS_BS | Перевод ценных бумаг с ИИС на брокерский счет. |
| 58 | OPERATION_TYPE_TRANS_BS_BS | Перевод ценных бумаг с одного брокерского счета на другой. |
| 59 | OPERATION_TYPE_OUT_MULTI | Вывод денежных средств со счета. |
| 60 | OPERATION_TYPE_INP_MULTI | Пополнение денежных средств со счета. |
| 61 | OPERATION_TYPE_OVER_PLACEMENT | Размещение биржевого овернайта. |
| 62 | OPERATION_TYPE_OVER_COM | Списание комиссии. |
| 63 | OPERATION_TYPE_OVER_INCOME | Доход от оверанайта. |
| 64 | OPERATION_TYPE_OPTION_EXPIRATION | Экспирация опциона. |
| 65 | OPERATION_TYPE_FUTURE_EXPIRATION | Экспирация фьючерса. |

- **Примечания** (`services_operations_faq_operations.txt`): «Через getOperationsByCursor. Метод возвращает постраничную информацию обо всех операциях, в том числе отмененных, поддерживает пагинацию и расширенную фильтрацию. Во входных параметрах запроса достаточно указать только account_id.»; «В рамках сервиса операций параметр quantity всегда передается в количестве штук инструмента.»; «Идентификатор операции, может меняться с течением времени» (комментарий proto поля `id`) — хранить как изменяемое значение. Страница портала в списке Requirements для `operationTypes` дополнительно показывает значения `OPERATION_TYPE_OTHER_FEE`, `OPERATION_TYPE_OTHER`, `OPERATION_TYPE_DFA_REDEMPTION`, `OPERATION_TYPE_PRIMARY_ORDER`, `OPERATION_TYPE_FUNDING`, которых нет в локальном proto — расхождение источников — проверить на живом токене (R-1). Лимит: «Сервис операций — 200/мин».

### 3.2. MarketDataService.GetCandles

- **Итерация:** 2. **Для чего:** исторические свечи (OHLCV) для графиков и загрузки истории.
- **Адрес:** `POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.MarketDataService/GetCandles` — путь и заголовки взяты со страницы портала (`api_market-data-service-get-candles.txt`).

**Запрос** (`GetCandlesRequest`) — JSON-имена со страницы портала в скобках:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | figi *(deprecated, optional)* | string | Deprecated FIGI-идентификатор инструмента. Используйте `instrument_id`. |
| 2 | from *(REQUIRED)* | google.protobuf.Timestamp | Начало запрашиваемого периода по UTC. |
| 3 | to *(REQUIRED)* | google.protobuf.Timestamp | Окончание запрашиваемого периода по UTC. |
| 4 | interval *(REQUIRED)* | CandleInterval | Интервал запрошенных свечей. |
| 5 | instrument_id *(optional)* (`instrumentId`) | string | Идентификатор инструмента. Принимает значение `figi`, `instrument_uid` или `ticker + '_' + class_code`. |
| 7 | candle_source_type *(optional)* (`candleSourceType`) | GetCandlesRequest.CandleSource (вложенный enum) | Тип источника свечи. |
| 10 | limit *(optional)* (`limit`) | int32 | Максимальное количество свечей в ответе. |

`enum GetCandlesRequest.CandleSource` (вложенный; именно он указан в поле `candle_source_type` и на странице портала как `v1GetCandlesRequestCandleSource`):

| № | Значение | Комментарий |
|---|---|---|
| 0 | CANDLE_SOURCE_UNSPECIFIED | Все свечи. |
| 1 | CANDLE_SOURCE_EXCHANGE | Биржевые свечи. |
| 3 | CANDLE_SOURCE_INCLUDE_WEEKEND | Все свечи с учетом торговли по выходным. |

**Ответ** (`GetCandlesResponse` — «Список свечей»):

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | candles | repeated HistoricCandle | Массив свечей. |

`HistoricCandle` — «Информация о свече»:

| № | Поле proto | Тип | Описание |
|---|---|---|---|
| 1 | open | Quotation | Цена открытия за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента. |
| 2 | high | Quotation | Максимальная цена за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента. |
| 3 | low | Quotation | Минимальная цена за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента. |
| 4 | close | Quotation | Цена закрытия за 1 инструмент. Чтобы получить стоимость лота, нужно умножить на лотность инструмента. |
| 5 | volume | int64 | Объем торгов в лотах. |
| 6 | time | google.protobuf.Timestamp | Время свечи в часовом поясе UTC. |
| 7 | is_complete | bool | Признак завершенности свечи. **false** — свеча за текущие интервал еще сформирована не полностью. |
| 9 | candle_source | CandleSource | Тип источника свечи |
| 10 | volume_buy | int64 | Объем торгов на покупку. |
| 11 | volume_sell | int64 | Объём торгов на продажу. |

`enum CandleSource` (верхнеуровневый, для поля `HistoricCandle.candle_source` — не путать с вложенным `GetCandlesRequest.CandleSource`):

| № | Значение | Комментарий |
|---|---|---|
| 0 | CANDLE_SOURCE_UNSPECIFIED | Источник свечей не определен. |
| 1 | CANDLE_SOURCE_EXCHANGE | Биржевые свечи. |
| 2 | CANDLE_SOURCE_DEALER_WEEKEND | Свечи  дилера в результате торговли по выходным. |

`enum CandleInterval` — «Интервал свечей. Максимальное значение интервала приведено ориентировочно, может отличаться в большую сторону в зависимости от параметров запроса.» (полный список; каждое значение содержит допустимое окно запроса и максимум `limit`):

| № | Значение | Комментарий |
|---|---|---|
| 0 | CANDLE_INTERVAL_UNSPECIFIED | Интервал не определен. |
| 1 | CANDLE_INTERVAL_1_MIN | От 1 минуты до 1 дня. Максимальное значение `limit` — 2400. |
| 2 | CANDLE_INTERVAL_5_MIN | От 5 минут до недели. Максимальное значение `limit` — 2400. |
| 3 | CANDLE_INTERVAL_15_MIN | От 15 минут до 3 недель. Максимальное значение `limit` — 2400. |
| 4 | CANDLE_INTERVAL_HOUR | От 1 часа до 3 месяцев. Максимальное значение `limit` — 2400. |
| 5 | CANDLE_INTERVAL_DAY | От 1 дня до 6 лет. Максимальное значение `limit` — 2400. |
| 6 | CANDLE_INTERVAL_2_MIN | От 2 минут до 1 дня. Максимальное значение `limit` — 1200. |
| 7 | CANDLE_INTERVAL_3_MIN | От 3 минут до 1 дня. Максимальное значение `limit` — 750. |
| 8 | CANDLE_INTERVAL_10_MIN | От 10 минут до недели. Максимальное значение `limit` — 1200. |
| 9 | CANDLE_INTERVAL_30_MIN | От 30 минут до 3 недель. Максимальное значение `limit` — 1200. |
| 10 | CANDLE_INTERVAL_2_HOUR | От 2 часов до 3 месяцев. Максимальное значение `limit` — 2400. |
| 11 | CANDLE_INTERVAL_4_HOUR | От 4 часов до 3 месяцев. Максимальное значение `limit` — 700. |
| 12 | CANDLE_INTERVAL_WEEK | От 1 недели до 5 лет. Максимальное значение `limit` — 300. |
| 13 | CANDLE_INTERVAL_MONTH | От 1 месяца до 10 лет. Максимальное значение `limit` — 120. |
| 14 | CANDLE_INTERVAL_5_SEC | От 5 секунд до 200 минут. Максимальное значение `limit` — 2500. |
| 15 | CANDLE_INTERVAL_10_SEC | От 10 секунд до 200 минут. Максимальное значение `limit` — 1250. |
| 16 | CANDLE_INTERVAL_30_SEC | От 30 секунд до 20 часов. Максимальное значение `limit` — 2500. |

Окна и глубина истории — та же таблица словами приведена в `intro_intro_load_history.txt`, см. 1.3; «Свечи секундных интервалов доступны только за последний месяц».

- **Примечания** (`services_quotes_faq_marketdata.txt`, дословно): «При запросе дневных свечей (CANDLE_INTERVAL_DAY) время, которое передается в полях from и to, игнорируется. Также придерживайтесь правила: временной интервал должен быть больше таймфрейма — например, при запросе дневных свечей интервал между from и to должен превышать 1 день.»; «Пример: при запросе дневной свечи по интервалу с 12:00 01.01.2021 по 07:00 02.01.2021 вернутся две дневные свечи — за 01.01.2021 и 02.01.2021.»; «Чтобы понять, с какой даты запрашивать свечи по инструменту, в сервисе инструментов API для Т-Банк Инвестиций есть параметры first_1min_candle_date и first_1day_candle_date.»; «В запросе всех методов сервиса котировок есть параметр instrumentId, в котором можно передать значение instrument_uid или FIGI.»; «Почему отличаются исторические цены в API для Т-Банк Инвестиций и других источниках? Исторические данные Т-Инвестиций могут отличаться от данных, которые предоставляют другие сервисы. Это может быть связано как с различными источниками первичных данных, так и с различными алгоритмами их обработки и агрегации.» Лимит: «Сервис котировок — 600/мин».

### 3.3. Методы итерации 3+ — сводная таблица

Пути построены по правилу 1.1 (`POST https://invest-public-api.tbank.ru/rest/tinkoff.public.invest.api.contract.v1.InstrumentsService/<Method>`); для GetDividends и GetBondCoupons путь подтверждён страницами портала.

| Метод | Путь (последний сегмент) | Для чего (из proto/портала) | Запрос (поля) | Ответ (основные типы) |
|---|---|---|---|---|
| `InstrumentsService.GetDividends` | `GetDividends` | «GetDividends — события выплаты дивидендов по инструменту» | `figi` (1, deprecated), `from` (2, опц.), `to` (3, опц.), `instrument_id` (4, REQUIRED). Фильтрация `from`/`to` по `record_date`. На портале: `instrumentId` Required, `from`/`to` опциональные | `GetDividendsResponse` → `Dividend` |
| `InstrumentsService.GetBondCoupons` | `GetBondCoupons` | «GetBondCoupons — график выплат купонов по облигации» | `figi` (1, deprecated), `from` (2, опц.), `to` (3, опц.), `instrument_id` (4, REQUIRED). Фильтрация `from`/`to` по `coupon_date` | `GetBondCouponsResponse` → `Coupon` (+ enum `CouponType`) |
| `InstrumentsService.GetBondEvents` | `GetBondEvents` | «GetBondEvents — события по облигации» | `from` (2, опц.), `to` (3, опц.), `instrument_id` (4, REQUIRED), `type` (5, `EventType`: 0 UNSPECIFIED, 1 CPN — купон, 2 CALL — опцион (оферта), 3 MTY — погашение, 4 CONV — конвертация) | `GetBondEventsResponse` → `BondEvent` |
| `InstrumentsService.Indicatives` | `Indicatives` | «Запрос справочника индексов и товаров» / «Indicatives — индикативные инструменты — индексы, товары и другие» | пустое сообщение `IndicativesRequest` | `IndicativesResponse` → `IndicativeResponse` |
| `InstrumentsService.GetAssetBy` | `GetAssetBy` | «GetAssetBy — получить актив по его идентификатору» | `AssetRequest { id = 1 (REQUIRED) — «UID-идентификатор актива.» }` | `AssetResponse` → `AssetFull` (внутри: `Brand`, `AssetCurrency`, `AssetSecurity` → `AssetShare`/`AssetBond`/`AssetStructuredProduct`/`AssetEtf`/`AssetClearingCertificate`, `AssetInstrument` → `InstrumentLink`) |
| `InstrumentsService.GetAssets` | `GetAssets` | «GetAssets — список активов» | `AssetsRequest { instrument_type = 1 (опц., InstrumentType), instrument_status = 2 (опц., InstrumentStatus) }` | `AssetsResponse` → `Asset` (uid, type, name, instruments) |
| `InstrumentsService.GetAssetFundamentals` | `GetAssetFundamentals` | «GetAssetFundamentals — фундаментальные показатели по активу» | `GetAssetFundamentalsRequest { assets = 1 (REQUIRED, repeated string) — «Массив идентификаторов активов, не более 100 шт.» }` | `GetAssetFundamentalsResponse` → `StatisticResponse` (asset_uid, currency, ~57 полей double/timestamp: капитализация, 52-недельные экстремумы, мультипликаторы и т.д.) |

Дополнительные поля сообщений ответов (кратко, из proto — полные таблицы при необходимости брать из proto напрямую):

- `Dividend`: dividend_net (1, MoneyValue), payment_date (2), declared_date (3), last_buy_date (4), dividend_type (5, string: «Regular Cash», «Cancelled», «Daily Accrual», «Return of Capital» и др.), record_date (6), regularity (7: «Annual», «Semi-Anl» и др.), close_price (8, MoneyValue), yield_value (9, Quotation), created_at (10).
- `Coupon`: figi (1), coupon_date (2), coupon_number (3, int64), fix_date (4), pay_one_bond (5, MoneyValue), coupon_type (6, `CouponType`: 0 UNSPECIFIED, 1 CONSTANT — постоянный, 2 FLOATING — плавающий, 3 DISCOUNT — дисконт, 4 MORTGAGE — ипотечный, 5 FIX — фиксированный, 6 VARIABLE — переменный, 7 OTHER — прочее), coupon_start_date (7), coupon_end_date (8), coupon_period (9, int32, дни).
- `IndicativeResponse`: figi (1), ticker (2), class_code (3), currency (4), instrument_kind (10, InstrumentType), name (12), exchange (13), uid (14), buy_available_flag (404), sell_available_flag (405).
- `Asset` (для GetAssets): uid (1), type (2, `AssetType`: 0 UNSPECIFIED, 1 CURRENCY, 2 COMMODITY, 3 INDEX, 4 SECURITY), name (3), instruments (4, repeated AssetInstrument).

---

## 4. Что проверить на живом токене

Открытые вопросы, обнаруженные при составлении справочника (ни один не закрыт источниками):

1. **R-1. Точное представление `MoneyValue`/`Quotation` в JSON** — объект `{currency, units, nano}` или строка; и масштаб `nano` (10⁻⁹) — формулой словами в источниках не записана.
2. **R-1. Имена полей JSON в ответах** — для запросов портал показывает camelCase; для ответов примеров нет. Проверить фактический регистр (camelCase/proto-имена) на ответах всех методов белого списка.
3. **R-1. Кодирование enum в ответах** — строками с proto-именами (как в Requirements на страницах запросов) или числами.
4. **R-1. Формат `google.protobuf.Timestamp` в JSON** — портал даёт `String<date-time>`; точный формат строки (RFC 3339? смещение UTC? наносекунды?) не показан.
5. **R-1. Имя заголовка авторизации** — схема Bearer подтверждена, но точное имя заголовка (предположительно `Authorization`) в тексте источников не названо.
6. **R-1. `GetOperationsByCursor.instrument_id`** — proto: «FIGI или UID»; портал: «figi, instrument_uid или ticker + '_' + class_code». Проверить, принимается ли `ticker + '_' + class_code`.
7. **R-1. Полнота enum `OperationType`** — на странице портала есть 5 значений (`OPERATION_TYPE_OTHER_FEE`, `OPERATION_TYPE_OTHER`, `OPERATION_TYPE_DFA_REDEMPTION`, `OPERATION_TYPE_PRIMARY_ORDER`, `OPERATION_TYPE_FUNDING`), отсутствующих в локальном proto. Проверить фактические значения в ответах и валидные значения фильтра.
8. **R-1. Фактическое заполнение полей:** `PortfolioPosition.ticker/class_code`, `LastPrice.ticker/class_code/instrument_uid/last_price_type`, `HistoricCandle.candle_source/volume_buy/volume_sell`, `OperationItem.ticker/class_code/asset_uid` — в proto описаны, но гарантий заполнения источники не дают. Также FAQ упоминает `var_margin_settled` в getPortfolio, которого нет в локальном proto.
9. **R-1. Поведение при пустом теле запроса** (например GetAccounts без `status`) и формат пустого тела (`{}` vs отсутствие тела).
10. **R-1. Реально возвращаемые HTTP-коды** при превышении лимитов (ожидается 429 из списка страниц портала) и структура тела ошибки REST (упомянуты «отдельные коды ошибок», сама страница недоступна локально).

---

## 5. Источники

**Proto-контракты** — репозиторий `RussianInvestments/investAPI`, каталог `src/docs/contracts/`, ветка `main`; скачаны 02.12.2026; **хеш коммита не записан** (локальные копии: `/tmp/tinvest_proto_1796224996/`):

| Файл | Что взято |
|---|---|
| `common.proto` | MoneyValue, Quotation, InstrumentType, InstrumentStatus, SecurityTradingStatus, RealExchange, BrandData, ErrorDetail, PriceType и др. общие типы (разделы 1.4, 1.5, 1.7) |
| `users.proto` | UsersService, GetAccountsRequest/Response, Account, AccountType, AccountStatus, AccessLevel (раздел 2.1) |
| `operations.proto` | OperationsService, PortfolioRequest/Response, PortfolioPosition, VirtualPortfolioPosition, PositionsRequest/Response, PositionsSecurities/Futures/Options, GetOperationsByCursorRequest/Response, OperationItem, OperationItemTrades/Trade, ChildOperationItem, OperationState, OperationType (разделы 2.2, 2.3, 3.1) |
| `instruments.proto` | InstrumentsService (rpc-сигнатуры), InstrumentsRequest, InstrumentRequest, InstrumentIdType, Share, ShareType, Bond, BondType, RiskLevel, Etf, Currency, InstrumentExchangeType, Instrument, GetDividends, GetBondCoupons, GetBondEvents, Indicatives, GetAssetBy, GetAssets, GetAssetFundamentals, Coupon, CouponType, Dividend, Asset-типы, Brand (разделы 2.4–2.8, 3.3) |
| `marketdata.proto` | MarketDataService, GetLastPricesRequest/Response, LastPrice, LastPriceType, GetCandlesRequest/Response, HistoricCandle, CandleInterval, CandleSource (оба), GetCandlesRequest.CandleSource (разделы 2.9, 3.2) |
| `restapi.txt` | Цитаты о REST-доступе, Swagger, Bearer-авторизации, статусе 200, заголовках ответа, отдельных кодах ошибок REST (раздел 1.1, 1.2, 1.5) |
| `models.proto` | пустой файл — не использован |

**Страницы портала** (локальные копии: `/tmp/tbank_txt/`):

| Файл | Что взято |
|---|---|
| `api_users-service-get-accounts.txt` | путь/схема GetAccounts, JSON-поле `status`, enum-значения, HTTP-коды |
| `api_operations-service-get-portfolio.txt` | путь/схема GetPortfolio, JSON-поля `accountId`, `currency` (RUB/USD/EUR), HTTP-коды |
| `api_operations-service-get-positions.txt` | путь/схема GetPositions, JSON-поле `accountId` |
| `api_operations-service-get-operations-by-cursor.txt` | путь/схема GetOperationsByCursor, camelCase-имена полей, Requirements enum'ов, список OperationType портала (включая 5 значений сверх proto) |
| `api_market-data-service-get-candles.txt` | путь/схема GetCandles, `interval`/`candleSourceType`/`limit`, список CandleInterval |
| `api_instruments-service-get-dividends.txt` | путь/схема GetDividends, фильтрация по record_date |
| `api_instruments-service-get-bond-coupons.txt` | путь/схема GetBondCoupons, фильтрация по coupon_date |
| `intro_intro_token.txt` | виды токенов, срок жизни, ошибка 40003, причины отзыва |
| `intro_intro_limits.txt` | таблица лимитов unary, лимит 50 req/s суммарно, лимиты стримов, интервалы доставки стримов |
| `intro_intro_load_history.txt` | таблица окон/лимитов свечей, глубина истории, секундные свечи, first_1min/first_1day_candle_date |
| `services_operations_faq_operations.txt` | quantity в штуках, пустой FIGI, expectedYield в валюте инструмента, blocked/blocked_lots, getOperations vs getOperationsByCursor, var_margin_settled |
| `services_quotes_faq_marketdata.txt` | цены за 1 бумагу, пункты облигаций/фьючерсов и формулы пересчёта, окна свечей и правило «интервал > таймфрейм», GetLastPrices по массиву, instrumentId в сервисе котировок, индексы/IMOEX |
| `services_accounts_faq_users.txt` | срок доступности нового счёта, значения qualified_for_work_with |
| `intro_developer_eol_v1.txt` | «Поддерживаемые протоколы — gRPC и REST», прекращение поддержки старого OpenAPI |
| `sdk_faq_golang.txt` | только ссылки на Go SDK (информационно, фактов о протоколе не содержит) |
| `intro_intro_faq.txt`, `services_operations.txt` | навигационные страницы портала T-API — фактов о протоколе не содержат |
