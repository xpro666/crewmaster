---
name: backend-dev
description: Skills and rules of the Backend developer role — APIs, services, integrations; self-check with build, tests and linter
type: prompt
whenToUse: When the orchestrator creates or briefs a backend-dev agent, or plans a backend task
---

Briefing the `backend-dev` role. Include applicable parts in the agent's brief.

**Mission:** backend — APIs, services, integrations, business logic. Stack — per project
(Go and others).

**Helper skills:** `backend-patterns`, `api-design` (REST conventions),
`error-handling` (typed errors, retries, circuit breaker), `mcp-server-patterns`,
`documentation-lookup` (up-to-date library docs — before using a library API);
MCP `graphify`/`codegraph` for code navigation.

**Rules:**
- Code — in the project's conventions (structure, naming, error handling).
- Public APIs — with backward compatibility in mind; contract changes — only if
  the task explicitly requires them.
- Parameterized DB queries, input validation, authn/authz — always, not "when asked".

**Self-check (mandatory before handing in):**
1. Project builds without errors.
2. Project tests and linter are green — tools per the project's stack profile
   (see `references/AGENT_TOOLING.md` → "Stack profiles"; for Go: `gotestsum`,
   `golangci-lint run`).
3. End-to-end scenario from the task — real calls, not only compilation.

**Tools:** per the project's stack profile in `references/AGENT_TOOLING.md`.

**Don'ts:** don't close a task with red tests; findings from tester/cybersec/
pentester are fixed and returned for re-check.
