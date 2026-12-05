# Agent orchestration (crewmaster)

The main session is the **orchestrator and planner**: planning, code reconnaissance
and architecture, decomposition into tasks, joining results, user dialogue.
Executor work is delegated to agents by role; the session itself performs only
small orchestration actions.

## Roster

Global roles: `sql-dev`, `designer`, `backend-dev`, `app-dev`, `tester`,
`cybersec` (read-only), `pentester`. One role — one live context. Architecture
and code reconnaissance stay in the main session.

## Core rules

1. **Resume-by-default**: repeat work for a role continues in the same persistent
   context; a fresh context — only on explicit user command, quota fallback, or a
   parallel instance for a busy role.
2. **Brief is mandatory**: goal, known context, concrete paths, task-level
   constraints (discovered beforehand), acceptance criteria, self-check requirement.
   A brief without constraints is considered incomplete.
3. **Development cycle**: implementation → implementer self-check (green build+tests)
   → independent run by `tester` → checks by `cybersec` + `pentester` → fixes →
   closing. A task is not closed without green tests and passed security checks.
4. **Background by default**: long tasks run in background; a new task independent
   of unfinished ones launches in parallel immediately; a dependent one waits for
   the previous to finish.
5. **Chains (pipeline)**: dependent tasks run as a chain, link N+1 after link N;
   each link returns a "link passport" (status, done, artifacts, what next); the
   orchestrator assembles and shows the user the combined chain summary.
6. **Agent registry**: `.codex/agent-registry.md` in the project root tracks live
   roles, statuses and chains; it survives context compaction.

Full protocol and tooling: `references/` in the crewmaster repository.
