# crewmaster

**Repository:** https://github.com/xpro666/crewmaster · **License:** MIT

> **Русская документация: [README.ru.md](README.ru.md)** — протокол: `references/AGENT_ORCHESTRATION.ru.md`, `references/AGENT_TOOLING.ru.md`

**A crew of persistent AI agents for Kimi Code and Claude Code.** The orchestrator
plans and delegates; agents execute: background-first runs without blocking the chat,
chained task pipelines with a combined summary, and mandatory test & security gates
in every development cycle.

The main session is the orchestrator and planner; execution is delegated to a roster
of universal agents with persistent sessions (resume-by-default), quota-aware
fallback to API models, and a mandatory review cycle (tests + security) for every
development task.

## Agent roster

Global roles, not bound to any project. Created lazily — on the first task of each
kind. One role — one live agent: repeat tasks go through `Agent(resume=agent_id)`,
so the agent accumulates context across its tasks.

| Role | Type | Model | Mission | Briefing skill |
|---|---|---|---|---|
| `sql-dev` | coder | `activebt/coding` | SQL development: schemas, procedures, triggers, RLS, migrations | `/skill:crewmaster:sql-dev` |
| `designer` | coder | `activebt/smart-thinking` | UI/UX: mockups, design systems, prototypes | `/skill:crewmaster:designer` |
| `backend-dev` | coder | `activebt/coding` | Backend: APIs, services, integrations | `/skill:crewmaster:backend-dev` |
| `app-dev` | coder | `activebt/coding` | Applications: frontend, desktop, mobile | `/skill:crewmaster:app-dev` |
| `tester` | coder | `activebt/coding` | Independent verification: builds, tests, E2E | `/skill:crewmaster:tester` |
| `cybersec` | explore | `activebt/smart-thinking` | Security review (read-only) | `/skill:crewmaster:cybersec` |
| `pentester` | coder | `activebt/smart-thinking` | Adversarial checks: bypass attempts, injections, fuzzing | `/skill:crewmaster:pentester` |

Architecture and code reconnaissance are done by the orchestrator in the main
session. Constraints (environment, access mode, DB/module boundaries) are
task-level; the orchestrator discovers them and includes them explicitly in the brief.

## Installation

One script installs everything: utilities (core + stack profiles), skill packs,
plugins, and the crewmaster plugin itself. Supported agents: **Kimi Code** and
**Claude Code**.

```bash
git clone https://github.com/xpro666/crewmaster.git && cd crewmaster
./install.sh                          # everything: kimi (+ claude if ~/.claude or CLI found)
./install.sh --target kimi            # Kimi Code only
./install.sh --target claude          # Claude Code only
./install.sh --target all             # both, explicitly
./install.sh --stack go,postgres      # explicit stack profiles
./install.sh --no-browser             # skip Playwright/Chromium
./install.sh --no-skills --no-plugins # utilities only
./install.sh --no-self                # skip plugin self-install
./install.sh --skills-src <git-url>   # alternative skills source (default: gstack)
./install.sh --plugin <git-url>       # alternative/extra plugin (default: superpowers)
./install.sh --check                  # check only, install nothing
```

**What gets installed:**

1. **Core utilities** (always): gitleaks, Node.js ≥ 20, Playwright + Chromium.
2. **Stack profiles** (via `--stack` or autodetect from project files):
   `go` → golangci-lint + gotestsum; `postgres` → sqlfluff + pgcli;
   `python` → ruff; `flutter`/`web` — presence check/guidance.
3. **Skills** — the gstack pack (~143k ⭐); source is overridable via `--skills-src`.
4. **Plugins** — **superpowers** (~331k ⭐) unless overridden with `--plugin`.
5. **Self-install** — the crewmaster plugin itself.

The script is idempotent, uses official sources only (apt, pipx, GitHub releases,
nodejs.org, npm, git), and installs binaries to `/usr/local/bin`
(or `~/.local/bin` without root). `--force` updates already installed skills/plugins.

