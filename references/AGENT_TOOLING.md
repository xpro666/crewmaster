# Инструменты и скиллы по ролям агентов

**Глобальный документ, независимый от проекта.** Живёт в плагине `agent-orchestration`
(`references/AGENT_TOOLING.md`). Анализ полезных скиллов (уже установленных) и внешних
инструментов для каждой роли из `references/AGENT_ORCHESTRATION.md` (тот же плагин).
Звёзды GitHub — по состоянию на 2026-12-01 (GitHub API).

Использование: оркестратор при создании агента (или выдаче задания через `resume`)
указывает в брифе релевантные скиллы и инструменты из таблицы роли.

## Сводка: топ-выбор по ролям

| Роль | Установленные скиллы (ключевые) | Внешний топ по звёздам |
|---|---|---|
| `sql-dev` | supabase | postgres 23k, pgcli 13k, sqlfluff 10k |
| `designer` | impeccable, ui-ux-pro-max, gsap-*, diagram | excalidraw 137k, tailwind 99k, storybook 92k |
| `backend-dev` | backend-patterns, api-design, error-handling | gin 90k, testify 26k, grpc-go 23k |
| `app-dev` | frontend-patterns, ui-ux-pro-max, ios-*, windows-desktop-e2e | react 253k, flutter 182k, vite 84k |
| `tester` | tdd-workflow, e2e-testing, browser-qa, ai-regression-testing | playwright 101k, cypress 51k, k6 32k |
| `cybersec` | security-review, security-audit, production-audit | trivy 40k, gitleaks 31k, semgrep 18k |
| `pentester` | security-review + весь MCP `rea` (frida/gdb/rizin/adb) | metasploit 40k, sqlmap 39k, nuclei 33k |

Сквозное: фреймворк скиллов superpowers (⭐ 331k), MCP `memory` (заметки между сессиями),
MCP `graphify`/`codegraph` (навигация по коду — в основном оркестратор).

## `sql-dev` — SQL-разработчик

**Установленное:**
- Скилл `supabase:supabase` — верификация схемы и функций, диагностика SQLSTATE.
  Применим, если в контуре появится Supabase; для самостоятельных PostgreSQL — частично.
- Утилиты БД текущего проекта (из его `AGENTS.md`, обязательные в брифе) — пример:
  `ai-scripts/db_query.py` (read-only / `--write`), `show_schema.py`.

**Внешние инструменты:**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `postgres/postgres` | 23 022 | Исходники/документация СУБД — референс по поведению |
| `dbcli/pgcli` | 13 464 | CLI с автодополнением — ручная отладка запросов |
| `sqlfluff/sqlfluff` | 10 039 | SQL-линтер (стиль, ошибки) — в самопроверку цикла |
| `crystaldba/postgres-mcp` | 3 511 | MCP-сервер PostgreSQL (анализ, EXPLAIN) — кандидат на установку |

## `designer` — Дизайнер

**Установленное:** скиллы `impeccable` (аудит/полировка интерфейсов), `ui-ux-pro-max`,
`design-consultation`, `design-html`, `design-motion`, `design-review`, `design-shotgun`,
`design-taste-frontend`, `diagram` (excalidraw-схемы), `frontend-slides`, семейство `gsap-*`
(анимации: core/react/scrolltrigger/timeline и др.), MCP `vision` (describe_image —
разбор скриншотов), `browse`/`open-gstack-browser` (предпросмотр в браузере).

**Внешние инструменты:**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `excalidraw/excalidraw` | 136 672 | Схемы/наброски (поддержан скиллом `diagram`) |
| `tailwindlabs/tailwindcss` | 99 048 | CSS-фреймворк для прототипов |
| `storybookjs/storybook` | 91 833 | Каталог компонентов, изолированная разработка UI |
| `GLips/Figma-Context-MCP` | 16 354 | MCP к Figma — кандидат, если появится Figma в процессе |

## `backend-dev` — Разработчик бэкенда

**Установленное:** скиллы `backend-patterns`, `api-design` (REST-конвенции),
`error-handling` (типизированные ошибки, ретраи, circuit breaker), `mcp-server-patterns`,
`documentation-lookup` (актуальные доки библиотек), `tdd-workflow`; MCP `graphify`/
`codegraph` (навигация по коду), MCP `memory`.

