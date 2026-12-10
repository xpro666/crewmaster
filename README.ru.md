# crewmaster

**Репозиторий:** https://github.com/xpro666/crewmaster · **Лицензия:** MIT

> **English documentation: [README.md](README.md)** — protocol references: `references/AGENT_ORCHESTRATION.md`, `references/AGENT_TOOLING.md`

**Экипаж постоянных AI-агентов для Kimi Code и Claude Code.** Оркестратор планирует
и делегирует, агенты исполняют: фон без блокировки чата, цепочки задач с общим
итогом, обязательные проверки тестов и безопасности в каждом цикле разработки.

Главная сессия — оркестратор и планировщик; исполнение делегируется штату
универсальных агентов с постоянными сессиями (resume-by-default), учётом квот
с фолбэком на API-модели и обязательным циклом проверок (тесты + безопасность)
для каждой задачи разработки.

## Штат агентов

Глобальные роли, не привязанные к проекту. Создаются лениво — при первом задании
соответствующего профиля. Одна роль — один живой агент: повторные задания идут
через `Agent(resume=agent_id)`, агент накапливает контекст своих задач.

| Роль | Тип | Модель | Миссия | Скилл брифинга |
|---|---|---|---|---|
| `sql-dev` | coder | `activebt/coding` | SQL-разработка: схемы, процедуры, триггеры, RLS, миграции | `/skill:crewmaster:sql-dev` |
| `designer` | coder | `activebt/smart-thinking` | UI/UX: макеты, дизайн-системы, прототипы | `/skill:crewmaster:designer` |
| `backend-dev` | coder | `activebt/coding` | Бэкенд: API, сервисы, интеграции | `/skill:crewmaster:backend-dev` |
| `app-dev` | coder | `activebt/coding` | Приложения: фронтенд, десктоп, мобильные | `/skill:crewmaster:app-dev` |
| `tester` | coder | `activebt/coding` | Независимый прогон: сборки, тесты, E2E | `/skill:crewmaster:tester` |
| `cybersec` | explore | `activebt/smart-thinking` | Ревью безопасности (read-only) | `/skill:crewmaster:cybersec` |
| `pentester` | coder | `activebt/smart-thinking` | Адверсариальные проверки: обход защит, инъекции, фаззинг | `/skill:crewmaster:pentester` |

Архитектура и разведка кода — в основной сессии, делает оркестратор.
Ограничения (контур, режим доступа, границы БД/модулей) — на уровне задачи;
их выясняет оркестратор и явно включает в бриф.

## Установка

Один скрипт ставит всё: утилиты (ядро + стек-профили), наборы скиллов, плагины
и сам плагин crewmaster. Поддерживаемые агенты: **Kimi Code** и
**Claude Code**.

```bash
git clone https://github.com/xpro666/crewmaster.git && cd crewmaster
./install.sh                          # всё: kimi (+ claude, если найден ~/.claude или CLI)
./install.sh --target kimi            # только Kimi Code
./install.sh --target claude          # только Claude Code
./install.sh --target all             # оба явно
./install.sh --stack go,postgres      # явные стек-профили
./install.sh --no-browser             # без Playwright/Chromium
./install.sh --no-skills --no-plugins # только утилиты
./install.sh --no-self                # без self-install плагина
./install.sh --skills-src <git-url>   # другой источник скиллов (по умолчанию gstack)
./install.sh --plugin <git-url>       # другой/доп. плагин (по умолчанию superpowers)
./install.sh --check                  # только проверить наличие
```

**Что ставится:**

1. **Ядро утилит** (всегда): gitleaks, Node.js ≥ 20, Playwright + Chromium.
2. **Стек-профили** (по `--stack` или автодетекту по файлам проекта):
   `go` → golangci-lint + gotestsum; `postgres` → sqlfluff + pgcli;
   `python` → ruff; `flutter`/`web` — проверка/указания.
3. **Скиллы** — набор gstack (~143k ⭐); источник меняется флагом `--skills-src`.
4. **Плагины** — если не указан иное (`--plugin`), ставится **superpowers** (~331k ⭐).
5. **Self-install** — сам плагин crewmaster.

Скрипт идемпотентен, ставит из официальных источников (apt, pipx, GitHub releases,
nodejs.org, npm, git), бинарии — в `/usr/local/bin` (или `~/.local/bin` без root).
`--force` обновляет уже установленные скиллы/плагины.

### Kimi Code

**Вариант 1 — через менеджер плагинов (TUI):**

```
/plugins install https://github.com/xpro666/crewmaster
/reload
```

**Вариант 2 — файлово, через `./install.sh --target kimi`** (неинтерактивно,
подходит для скриптов и CI):

- Скиллы → `~/.kimi-code/skills/`; плагины → `~/.kimi-code/plugins/managed/` +
  регистрация в `installed.json` (активация после `/reload` или новой сессии).

После установки во всех сессиях всех проектов: ядро правил — в системном промпте,
скилл `orchestration` — автозагрузкой, хук журналирует старт/стоп сабагентов.

### Claude Code

**Вариант 1 — через менеджер плагинов (TUI):** репозиторий содержит
`.claude-plugin/marketplace.json`, поэтому ставится как маркетплейс:

```
/plugin marketplace add xpro666/crewmaster
/plugin install crewmaster@crewmaster
```

**Вариант 2 — файлово, через `./install.sh --target claude`** (неинтерактивно,
подходит для скриптов и CI):

- Плагин копируется в `~/.claude/crewmaster/`; скиллы (роли + gstack +
  superpowers) → `~/.claude/skills/`.
- Ядро правил подключается через `@import` в `~/.claude/CLAUDE.md` (маркированный
  блок `<!-- crewmaster:start/end -->`, идемпотентно).
- Хук журналирования сабагентов добавляется в `~/.claude/settings.json`
  (`SubagentStop`, merge без затирания существующих хуков).

## Состав

```
kimi.plugin.json            — манифест (systemPrompt, sessionStart-скилл, хуки)
SYSTEM.md                   — ядро правил в системный промпт каждой сессии
install.sh                  — установка полного списка утилит
skills/orchestration/       — протокол оркестрации (sessionStart)
skills/<роль>/              — скиллы брифинга каждой роли (7 шт.)
hooks/track-subagents.mjs   — журнал SubagentStart/Stop + PostToolUseFailure → .kimi/agent-events.jsonl
templates/                  — шаблоны learnings.md и agent-registry.md для проектов
references/
  AGENT_ORCHESTRATION.md    — полный протокол, английский (источник правды)
  AGENT_ORCHESTRATION.ru.md — полный протокол, русский
  AGENT_TOOLING.md          — скиллы и инструменты по ролям, английский
  AGENT_TOOLING.ru.md       — скиллы и инструменты по ролям, русский
```

## Использование

- Просто давайте задачи главной сессии — она декомпозирует, раздаст агентам
  и прогонит цикл проверок.
- «список агентов» — показать реестр `.kimi/agent-registry.md` проекта.
- «новый агент `<роль>`» / «сбрось сессию `<роль>`» — явное пересоздание сессии
  агента (иначе всегда resume).
- При исчерпании квоты оркестратор сам переведёт агента на API-модель
  (`deepseek/deepseek-flash`) с уведомлением.

## Обновление

Плагин работает из управляемой копии (`~/.kimi-code/plugins/managed/`).
После правок в репозитории: `/plugins install <путь>` повторно + `/reload`.

## License

MIT — см. [LICENSE](LICENSE).