### Kimi Code

**Option 1 — plugin manager (TUI):**

```
/plugins install https://github.com/xpro666/crewmaster
/reload
```

**Option 2 — file-based, via `./install.sh --target kimi`** (non-interactive,
suitable for scripts and CI):

- Skills → `~/.kimi-code/skills/`; plugins → `~/.kimi-code/plugins/managed/` +
  registration in `installed.json` (activated after `/reload` or a new session).

After installation, in every session of every project: core rules are in the system
prompt, the `orchestration` skill auto-loads on session start, and a hook logs
subagent start/stop events.

### Claude Code

**Option 1 — plugin manager (TUI):** the repo contains
`.claude-plugin/marketplace.json`, so it installs as a marketplace:

```
/plugin marketplace add xpro666/crewmaster
/plugin install crewmaster@crewmaster
```

**Option 2 — file-based, via `./install.sh --target claude`** (non-interactive,
suitable for scripts and CI):

- The plugin is copied to `~/.claude/crewmaster/`; skills (roles + gstack +
  superpowers) → `~/.claude/skills/`.
- Core rules are linked via `@import` in `~/.claude/CLAUDE.md` (a marked block
  `<!-- crewmaster:start/end -->`, idempotent).
- The subagent logging hook is merged into `~/.claude/settings.json`
  (`SubagentStop`, without overwriting existing hooks).

### Kilo Code

- **Rules**: `.kilocode/rules/` (core protocol + roster) — `./install.sh --target kilo`
  copies them to `~/.kilocode/rules/` (global). Project-level alternative: copy
  `.kilocode/rules/` into the project root.
- **Custom modes**: `.kilocodemodes` — all 7 roles as Kilo Code modes (with
  `cybersec` restricted to read-only). Project-level by design: the installer
  copies it into the current project root when run from one (contains `.git`).

### Codex

- `./install.sh --target codex` merges the core protocol into
  `~/.codex/AGENTS.md` as a marked block (`<!-- crewmaster:start/end -->`,
  idempotent, other content untouched). Source text: `codex/AGENTS.md`.
- Project-level alternative: copy `codex/AGENTS.md` into a project root as
  `AGENTS.md`.

## Contents

```
kimi.plugin.json            — Kimi manifest (systemPrompt, sessionStart skill, hooks)
.claude-plugin/             — Claude manifest + marketplace.json
SYSTEM.md                   — core rules, injected into every session's system prompt
install.sh                  — installs the full required list (utils, skills, plugins)
skills/orchestration/       — orchestration protocol (sessionStart)
skills/<role>/              — briefing skill for each role (7 files)
hooks/track-subagents.mjs   — SubagentStart/Stop + PostToolUseFailure log → .kimi/agent-events.jsonl
templates/                  — learnings.md and agent-registry.md project templates
references/
  AGENT_ORCHESTRATION.md    — full protocol, English (source of truth)
  AGENT_ORCHESTRATION.ru.md — full protocol, Russian
  AGENT_TOOLING.md          — skills & tools per role, English
  AGENT_TOOLING.ru.md       — skills & tools per role, Russian
```

## Usage

- Just give tasks to the main session — it decomposes them, hands them to agents,
  and runs the verification cycle.
- "список агентов" (list agents) — show the `.kimi/agent-registry.md` registry.
- "новый агент `<role>`" / "сбрось сессию `<role>`" — explicitly recreate an agent's
  session (otherwise it is always resumed).
- On quota exhaustion the orchestrator moves the agent to an API model
  (`deepseek/deepseek-flash`) and notifies you.

## Updating

Kimi Code plugins run from a managed copy (`~/.kimi-code/plugins/managed/`).
After editing the repository: `./install.sh --force`, or `/plugins install` again + `/reload`,
or `./install.sh --force`.

## License

MIT — see [LICENSE](LICENSE).
