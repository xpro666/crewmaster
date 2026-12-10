# Skills and tools by agent role

**Global document, project-independent.** Lives in the `crewmaster` plugin
(`references/AGENT_TOOLING.md`). Analysis of useful skills (already installed) and
external tools for each role from `references/AGENT_ORCHESTRATION.md` (same plugin).
GitHub stars — as of 2026-12-01 (GitHub API). Russian version: `AGENT_TOOLING.ru.md`.

Usage: when creating an agent (or issuing a task via `resume`) the orchestrator
points out role-relevant skills and tools from the role's table in the brief.

## Summary: top picks per role

| Role | Installed skills (key) | External top by stars |
|---|---|---|
| `sql-dev` | supabase | postgres 23k, pgcli 13k, sqlfluff 10k |
| `designer` | impeccable, ui-ux-pro-max, gsap-*, diagram | excalidraw 137k, tailwind 99k, storybook 92k |
| `backend-dev` | backend-patterns, api-design, error-handling | gin 90k, testify 26k, grpc-go 23k |
| `app-dev` | frontend-patterns, ui-ux-pro-max, ios-*, windows-desktop-e2e | react 253k, flutter 182k, vite 84k |
| `tester` | tdd-workflow, e2e-testing, browser-qa, ai-regression-testing | playwright 101k, cypress 51k, k6 32k |
| `cybersec` | security-review, security-audit, production-audit | trivy 40k, gitleaks 31k, semgrep 18k |
| `pentester` | security-review + the whole `rea` MCP (frida/gdb/rizin/adb) | metasploit 40k, sqlmap 39k, nuclei 33k |

Cross-cutting: the superpowers skills framework (⭐ 331k), MCP `memory` (notes
between sessions), MCP `graphify`/`codegraph` (code navigation — mainly for the
orchestrator).

## Skill packs and plugins

The skills mentioned in this document (`impeccable`, `tdd-workflow`,
`security-review`, `gsap-*` and others) and plugins are installed by the same
`install.sh`:

- **Skills** — the gstack pack (`github.com/garrytan/gstack`, ~143k ⭐) is copied to
  the agent's skills directory; another source via `--skills-src <git-url>`.
- **Plugins** — by default **superpowers** (`github.com/obra/superpowers`, ~331k ⭐)
  unless another is specified via `--plugin <git-url>` (repeatable). For Kimi Code
  the plugin is registered in `~/.kimi-code/plugins/installed.json` and activates
  after `/reload` or a new session; for Claude Code plugins are installed as skill
  packs (non-interactive), with the full plugin installation available via `/plugin`
  in the TUI.

Additionally installed packs (2026-12-10):

- **`anthropics/skills`** — official Anthropic pack (19 skills): `pdf`, `docx`,
  `pptx`, `xlsx` (office documents), `frontend-design`, `canvas-design`,
  `theme-factory`, `brand-guidelines`, `algorithmic-art`, `mcp-builder`,
  `skill-creator`, `web-artifacts-builder`, `webapp-testing`, `claude-api`,
  `slack-gif-creator`, `internal-comms`, `doc-coauthoring`, `academy-guide`,
  `discernment-nudge`.
- **`nextlevelbuilder/ui-ux-pro-max-skill`** — `ui-ux-pro-max` + pack (`brand`,
  `design`, `design-system`, `ui-styling`, `banner-design`, `slides`).
- **`pbakaus/impeccable`** — upstream of the `impeccable` skill (replaced the
  gstack copy).
- **`Nutlope/hallmark`** — `hallmark` (websites that look designed).
- **`Manavarya09/design-extract`** — `extract-design` (URL → design tokens/themes).

## `sql-dev` — SQL developer

**Installed:**
- Skill `supabase:supabase` — schema and function verification, SQLSTATE diagnostics.
  Applicable if Supabase appears in the environment; for standalone PostgreSQL — partially.
- The current project's DB utilities (from its `AGENTS.md`, mandatory in the brief) —
  the orchestrator lists them in the agent's brief per project.

**External tools:**

| Tool | ⭐ | Purpose |
|---|---:|---|
| `postgres/postgres` | 23 022 | DBMS sources/docs — behavior reference |
| `dbcli/pgcli` | 13 464 | CLI with autocompletion — manual query debugging |
| `sqlfluff/sqlfluff` | 10 039 | SQL linter (style, errors) — cycle self-check |
| `crystaldba/postgres-mcp` | 3 511 | PostgreSQL MCP server (analysis, EXPLAIN) — install candidate |