**Внешние инструменты (пример: Go-стек):**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `gin-gonic/gin` | 89 645 | HTTP-фреймворк (если нужен лёгкий REST) |
| `stretchr/testify` | 26 270 | Ассерты/моки в тестах — стандарт |
| `grpc/grpc-go` | 23 135 | gRPC-сервисы |
| `golangci/golangci-lint` | 19 563 | Линтер — в самопроверку цикла |
| `golang-migrate/migrate` | 19 123 | Миграции БД из Go-сервисов |

## `app-dev` — Разработчик приложений

**Установленное:** скиллы `frontend-patterns`, `ui-ux-pro-max`, семейство `gsap-*`,
`ios-fix`/`ios-qa`/`ios-design-review`/`ios-clean`/`ios-sync` (iOS-линейка),
`windows-desktop-e2e` (pywinauto — E2E десктопа Windows), `nextjs-turbopack`,
`design-taste-frontend`; MCP `vision` (скриншоты экранов).

**Внешние инструменты:**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `facebook/react` | 253 007 | Веб-фронтенд (если появится web-стек) |
| `flutter/flutter` | 181 512 | Кроссплатформенный UI (фронт/десктоп/мобильные) — `flutter test` в цикле |
| `vitejs/vite` | 84 252 | Сборка веб-фронтенда |
| `microsoft/playwright` | 101 491 | E2E для web-части (общий с `tester`) |

## `tester` — Тестировщик

**Установленное:** скиллы `tdd-workflow` / `test-driven-development`, `e2e-testing`
(Playwright-шаблоны, Page Object), `browser-qa` (пост-деплой проверки UI),
`ai-regression-testing`, `qa` / `qa-only`, `test-audit`, `verification-loop`,
`verification-before-completion`; MCP `stands` (поднятие стендов: `stand_create`,
`stand_run`, `stand_status`) и `rea` capture-сценарии (запись UI-сеансов).

**Инфраструктура офиса:** есть стенды с **noVNC** (веб-доступ к рабочим столам стендов) —
`tester` может автоматизировать браузер против них через Playwright: UI стенда,
веб-интерфейсы, визуальные проверки со скриншотами (разбор — MCP `vision`).

**Внешние инструменты:**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `microsoft/playwright` | 101 491 | E2E браузера — основной выбор |
| `cypress-io/cypress` | 51 059 | Альтернатива Playwright для web |
| `grafana/k6` | 32 450 | Нагрузочное тестирование API |
| `gotestyourself/gotestsum` | 2 743 | Читаемый вывод `go test`, junit-отчёты |

## `cybersec` — Кибербез

**Установленное:** скиллы `security-review` (чек-лист при добавлении auth, ввода,
секретов, платежей), `security-audit` (аудит офиса: секреты, токены, PostgreSQL,
Docker, SSH), `production-audit` (production-readiness по локальным свидетельствам),
`cso`.

**Внешние инструменты:**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `aquasecurity/trivy` | 39 932 | Сканер уязвимостей зависимостей/образов/конфигов |
| `gitleaks/gitleaks` | 31 468 | Поиск секретов в git-истории и коде |
| `semgrep/semgrep` | 18 112 | SAST по правилам (Go, SQL-инъекции, Dart) |
| `zaproxy/zaproxy` | 16 339 | OWASP ZAP — DAST для API/веба |
| `securego/gosec` | 9 031 | Статический анализ безопасности Go |

## `pentester` — Хакер-тестировщик

**Установленное:** MCP `rea` — полный набор реверса и динамического анализа:
frida (`instrument_with_frida`, `load_frida_script`, `observe_native_calls`),
gdb/rizin-сессии, adb (мобильные пакеты, logcat), декомпиляция, xrefs, сравнение
версий приложений. Скиллы `security-review`, `cso`.

**Внешние инструменты:**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `rapid7/metasploit-framework` | 39 724 | Эксплуатация, проверка уязвимостей |
| `sqlmapproject/sqlmap` | 39 098 | SQL-инъекции — прямая проверка процедур/API проекта |
| `projectdiscovery/nuclei` | 33 481 | Сканирование по шаблонам (API, misconfig) |
| `frida/frida` | 23 098 | Динамическая инструментация (через MCP `rea`) |
| `ffuf/ffuf` | 17 144 | Фаззинг веб-эндпоинтов |
| `nmap/nmap` | 14 159 | Сетевое сканирование контура |
| `rizinorg/rizin` | 4 266 | Реверс бинарей (через MCP `rea`) |

