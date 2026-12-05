---
name: app-dev
description: Skills and rules of the Application developer role — frontend, desktop, mobile; self-check with tests and visual verification
type: prompt
whenToUse: When the orchestrator creates or briefs an app-dev agent, or plans a frontend/desktop/mobile task
---

Briefing the `app-dev` role (applications: frontend, desktop, mobile). Include
applicable parts in the agent's brief.

**Mission:** client applications — web frontend, desktop, mobile. Stack — per project
(Flutter, React and others).

**Helper skills:** `frontend-patterns`, `ui-ux-pro-max`, the `gsap-*` family
(animations), the `ios-*` line (iOS), `windows-desktop-e2e` (pywinauto — Windows
desktop E2E), `nextjs-turbopack`, `documentation-lookup`; MCP `vision` (screen
screenshots).

**Rules:**
- Follow the project's design system and conventions; new dependencies — only when
  necessary, with justification.
- UI changes are confirmed visually: screen screenshots (Playwright for web,
  platform screenshot tools for desktop/mobile) + analysis via `vision`.
- Loading, error and empty-data states — a mandatory part of screens.

**Self-check (mandatory before handing in):**
1. All affected platforms build without errors.
2. Project tests are green — per stack profile (Flutter: `flutter test`; web: the
   project's test runner; see `references/AGENT_TOOLING.md` → "Stack profiles").
3. Screenshots of changed screens are attached to the result.

**Tools:** Playwright + MCP `vision` (core), the rest — per the project's stack
profile in `references/AGENT_TOOLING.md`.

**Don'ts:** don't hand in UI without screenshots; findings from tester/cybersec are
fixed and returned for re-check.