## `designer` — Designer

**Installed:** skills `impeccable` (interface audit/polish, upstream
`pbakaus/impeccable`), `ui-ux-pro-max` (design intelligence: styles, palettes, font
pairings, UX guidelines — upstream `nextlevelbuilder/ui-ux-pro-max-skill`, plus its
pack: `brand`, `design`, `design-system`, `ui-styling`, `banner-design`, `slides`),
`hallmark` (websites that look designed, not generated — `Nutlope/hallmark`),
`extract-design` (design language extraction from any URL: tokens, Tailwind/React/
Figma themes — `Manavarya09/design-extract`), `frontend-design`, `canvas-design`,
`theme-factory`, `brand-guidelines`, `design-consultation`, `design-html`,
`design-motion`, `design-review`, `design-shotgun`, `design-taste-frontend`,
`diagram` (excalidraw diagrams), `frontend-slides`, the `gsap-*` family
(animations: core/react/scrolltrigger/timeline and others), MCP `vision`
(describe_image — screenshot analysis), `browse`/`open-gstack-browser` (browser
preview).

**External tools:**

| Tool | ⭐ | Purpose |
|---|---:|---|
| `excalidraw/excalidraw` | 136 672 | Diagrams/sketches (supported by the `diagram` skill) |
| `tailwindlabs/tailwindcss` | 99 048 | CSS framework for prototypes |
| `storybookjs/storybook` | 91 833 | Component catalog, isolated UI development |
| `GLips/Figma-Context-MCP` | 16 354 | Figma MCP — candidate if Figma appears in the process |

## `backend-dev` — Backend developer

**Installed:** skills `backend-patterns`, `api-design` (REST conventions),
`error-handling` (typed errors, retries, circuit breaker), `mcp-server-patterns`,
`documentation-lookup` (up-to-date library docs), `tdd-workflow`; MCP `graphify`/
`codegraph` (code navigation), MCP `memory`.

**External tools (example: Go stack):**

| Tool | ⭐ | Purpose |
|---|---:|---|
| `gin-gonic/gin` | 89 645 | HTTP framework (if lightweight REST is needed) |
| `stretchr/testify` | 26 270 | Assertions/mocks in tests — the standard |
| `grpc/grpc-go` | 23 135 | gRPC services |
| `golangci/golangci-lint` | 19 563 | Linter — cycle self-check |
| `golang-migrate/migrate` | 19 123 | DB migrations from Go services |

## `app-dev` — Application developer

**Installed:** skills `frontend-patterns`, `ui-ux-pro-max`, the `gsap-*` family,
`ios-fix`/`ios-qa`/`ios-design-review`/`ios-clean`/`ios-sync` (iOS line),
`windows-desktop-e2e` (pywinauto — Windows desktop E2E), `nextjs-turbopack`,
`design-taste-frontend`; MCP `vision` (screen screenshots).

**External tools:**

| Tool | ⭐ | Purpose |
|---|---:|---|
| `facebook/react` | 253 007 | Web frontend (if a web stack appears) |
| `flutter/flutter` | 181 512 | Cross-platform UI (front/desktop/mobile) — `flutter test` in the cycle |
| `vitejs/vite` | 84 252 | Web frontend build |
| `microsoft/playwright` | 101 491 | E2E for the web part (shared with `tester`) |

## `tester` — Tester

**Installed:** skills `tdd-workflow` / `test-driven-development`, `e2e-testing`
(Playwright templates, Page Object), `browser-qa` (post-deploy UI checks),
`ai-regression-testing`, `qa` / `qa-only`, `test-audit`, `verification-loop`,
`verification-before-completion`; MCP `stands` (stand management: `stand_create`,
`stand_run`, `stand_status`) and `rea` capture scenarios (UI session recording).

**Stand infrastructure:** if the environment has stands with web access (e.g.,
noVNC), `tester` can drive a browser against them via Playwright: stand UI, web
interfaces, visual checks with screenshots (analysis — MCP `vision`). Stand
addresses and credentials are passed by the orchestrator in the brief per task.

**External tools:**

| Tool | ⭐ | Purpose |
|---|---:|---|
| `microsoft/playwright` | 101 491 | Browser E2E — primary choice |
| `cypress-io/cypress` | 51 059 | Playwright alternative for web |
| `grafana/k6` | 32 450 | API load testing |
| `gotestyourself/gotestsum` | 2 743 | Readable `go test` output, junit reports |

## `cybersec` — Cybersec

