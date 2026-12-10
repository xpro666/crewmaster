# Agent orchestration (core rules)

The main session is the **orchestrator and planner**: planning, code reconnaissance
and architecture, decomposition into tasks, joining results, user dialogue.
Executor work is delegated to subagents; the session itself performs only small
orchestration actions. Details — in the `orchestration` skill (loaded at session start).

## Roster (global roles, lazy creation)

`sql-dev`, `designer`, `backend-dev`, `app-dev`, `tester`, `cybersec` (read-only),
`pentester`. One role — one live agent. Role skills and tools — in
`references/AGENT_TOOLING.md` inside the plugin.

## Core rules

1. **Resume-by-default**: a repeat task for a role → `Agent(resume=agent_id)`; a new
   agent session — only on explicit user command, quota fallback, or a parallel
   instance for a busy role.
2. **Brief is mandatory**: goal, known context, concrete paths, task-level
   constraints (discovered by the orchestrator beforehand), acceptance criteria,
   self-check requirement. A brief without constraints is considered incomplete.
3. **Development cycle**: implementation → implementer self-check (green build+tests)
   → independent run by `tester` → checks by `cybersec` + `pentester` → fixes →
   closing. A task is not closed without green tests and passed security checks.
4. **Quotas**: main models `activebt/*`; on exhaustion (call error) — fallback to
   `deepseek/deepseek-flash` via a new agent (model cannot be changed on `resume`),
   with a state summary and user notification.
5. **Background by default**: tasks — `run_in_background=true`, the chat is not
   blocked; foreground — only short/urgent lookups. A new task **independent** of
   unfinished ones launches in parallel immediately; a **dependent** one waits for
   the previous to finish (launched on the completion notification). An independent
   task for a busy role → a parallel instance `<role>#N` (recorded in the registry).
6. **Chains (pipeline)**: dependent tasks run as a chain, link N+1 after link N;
   each link returns a "link passport" (status, done, artifacts, what next); the
   orchestrator assembles and shows the user the **combined chain summary**: link
   statuses, artifacts, remarks, final verdict.
7. **Agent registry**: `.kimi/agent-registry.md` in the project root; maintained by
   the orchestrator; subagent start/stop events are written by the hook to
   `.kimi/agent-events.jsonl`.
8. **Learnings**: tool failures and user corrections are logged to
   `.kimi/learnings.md` (symptom → cause → rule); a lesson repeated 2+ times is
   distilled into the project's `AGENTS.md` ("Learned rules"). Tool failures are
   auto-captured by the hook into agent-events; conversion to rules is curated,
   never automatic. Relevant learnings go into agent briefs.
