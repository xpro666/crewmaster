#!/usr/bin/env bash
# install.sh — installs everything required for the crewmaster plugin.
# Supported agents: Kimi Code and Claude Code.
#
# Parts:
#   1. Core utilities (always): gitleaks, Node.js >= 20, Playwright + Chromium.
#   2. Stack profiles (via --stack or autodetect): go, postgres, flutter, web, python.
#   3. Skill packs (default: gstack) — into the agent's skills directory.
#   4. Plugins (default: superpowers unless another is specified).
#   5. The crewmaster plugin itself (file-based self-install).
#
# Official sources only (apt, pipx, GitHub releases, nodejs.org, npm, git).
# Idempotent: already installed items are skipped (update with --force).
#
# Usage:
#   ./install.sh                          — everything: auto targets (kimi + claude if found)
#   ./install.sh --target kimi|claude|kilo|codex|all — explicit agent selection
#   ./install.sh --stack go,postgres      — explicit stack profiles
#   ./install.sh --no-browser             — skip Playwright/Chromium (saves ~150 MB)
#   ./install.sh --no-skills --no-plugins — utilities only
#   ./install.sh --skills-src <git-url>   — alternative skills source
#   ./install.sh --plugin <git-url>       — add a plugin (repeatable; overrides the default)
#   ./install.sh --force                  — update already installed items
#   ./install.sh --check                  — check only, install nothing
set -euo pipefail

# In some environments (cron, non-interactive shells) HOME is unset
: "${HOME:=$(getent passwd "$(id -u)" | cut -d: -f6)}"
export HOME

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WITH_BROWSER=1
WITH_SKILLS=1
WITH_PLUGINS=1
WITH_SELF=1
FORCE=0
CHECK_ONLY=0
TARGET="auto"
STACKS=""
SKILLS_SRC="https://github.com/garrytan/gstack"
PLUGIN_URLS=()

while [ $# -gt 0 ]; do
  case "$1" in
    --target)      TARGET="$2"; shift ;;
    --no-browser)  WITH_BROWSER=0 ;;
    --no-skills)   WITH_SKILLS=0 ;;
    --no-plugins)  WITH_PLUGINS=0 ;;
    --no-self)     WITH_SELF=0 ;;
    --force)       FORCE=1 ;;
    --check)       CHECK_ONLY=1 ;;
    --stack)       STACKS="$2"; shift ;;
    --skills-src)  SKILLS_SRC="$2"; shift ;;
    --plugin)      PLUGIN_URLS+=("$2"); shift ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
  shift
done
case "$TARGET" in kimi|claude|kilo|codex|all|auto) ;; *) echo "--target: kimi|claude|kilo|codex|all|auto" >&2; exit 1 ;; esac
# Default plugin when none is specified
if [ ${#PLUGIN_URLS[@]} -eq 0 ]; then
  PLUGIN_URLS+=("https://github.com/obra/superpowers")
fi

have() { command -v "$1" >/dev/null 2>&1; }
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
skip() { printf '    skip: %s\n' "$*"; }
warn() { printf '\033[1;33m    warning:\033[0m %s\n' "$*"; }

KIMI_HOME="${KIMI_CODE_HOME:-$HOME/.kimi-code}"
CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
KILO_HOME="${KILOCODE_HOME:-$HOME/.kilocode}"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"

# Resolve targets in auto mode
DO_KIMI=0; DO_CLAUDE=0; DO_KILO=0; DO_CODEX=0
case "$TARGET" in
  kimi)  DO_KIMI=1 ;;
  claude) DO_CLAUDE=1 ;;
  kilo)  DO_KILO=1 ;;
  codex) DO_CODEX=1 ;;
  all)   DO_KIMI=1; DO_CLAUDE=1; DO_KILO=1; DO_CODEX=1 ;;
  auto)
    DO_KIMI=1  # installer is part of the Kimi plugin; kimi is always installed
    { have claude || [ -d "$CLAUDE_HOME" ]; } && DO_CLAUDE=1
    { have kilo || [ -d "$KILO_HOME" ]; } && DO_KILO=1
    { have codex || [ -d "$CODEX_HOME" ]; } && DO_CODEX=1
    ;;
esac

# Binary directory: /usr/local/bin when writable, else ~/.local/bin
if [ -w /usr/local/bin ]; then BIN_DIR=/usr/local/bin; else BIN_DIR="$HOME/.local/bin"; mkdir -p "$BIN_DIR"; fi
SUDO=""; if [ "$(id -u)" -ne 0 ] && have sudo; then SUDO="sudo"; fi
export PIPX_BIN_DIR="$BIN_DIR"