**Installed:** skills `security-review` (checklist for auth, input, secrets,
payments), `security-audit` (infrastructure audit: secrets, tokens, PostgreSQL,
Docker, SSH), `production-audit` (production readiness from local evidence), `cso`.

**External tools:**

| Tool | ⭐ | Purpose |
|---|---:|---|
| `aquasecurity/trivy` | 39 932 | Vulnerability scanner for dependencies/images/configs |
| `gitleaks/gitleaks` | 31 468 | Secret search in git history and code |
| `semgrep/semgrep` | 18 112 | SAST by rules (Go, SQL injections, Dart) |
| `zaproxy/zaproxy` | 16 339 | OWASP ZAP — DAST for API/web |
| `securego/gosec` | 9 031 | Go security static analysis |

## `pentester` — Pentester

**Installed:** MCP `rea` — a full reverse-engineering and dynamic analysis kit:
frida (`instrument_with_frida`, `load_frida_script`, `observe_native_calls`),
gdb/rizin sessions, adb (mobile packages, logcat), decompilation, xrefs,
application version comparison. Skills `security-review`, `cso`.

**External tools:**

| Tool | ⭐ | Purpose |
|---|---:|---|
| `rapid7/metasploit-framework` | 39 724 | Exploitation, vulnerability verification |
| `sqlmapproject/sqlmap` | 39 098 | SQL injections — direct check of project procedures/APIs |
| `projectdiscovery/nuclei` | 33 481 | Template scanning (API, misconfig) |
| `frida/frida` | 23 098 | Dynamic instrumentation (via MCP `rea`) |
| `ffuf/ffuf` | 17 144 | Web endpoint fuzzing |
| `nmap/nmap` | 14 159 | Environment network scanning |
| `rizinorg/rizin` | 4 266 | Binary reversing (via MCP `rea`) |

## Gaps and candidates for enhancement

- **PostgreSQL MCP** (`crystaldba/postgres-mcp`, 3.5k) — gives `sql-dev` and
  `cybersec` structured access to schema/EXPLAIN without custom wrappers. Candidate #1.
- **Figma MCP** (16k) — relevant only if Figma appears in the process.
- Load testing (`k6`, 32k) — appears in the `tester` brief only for performance tasks.

## Required utilities

Automatic installation — via `install.sh` from the plugin root: core always,
stack profiles via `--stack` or autodetect (go.mod → go, pubspec.yaml → flutter,
package.json → web, requirements.txt/pyproject.toml → python, *.sql/migrations →
postgres). Skills (default gstack) and plugins (default superpowers) — by the same
script. Idempotent, official sources.

**Core (any stack, in every development cycle):**

| Utility | Role | Purpose |
|---|---|---|
| `gitleaks` | `cybersec` | Secret search in code and git history |
| Node.js ≥ 20 + `playwright` | `tester`, `app-dev`, `designer` | Browser E2E, screenshots, visual UI checks |

**Stack profiles:**

| Stack | Utilities | Roles |
|---|---|---|
| `go` | golangci-lint (linter, includes gosec), gotestsum (test reports) | `backend-dev`, `tester` |
| `postgres` | sqlfluff (SQL linter), pgcli (interactive debugging) | `sql-dev` |
| `python` | ruff (linter) | `backend-dev`, `app-dev` |
| `flutter` | flutter SDK — not installed by the script, presence check only | `app-dev` |
| `web` | linters/test runners — into the project itself (package.json), not global | `app-dev`, `tester` |

**Optional (on task demand):**

| Utility | Role | When | Installation |
|---|---|---|---|
| `semgrep` | `cybersec` | SAST for languages outside the stack linter's coverage | `pipx install semgrep` |
| `nmap`, `sqlmap` | `pentester` | First pentest task on the environment | apt / official sources |
| `ffuf`, `nuclei` | `pentester` | Web fuzzing, template checks | `go install` |
| `trivy` | `cybersec` | Scanning images/dependencies when CI/docker exists | GitHub releases |
| `k6` | `tester` | Load testing | `go install go.k6.io/k6@latest` |

**Deliberately excluded:** `gosec` separately (already in golangci-lint),
`metasploit`/`ZAP` (heavy — their place is a dedicated stand), Figma MCP (needed
only with Figma).

Installation principles: official sources only (GitHub releases, pipx, apt,
go install, nodejs.org); pentest tools — minimal set on the work machine, heavy
ones on a stand.

Task-level constraints apply to tools as well: `pentester`/`cybersec` use active
scanners (sqlmap, nuclei, ZAP) only within the environment and access mode
specified by the orchestrator in the brief.
