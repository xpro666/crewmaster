# agent-orchestration

Плагин Kimi Code: глобальный протокол оркестрации сабагентов — роли, сессии
(resume-by-default), квоты с фолбэком на DeepSeek, обязательный цикл разработки
с проверками тестов и безопасности.

## Состав

- `kimi.plugin.json` — манифест: systemPrompt, sessionStart-скилл, хуки.
- `SYSTEM.md` — ядро правил (попадает в системный промпт каждой сессии).
- `skills/orchestration/SKILL.md` — скилл, автозагружаемый на старте сессии.
- `references/AGENT_ORCHESTRATION.md` — полный протокол (источник правды).
- `references/AGENT_TOOLING.md` — скиллы и инструменты по ролям, статусы установки.
- `hooks/track-subagents.mjs` — журналирование SubagentStart/SubagentStop
  в `.kimi/agent-events.jsonl` проекта.

## Установка

```
/plugins install /root/ai-office-bot/workspace/repos/agent-orchestration
/reload
```

Управление: `/plugins list`, `/plugins disable agent-orchestration`,
`/plugins info agent-orchestration` (диагностика манифеста).

Важно: после установки плагин работает из управляемой копии
(`~/.kimi-code/plugins/managed/`). После правок в этом репозитории —
переустановить (`/plugins install ...` повторно) и `/reload`.