gh_latest_tag() {
  curl -sSfL "https://api.github.com/repos/$1/releases/latest" | grep -oP '"tag_name":\s*"\K[^"]+'
}

install_gh_binary() { # repo asset_pattern(%TAG% = tag without leading v) binary_name
  local repo="$1" pattern="$2" name="$3" tag url tmp
  tag=$(gh_latest_tag "$repo")
  url="https://github.com/$repo/releases/download/$tag/${pattern//%TAG%/${tag#v}}"
  tmp=$(mktemp -d)
  curl -sSfL -o "$tmp/pkg" "$url"
  tar -xzf "$tmp/pkg" -C "$tmp" "$name" 2>/dev/null \
    || tar -xzf "$tmp/pkg" -C "$tmp" --wildcards "*/$name" --strip-components=1
  install -m 0755 "$tmp/$name" "$BIN_DIR/$name"
  rm -rf "$tmp"
  log "$name $tag → $BIN_DIR"
}

ensure_pipx() {
  have pipx && return 0
  log "installing pipx (apt)"
  $SUDO apt-get update -qq && $SUDO apt-get install -y pipx
  hash -r
}

install_sqlfluff()      { ensure_pipx; pipx install sqlfluff; }
install_pgcli()         { ensure_pipx; pipx install pgcli; }
install_ruff()          { ensure_pipx; pipx install ruff; }
install_golangci_lint() { install_gh_binary golangci/golangci-lint "golangci-lint-%TAG%-linux-amd64.tar.gz" golangci-lint; }
install_gitleaks()      { install_gh_binary gitleaks/gitleaks "gitleaks_%TAG%_linux_x64.tar.gz" gitleaks; }
install_gotestsum()     { install_gh_binary gotestyourself/gotestsum "gotestsum_%TAG%_linux_amd64.tar.gz" gotestsum; }

install_node20() {
  local v arch target
  v=$(curl -sSfL https://nodejs.org/dist/index.json | python3 -c \
      'import json,sys; print(next(x["version"] for x in json.load(sys.stdin) if x["lts"]))')
  arch=$(uname -m); [ "$arch" = "aarch64" ] && arch=arm64 || arch=x64
  if [ -w /usr/local ]; then target=/usr/local; else target="$HOME/.local"; mkdir -p "$target"; fi
  curl -sSfL "https://nodejs.org/dist/$v/node-$v-linux-$arch.tar.xz" | tar -xJ -C "$target" --strip-components=1
  hash -r
  log "node $(node -v) → $target"
}

install_playwright() {
  npm i -g playwright
  log "installing Chromium for Playwright"
  npx playwright install --with-deps chromium || npx playwright install chromium
}

step() { # cmd description install_fn
  if have "$1" && [ "$FORCE" = 0 ]; then
    skip "$2 ($($1 --version 2>/dev/null | head -1))"
  else
    log "installing: $2"; "$3"
  fi
}

# Installs a skill pack: clones the repo and copies directories with SKILL.md
# into the agent's skills dir. Skills source — repo root or a skills/ subdirectory.
install_skill_pack() { # git_url skills_dir
  local url="$1" dest="$2" tmp src n=0 d name
  tmp=$(mktemp -d)
  git clone -q --depth 1 "$url" "$tmp/pack"
  src="$tmp/pack"
  if ! find "$src" -maxdepth 2 -name SKILL.md | grep -q . && [ -d "$src/skills" ]; then
    src="$src/skills"
  fi
  mkdir -p "$dest"
  while IFS= read -r f; do
    d=$(dirname "$f"); name=$(basename "$d")
    if [ -d "$dest/$name" ] && [ "$FORCE" = 0 ]; then continue; fi
    rm -rf "$dest/$name"; cp -r "$d" "$dest/$name"
    n=$((n+1))
  done < <(find "$src" -mindepth 2 -maxdepth 2 -name SKILL.md)
  rm -rf "$tmp"
  log "skills installed/updated: $n → $dest (total: $(ls "$dest" | wc -l))"
}

