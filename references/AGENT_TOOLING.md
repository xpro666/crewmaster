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
- Утилиты БД текущего проекта (из его `AGENTS.md`, обязательные в брифе) — оркестратор
  перечисляет их агенту в брифе под конкретный проект.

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

**Инфраструктура стендов:** если в контуре есть стенды с веб-доступом (например, noVNC),
`tester` может автоматизировать браузер против них через Playwright: UI стенда,
веб-интерфейсы, визуальные проверки со скриншотами (разбор — MCP `vision`).
Адреса и доступы к стендам оркестратор передаёт в брифе под конкретную задачу.

**Внешние инструменты:**

| Инструмент | ⭐ | Назначение |
|---|---:|---|
| `microsoft/playwright` | 101 491 | E2E браузера — основной выбор |
| `cypress-io/cypress` | 51 059 | Альтернатива Playwright для web |
| `grafana/k6` | 32 450 | Нагрузочное тестирование API |
| `gotestyourself/gotestsum` | 2 743 | Читаемый вывод `go test`, junit-отчёты |

## `cybersec` — Кибербез

**Установленное:** скиллы `security-review` (чек-лист при добавлении auth, ввода,
секретов, платежей), `security-audit` (аудит инфраструктуры: секреты, токены, PostgreSQL,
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

## Необходимые утилиты (полный список)

Автоматическая установка всего списка — скриптом `install.sh` из корня плагина
(идемпотентно, официальные источники). Ручная установка — по таблице.

**Обязательные (задействованы в каждом цикле разработки):**

| Утилита | Роль | Назначение | Установка |
|---|---|---|---|
| `sqlfluff` | `sql-dev` | SQL-линтер — шаг самопроверки | `pipx install sqlfluff` |
| `pgcli` | `sql-dev` | Интерактивная отладка SQL (fallback — `psql`) | `pipx install pgcli` |
| `golangci-lint` | `backend-dev` | Линтер Go (включает `gosec`) — самопроверка | бинарь GitHub releases |
| `gitleaks` | `cybersec` | Поиск секретов в коде и git-истории | бинарь GitHub releases |
| `gotestsum` | `tester` | Читаемые отчёты `go test`, junit | `go install` / GitHub releases |
| Node.js ≥ 20 + `playwright` | `tester`, `app-dev`, `designer` | E2E браузера, скриншоты, проверки UI | tarball nodejs.org + `npm i -g playwright` + `npx playwright install chromium` |

**Опциональные (по требованию задачи):**

| Утилита | Роль | Когда | Установка |
|---|---|---|---|
| `semgrep` | `cybersec` | SAST для языков вне Go (Dart, SQL-правила) | `pipx install semgrep` |
| `nmap`, `sqlmap` | `pentester` | Первая пентест-задача на контуре | apt / официальные источники |
| `ffuf`, `nuclei` | `pentester` | Фаззинг веба, шаблонные проверки | `go install` |
| `trivy` | `cybersec` | Сканирование образов/зависимостей при наличии CI/docker | GitHub releases |
| `k6` | `tester` | Нагрузочное тестирование | `go install go.k6.io/k6@latest` |

**Сознательно не входят:** `gosec` отдельно (входит в golangci-lint), `metasploit`/`ZAP`
(тяжёлые — место на выделенном стенде), Figma MCP (нужен только при наличии Figma).

Принципы установки: только официальные источники (GitHub releases, pipx, apt,
go install, nodejs.org); пентест-инструменты — минимальный набор на рабочей машине,
тяжёлые — на стенде.

Ограничения уровня задачи распространяются и на инструменты: `pentester`/`cybersec`
применяют активные сканеры (sqlmap, nuclei, ZAP) только в рамках контура и режима
доступа, указанных оркестратором в брифе.