## Пробелы и кандидаты на дооснащение

- **MCP к PostgreSQL** (`crystaldba/postgres-mcp`, 3.5k) — даст `sql-dev` и `cybersec`
  структурированный доступ к схеме/EXPLAIN без самописных обёрток. Кандидат №1.
- **Figma MCP** (16k) — актуален только если в процессе появится Figma.
- Нагрузочное (`k6`, 32k) — появляется в брифе `tester` только для задач производительности.

## Оценка к установке (решения, 2026-12-01)

Текущее состояние машины: **есть** — `psql` 18.6, Go 1.22.2, Flutter/Dart,
Node 26.14.0 + npm 11.21.3 (тарболл nodejs.org в `/usr/local`, системный nodejs 18
из apt не задействован), Python 3.12 + pip/pipx. **Нет** — docker.
`nmap` и `sqlmap` доступны в apt (не установлены).

| Инструмент | Вердикт | Обоснование | Способ установки |
|---|---|---|---|
| `sqlfluff` | ✅ **Установлен** 4.5.0 | Линтер SQL — шаг самопроверки `sql-dev` в каждом цикле | pipx → `/usr/local/bin` |
| `golangci-lint` | ✅ **Установлен** 2.15.0 | Стандарт линтинга Go (включает `gosec` как плагин) — самопроверка `backend-dev` | бинарь GitHub releases → `/usr/local/bin` |
| `gitleaks` | ✅ **Установлен** 8.30.1 | Поиск секретов — нужен `cybersec` в каждом цикле | бинарь GitHub releases → `/usr/local/bin` |
| `gotestsum` | ✅ **Установлен** 1.13.0 | Читаемые отчёты `go test` для `tester` | `go install` → `/usr/local/bin` |
| `pgcli` | ✅ **Установлен** 4.7.1 | Удобная ручная отладка SQL; fallback — `psql`, `db_query.py` | pipx → `/usr/local/bin` |
| `gosec` | Не ставим | Дублируется: входит в `golangci-lint` как линтер | — |
| `crystaldba/postgres-mcp` | Отдельной задачей | Ценно (EXPLAIN, здоровье БД), но требует настройки MCP-конфига Kimi Code и учётки БД; обходной путь (`psql`, `db_query.py`) уже работает | npm + правка конфига MCP |
| `semgrep` | По требованию | Тяжёлый (~100 МБ+), для Go пересекается с golangci-lint; нужен для Dart/SQL-правил | `pip3 install semgrep` |
| `playwright` | ✅ **Установлен** 1.65.1 | E2E браузера; в офисе есть стенды с noVNC — `tester` работает с ними через Playwright. Chromium headless shell 159, смоук-тест пройден | `npm i -g playwright` + `npx playwright install --with-deps chromium` |
| `nmap`, `sqlmap` | По требованию | Активные сканеры — держим минимум на рабочей машине; ставятся при первой пентест-задаче (есть в apt) | `apt install nmap sqlmap` |
| `ffuf`, `nuclei` | По требованию | Там же, где nmap/sqlmap | `go install` |
| `trivy` | По требованию | Основная ценность — сканирование образов/CI; docker на машине нет | GitHub releases |
| `metasploit`, `ZAP` | Не ставим на эту машину | Тяжёлые; ZAP требует Java/docker. Место — выделенный стенд (`stands` MCP) | — |
| Figma MCP | Не ставим | Figma в процессе отсутствует | — |
| `k6` | По требованию | Только для задач нагрузочного тестирования | `go install go.k6.io/k6@latest` |

Принципы установки: только официальные источники (GitHub releases, pip, apt, go install);
пентест-инструменты — минимальный набор на рабочей машине, тяжёлые — на стенде.

Ограничения уровня задачи распространяются и на инструменты: `pentester`/`cybersec`
применяют активные сканеры (sqlmap, nuclei, ZAP) только в рамках контура и режима
доступа, указанных оркестратором в брифе.