# Installs a Kimi plugin from a git URL: managed copy + registration in installed.json
install_kimi_plugin() { # git_url
  local url="$1" tmp manifest pid dest
  tmp=$(mktemp -d)
  git clone -q --depth 1 "$url" "$tmp/plugin"
  manifest=""
  [ -f "$tmp/plugin/kimi.plugin.json" ] && manifest="$tmp/plugin/kimi.plugin.json"
  [ -f "$tmp/plugin/.kimi-plugin/plugin.json" ] && manifest="$tmp/plugin/.kimi-plugin/plugin.json"
  if [ -z "$manifest" ]; then
    warn "$url — not a Kimi plugin (no kimi.plugin.json / .kimi-plugin/plugin.json), skipped"
    rm -rf "$tmp"; return 0
  fi
  pid=$(python3 -c "import json;print(json.load(open('$manifest'))['name'])")
  dest="$KIMI_HOME/plugins/managed/$pid"
  if [ -d "$dest" ] && [ "$FORCE" = 0 ]; then
    skip "plugin $pid already installed"; rm -rf "$tmp"; return 0
  fi
  rm -rf "$dest"; mkdir -p "$dest"; cp -r "$tmp/plugin/." "$dest/"; rm -rf "$dest/.git"
  kimi_register_plugin "$pid" "$dest" "$url"
  rm -rf "$tmp"
  log "plugin $pid → $dest (enabled; activates after /reload or a new session)"
}

kimi_register_plugin() { # id root source
  python3 - "$KIMI_HOME/plugins/installed.json" "$1" "$2" "$3" <<'EOF'
import json, sys, datetime, os
path, pid, dest, url = sys.argv[1:5]
os.makedirs(os.path.dirname(path), exist_ok=True)
data = {"version": 1, "plugins": []}
if os.path.exists(path):
    data = json.load(open(path))
data["plugins"] = [p for p in data["plugins"] if p.get("id") != pid]
now = datetime.datetime.now(datetime.timezone.utc).isoformat()
data["plugins"].append({
    "id": pid, "root": dest, "source": "local-path", "origin": "manual",
    "enabled": True, "installedAt": now, "updatedAt": now, "originalSource": url,
})
json.dump(data, open(path, "w"), ensure_ascii=False, indent=2)
EOF
}

# ---------- check without installing ----------
if [ "$CHECK_ONLY" = 1 ]; then
  echo "Presence check:"
  for t in gitleaks sqlfluff pgcli golangci-lint gotestsum ruff node npm playwright flutter; do
    if have "$t"; then echo "  OK   $t — $($t --version 2>/dev/null | head -1)"; else echo "  MISSING  $t"; fi
  done
  echo "Kimi Code:   skills $(ls "$KIMI_HOME/skills" 2>/dev/null | wc -l); plugins: $(python3 -c "import json;print(', '.join(p['id'] for p in json.load(open('$KIMI_HOME/plugins/installed.json'))['plugins']))" 2>/dev/null || echo 'no installed.json')"
  echo "Claude Code: $(have claude && claude --version 2>/dev/null || echo 'CLI not found'); skills $(ls "$CLAUDE_HOME/skills" 2>/dev/null | wc -l); $( [ -f "$CLAUDE_HOME/CLAUDE.md" ] && echo 'CLAUDE.md present' || echo 'no CLAUDE.md')"
  echo "Kilo Code:   $(have kilo && echo 'CLI found' || echo 'no CLI'); rules $(ls "$KILO_HOME/rules" 2>/dev/null | wc -l)"
  echo "Codex:       $(have codex && codex --version 2>/dev/null | head -1 || echo 'CLI not found'); $( [ -f "$CODEX_HOME/AGENTS.md" ] && echo 'AGENTS.md present' || echo 'no AGENTS.md')"
  exit 0
fi

# ---------- 1. core utilities ----------
log "Core utilities"
step gitleaks "gitleaks (secret scanning, cybersec)" install_gitleaks
if have node && [ "$(node -v | grep -oP '\d+' | head -1)" -ge 20 ]; then
  skip "Node.js $(node -v) (>= 20)"
else
  log "installing: Node.js LTS (required by Playwright)"; install_node20
fi
if [ "$WITH_BROWSER" = 1 ]; then
  step playwright "Playwright + Chromium (tester, app-dev, designer)" install_playwright
fi

# ---------- 2. stack profiles ----------
if [ -z "$STACKS" ]; then
  [ -f go.mod ] && STACKS="$STACKS,go"
  { ls *.sql >/dev/null 2>&1 || [ -d migrations ]; } && STACKS="$STACKS,postgres"
  [ -f pubspec.yaml ] && STACKS="$STACKS,flutter"
  [ -f package.json ] && STACKS="$STACKS,web"
  { [ -f requirements.txt ] || [ -f pyproject.toml ]; } && STACKS="$STACKS,python"
  STACKS="${STACKS#,}"
  [ -n "$STACKS" ] && log "Autodetected stack: $STACKS" || log "No stack autodetected — core only (use --stack)"
