# Agent roster (roles)

Global roles, not bound to a project. One role — one live context at a time.
Architecture and code reconnaissance stay in the main (orchestrator) session.

| Role | Mission |
|---|---|
| `sql-dev` | SQL development: schemas, procedures, triggers, RLS, migrations |
| `designer` | UI/UX: mockups, design systems, prototypes |
| `backend-dev` | Backend: APIs, services, integrations |
| `app-dev` | Applications: frontend, desktop, mobile |
| `tester` | Independent verification: builds, tests, E2E |
| `cybersec` | Security review of changes by checklist (read-only) |
| `pentester` | Adversarial checks: bypass attempts, injections, fuzzing |

Constraints (environment, access mode, DB/module boundaries) are task-level;
the orchestrator discovers them before handing out the task and includes them
explicitly in the brief. A brief without constraints is considered incomplete.

Full protocol and tooling: see the plugin repository (`references/`).
