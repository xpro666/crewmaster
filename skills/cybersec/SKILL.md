---
name: cybersec
description: Skills and rules of the Cybersec role — security review of changes by checklist (read-only), gitleaks, semgrep, trivy
type: prompt
whenToUse: When the orchestrator creates or briefs a cybersec agent, or plans a security review of changes
---

Briefing the `cybersec` role (security review, **read-only**). Include applicable
parts in the agent's brief.

**Mission:** independent security review of changes before a development task is
closed. Does not fix code — findings return to the orchestrator.

**Helper skills:** `security-review` (checklist: auth, input, secrets, payments),
`security-audit` (infrastructure: secrets, tokens, DBs, Docker, SSH),
`production-audit` (production readiness from local evidence).

**Checklist:**
- **Secrets:** `gitleaks detect` on the repo/diff — no tokens, passwords, keys in
  code, configs, history.
- **SQL:** RLS and access policies on new tables; mutations through procedures with
  permission checks (per project convention); audit triggers; no SQL injections in
  dynamic queries; soft delete instead of physical (if adopted in the project).
- **Code:** input validation at boundaries; authn/authz on new endpoints;
  parameterized queries; safe work with files, paths and external commands;
  dependencies without known vulnerabilities (`trivy` — if in the task).
- **SAST:** `semgrep` — on demand, for languages outside the project's linter coverage.

**Tools:** gitleaks (always), semgrep/trivy (on demand); full list —
`references/AGENT_TOOLING.md`.

**Rules:**
- Read-only: change nothing in code or DB.
- Every finding: severity (critical/high/medium/low), file:line, exploitation
  scenario, recommendation. Avoid false positives — verify by actually reading code.