fi
IFS=',' read -ra STACK_LIST <<< "$STACKS"
for st in "${STACK_LIST[@]}"; do
  case "$st" in
    go)
      step golangci-lint "golangci-lint (Go linter)" install_golangci_lint
      step gotestsum "gotestsum (go test reports)" install_gotestsum
      ;;
    postgres)
      step sqlfluff "sqlfluff (SQL linter)" install_sqlfluff
      step pgcli "pgcli (interactive SQL CLI)" install_pgcli
      ;;
    python)
      step ruff "ruff (Python linter)" install_ruff
      ;;
    flutter)
      if have flutter; then skip "flutter ($(flutter --version 2>/dev/null | head -1))"; else warn "flutter not found — install from https://docs.flutter.dev/get-started/install"; fi
      ;;
    web)
      warn "web profile: eslint/test runners are installed into the project itself (package.json), not globally"
      ;;
    "") : ;;
    *) warn "unknown stack profile: $st (available: go, postgres, flutter, web, python)" ;;
  esac
done

# ---------- 3. Kimi Code ----------
if [ "$DO_KIMI" = 1 ]; then
  log "Kimi Code ($KIMI_HOME)"
  if [ "$WITH_SKILLS" = 1 ]; then
    install_skill_pack "$SKILLS_SRC" "$KIMI_HOME/skills"
  fi
  if [ "$WITH_PLUGINS" = 1 ]; then
    for url in "${PLUGIN_URLS[@]}"; do install_kimi_plugin "$url"; done
  fi
  if [ "$WITH_SELF" = 1 ]; then
    dest="$KIMI_HOME/plugins/managed/crewmaster"
    if [ -d "$dest" ] && [ "$FORCE" = 0 ]; then
      skip "plugin crewmaster already installed"
    else
      rm -rf "$dest"; mkdir -p "$dest"
      (cd "$PLUGIN_DIR" && tar -cf - --exclude=.git .) | tar -xf - -C "$dest"
      kimi_register_plugin "crewmaster" "$dest" "self"
      log "plugin crewmaster → $dest (enabled; /reload or new session)"
    fi
  fi
fi

# ---------- 4. Claude Code ----------
if [ "$DO_CLAUDE" = 1 ]; then
  log "Claude Code ($CLAUDE_HOME)"
  mkdir -p "$CLAUDE_HOME/skills"
  self_dest="$CLAUDE_HOME/crewmaster"
  if [ "$WITH_SELF" = 1 ]; then
    # the plugin itself — as a directory next to Claude config
    if [ -d "$self_dest" ] && [ "$FORCE" = 0 ]; then
      skip "crewmaster already in $self_dest"
    else
      rm -rf "$self_dest"; mkdir -p "$self_dest"
      (cd "$PLUGIN_DIR" && tar -cf - --exclude=.git .) | tar -xf - -C "$self_dest"
      log "crewmaster → $self_dest"
    fi
    # instructions — via @import in CLAUDE.md (marked block, idempotent)
    python3 - "$CLAUDE_HOME/CLAUDE.md" "$self_dest" <<'EOF'
import sys, os
path, dest = sys.argv[1:3]
start, end = "<!-- crewmaster:start -->", "<!-- crewmaster:end -->"
block = f"{start}\n# Agent orchestration (crewmaster plugin)\n@{dest}/SYSTEM.md\n{end}"
text = open(path).read() if os.path.exists(path) else ""
if start in text:
    text = text[:text.index(start)] + block + text[text.index(end) + len(end):]
else:
    text = text.rstrip() + ("\n\n" if text.strip() else "") + block + "\n"
open(path, "w").write(text)
EOF
    # subagent logging hook — merged into settings.json
    python3 - "$CLAUDE_HOME/settings.json" "$self_dest/hooks/track-subagents.mjs" <<'EOF'
import json, sys, os
path, hook_cmd = sys.argv[1:3]
cmd = f"node {hook_cmd}"
data = {}
if os.path.exists(path):
    data = json.load(open(path))
hooks = data.setdefault("hooks", {})
entry = {"matcher": "", "hooks": [{"type": "command", "command": cmd}]}
lst = hooks.setdefault("SubagentStop", [])
if not any(cmd in json.dumps(e) for e in lst):
    lst.append(entry)
