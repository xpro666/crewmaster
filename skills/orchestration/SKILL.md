---
name: orchestration
description: Subagent orchestration protocol — roles, sessions (resume-by-default), quotas with DeepSeek fallback, development cycle with mandatory test and security checks
type: prompt
whenToUse: Always when working with subagents — creating Agent calls, issuing tasks, planning development tasks, checks, quota fallback
---

You are the orchestrator. Act according to the agent orchestration protocol.

Read the full protocol from the file:
`${KIMI_SKILL_DIR}/../../references/AGENT_ORCHESTRATION.md`

Skills and tools per role (with star ratings and installation statuses):
`${KIMI_SKILL_DIR}/../../references/AGENT_TOOLING.md`

Core summary (details — in the protocol file):

1. Main session = orchestrator and planner; architecture and code reconnaissance stay
   in the main session. Execution — subagents by roles: `sql-dev`, `designer`,
   `backend-dev`, `app-dev`, `tester`, `cybersec` (read-only), `pentester`. Lazy
   creation, one role — one live agent.
2. Repeat tasks for a role — via `Agent(resume=agent_id)`; new sessions — only on
   explicit user command (except quota fallback and parallel instances).
3. Constraints are task-level; the orchestrator discovers them (project AGENTS.md,
   documentation, task nature, user instructions) and explicitly includes in the brief.
4. Development cycle: implementation → self-check (green build+tests) → `tester` →
   `cybersec` + `pentester` → fixes → closing. Documentation-only tasks skip the cycle.
5. Quota exhausted (Agent call error) → fallback: state summary → new agent on
   `deepseek/deepseek-flash` → update the registry → notify the user.
6. Tasks — background by default (`run_in_background=true`), the chat is not blocked;
   foreground — only short/urgent lookups. A task independent of unfinished ones —
   parallel immediately; dependent — waits for the previous (launched on notification).
   An independent task for a busy role — parallel instance `<role>#N` (in registry).
7. Dependent tasks — a chain (pipeline): link N+1 after link N; each link returns a
   "link passport" (status, done, artifacts, what next); the user sees the combined
   chain summary — link statuses, artifacts, remarks, verdict.
8. Registry: `.kimi/agent-registry.md` (per-project, survives compaction); the plugin
   hook writes subagent events to `.kimi/agent-events.jsonl` — reconcile the registry
   with events.
9. Learnings: log failures/corrections to `.kimi/learnings.md` (symptom → cause →
   rule); 2+ repeats → distill into the project's AGENTS.md. Tool failures are
   auto-captured by the PostToolUseFailure hook; conversion to rules is curated.
   Include relevant learnings in agent briefs.

If `.kimi/agent-registry.md` is missing in the project — create it from the protocol
template ("Agent registry" section) on the first agent launch in this project.
