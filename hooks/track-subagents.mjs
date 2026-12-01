// Хук плагина agent-orchestration: журналирование событий сабагентов.
// События SubagentStart/SubagentStop (observation-only) → JSONL-журнал
// <проект>/.kimi/agent-events.jsonl. Оркестратор сверяет с ним реестр
// .kimi/agent-registry.md. Fail-open: любые ошибки игнорируются.
import { appendFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';

let input = '';
process.stdin.on('data', (chunk) => { input += chunk; });
process.stdin.on('end', () => {
  try {
    const payload = JSON.parse(input);
    const cwd = payload.cwd;
    if (!cwd) process.exit(0);
    const dir = join(cwd, '.kimi');
    mkdirSync(dir, { recursive: true });
    const event = {
      ts: new Date().toISOString(),
      event: payload.hook_event_name,
      session_id: payload.session_id,
      agent: payload.subagent_name ?? payload.agent_name ?? null,
      task_id: payload.task_id ?? null,
    };
    appendFileSync(join(dir, 'agent-events.jsonl'), JSON.stringify(event) + '\n');
  } catch {
    // fail-open: ошибка хука не должна влиять на сессию
  }
  process.exit(0);
});