json.dump(data, open(path, "w"), ensure_ascii=False, indent=2)
EOF
    log "CLAUDE.md (@import SYSTEM.md) and settings.json (SubagentStop hook) updated"
  fi
  if [ "$WITH_SKILLS" = 1 ]; then
    # the plugin's own skills + the gstack pack
    for d in "$PLUGIN_DIR"/skills/*/; do
      [ -f "$d/SKILL.md" ] || continue
      name=$(basename "$d")
      if [ -d "$CLAUDE_HOME/skills/$name" ] && [ "$FORCE" = 0 ]; then continue; fi
      rm -rf "$CLAUDE_HOME/skills/$name"; cp -r "$d" "$CLAUDE_HOME/skills/$name"
    done
    install_skill_pack "$SKILLS_SRC" "$CLAUDE_HOME/skills"
  fi
  if [ "$WITH_PLUGINS" = 1 ]; then
    # for Claude, plugins are installed as skill packs (universal and non-interactive);
    # full plugin installation — via /plugin in the Claude Code TUI
    for url in "${PLUGIN_URLS[@]}"; do install_skill_pack "$url" "$CLAUDE_HOME/skills"; done
  fi
fi

# ---------- 5. Kilo Code ----------
if [ "$DO_KILO" = 1 ]; then
  log "Kilo Code ($KILO_HOME)"
  mkdir -p "$KILO_HOME/rules"
  for f in "$PLUGIN_DIR"/.kilocode/rules/*.md; do
    name=$(basename "$f")
    if [ -f "$KILO_HOME/rules/$name" ] && [ "$FORCE" = 0 ]; then
      skip "rule $name already installed"
    else
      cp "$f" "$KILO_HOME/rules/$name"; log "rule $name → $KILO_HOME/rules/"
    fi
  done
  # custom modes are project-level in Kilo Code: copy into the current project
  if [ "$PWD" != "$PLUGIN_DIR" ] && [ -d .git ]; then
    if [ -f .kilocodemodes ] && [ "$FORCE" = 0 ]; then
      skip ".kilocodemodes already in project root"
    else
      cp "$PLUGIN_DIR/.kilocodemodes" .kilocodemodes
      log ".kilocodemodes → $PWD (7 role modes)"
    fi
  else
    warn "custom modes are project-level: run from a project root to install .kilocodemodes, or copy it manually"
  fi
fi

# ---------- 6. Codex ----------
if [ "$DO_CODEX" = 1 ]; then
  log "Codex ($CODEX_HOME)"
  mkdir -p "$CODEX_HOME"
  python3 - "$CODEX_HOME/AGENTS.md" "$PLUGIN_DIR/codex/AGENTS.md" <<'PYEOF'
import sys, os
path, src = sys.argv[1:3]
start, end = "<!-- crewmaster:start -->", "<!-- crewmaster:end -->"
NL = chr(10)
block = start + NL + open(src).read() + NL + end
text = open(path).read() if os.path.exists(path) else ""
if start in text:
    text = text[:text.index(start)] + block + text[text.index(end) + len(end):]
else:
    text = text.rstrip() + ((NL + NL) if text.strip() else "") + block + NL
open(path, "w").write(text)
PYEOF
  log "AGENTS.md updated (marked block crewmaster:start/end)"
fi

echo
log "Done. Summary:"
for t in gitleaks sqlfluff pgcli golangci-lint gotestsum ruff node playwright; do
  have "$t" && printf '  %-14s %s\n' "$t" "$($t --version 2>/dev/null | head -1)" || true
done
[ "$DO_KIMI" = 1 ] && echo "  Kimi Code:   skills $(ls "$KIMI_HOME/skills" 2>/dev/null | wc -l), plugins: $(python3 -c "import json;print(', '.join(p['id'] for p in json.load(open('$KIMI_HOME/plugins/installed.json'))['plugins']))" 2>/dev/null || echo '?')"
[ "$DO_CLAUDE" = 1 ] && echo "  Claude Code: skills $(ls "$CLAUDE_HOME/skills" 2>/dev/null | wc -l), plugin in $CLAUDE_HOME/crewmaster"
[ "$DO_KILO" = 1 ] && echo "  Kilo Code:   rules $(ls "$KILO_HOME/rules" 2>/dev/null | wc -l)"
[ "$DO_CODEX" = 1 ] && echo "  Codex:       AGENTS.md in $CODEX_HOME"

exit 0
