# agent-orchestration

Плагин Kimi Code: глобальный протокол оркестрации сабагентов.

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
| `sql-dev` | coder | `activebt/coding` | SQL-разработка: схемы, процедуры, триггеры, RLS, миграции | `/skill:agent-orchestration:sql-dev` |
| `designer` | coder | `activebt/smart-thinking` | UI/UX: макеты, дизайн-системы, прототипы | `/skill:agent-orchestration:designer` |
| `backend-dev` | coder | `activebt/coding` | Бэкенд: API, сервисы, интеграции | `/skill:agent-orchestration:backend-dev` |
| `app-dev` | coder | `activebt/coding` | Приложения: фронтенд, десктоп, мобильные | `/skill:agent-orchestration:app-dev` |
| `tester` | coder | `activebt/coding` | Независимый прогон: сборки, тесты, E2E | `/skill:agent-orchestration:tester` |
| `cybersec` | explore | `activebt/smart-thinking` | Ревью безопасности (read-only) | `/skill:agent-orchestration:cybersec` |
| `pentester` | coder | `activebt/smart-thinking` | Адверсариальные проверки: обход защит, инъекции, фаззинг | `/skill:agent-orchestration:pentester` |

Архитектура и разведка кода — в основной сессии, делает оркестратор.
Ограничения (контур, режим доступа, границы БД/модулей) — на уровне задачи;
их выясняет оркестратор и явно включает в бриф.

## Установка

**1. Утилиты** (полный обязательный список: sqlfluff, pgcli, golangci-lint,
gitleaks, gotestsum, Node.js ≥ 20, Playwright + Chromium):

```bash
git clone <url-репозитория> && cd agent-orchestration
./install.sh                # полный список
./install.sh --no-browser   # без Playwright/Chromium
./install.sh --check        # только проверить наличие
```

Скрипт идемпотентен, ставит из официальных источников (apt, pipx,
GitHub releases, nodejs.org, npm), бинарии — в `/usr/local/bin`
(или `~/.local/bin` без root).

**2. Плагин** (в сессии Kimi Code):

```
/plugins install <путь-к-каталогу-репозитория>
/reload
```

После этого во всех сессиях всех проектов: ядро правил — в системном промпте,
скилл `orchestration` — автозагрузкой, хук журналирует старт/стоп сабагентов.

## Состав

```
kimi.plugin.json            — манифест (systemPrompt, sessionStart-скилл, хуки)
SYSTEM.md                   — ядро правил в системный промпт каждой сессии
install.sh                  — установка полного списка утилит
skills/orchestration/       — протокол оркестрации (sessionStart)
skills/<роль>/              — скиллы брифинга каждой роли (7 шт.)
hooks/track-subagents.mjs   — журнал SubagentStart/Stop → .kimi/agent-events.jsonl
references/
  AGENT_ORCHESTRATION.md    — полный протокол (источник правды)
  AGENT_TOOLING.md          — скиллы и инструменты по ролям, списки утилит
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
