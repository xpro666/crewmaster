// crewmaster plugin hook: logs agent lifecycle events.
// SubagentStart/SubagentStop and PostToolUseFailure (auto-capture for learnings)
// → JSONL journal <project>/.kimi/agent-events.jsonl. The orchestrator reconciles
// the registry (.kimi/agent-registry.md) and converts failures into curated
// learnings (.kimi/learnings.md) — manually, never automatically.
// Fail-open: any errors are ignored.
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
    if (payload.hook_event_name === 'PostToolUseFailure') {
      event.event = 'tool-failure';
      event.tool = payload.tool_name ?? null;
      const err = payload.error ?? payload.tool_result_error ?? payload.message ?? null;
      if (err) event.error = String(err).slice(0, 300);
    }
    appendFileSync(join(dir, 'agent-events.jsonl'), JSON.stringify(event) + '\n');
  } catch {
    // fail-open: a hook error must not affect the session
  }
  process.exit(0);
});
