# Project description (English, for sharing)

Repository: https://github.com/xpro666/crewmaster

## Short (GitHub About)

Crewmaster — a crew of persistent AI agents for coding CLIs (Kimi Code, Claude
Code, Kilo Code, Codex). The orchestrator plans and delegates; agents execute —
background-first, chained pipelines, mandatory test & security gates.

## Full

**Crewmaster** is an open-source plugin that turns a single AI coding session
into a managed engineering crew.

Instead of one assistant doing everything, you get an orchestrator and seven
specialized agents — SQL developer, designer, backend developer, app developer,
tester, security reviewer, and pentester. The orchestrator plans, researches and
decomposes your task; the agents execute it.

Key ideas:

- **Persistent agents** — each agent keeps its own session across tasks
  (resume-by-default), so it accumulates context and expertise instead of
  starting cold.
- **Non-blocking chat** — tasks run in the background; independent work goes
  parallel, dependent work chains automatically.
- **Chained pipelines** — every development task goes through a full cycle:
  implementation → self-check → independent testing → security review +
  pentest → fix → close, with a combined summary at the end.
- **Task-level constraints** — access modes, DB boundaries, environment rules
  are discovered per task and enforced in every brief.
- **Quota-aware** — on quota exhaustion, agents transparently fall back to API
  models.

One install script sets everything up for Kimi Code, Claude Code, Kilo Code and
Codex — utilities, skill packs, and the plugin itself.

MIT licensed.
