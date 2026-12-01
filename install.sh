#!/usr/bin/env bash
# install.sh — установка всего необходимого для плагина agent-orchestration.
# Поддерживаемые агенты: Kimi Code и Claude Code.
#
# Части:
#   1. Ядро утилит (всегда): gitleaks, Node.js >= 20, Playwright + Chromium.
#   2. Стек-профили (по --stack или автодетект): go, postgres, flutter, web, python.
#   3. Наборы скиллов (по умолчанию gstack) — в каталог скиллов агента.
#   4. Плагины (по умолчанию superpowers, если не указан другой).
#   5. Сам плагин agent-orchestration (self-install, файлово).
#
# Источники — только официальные (apt, pipx, GitHub releases, nodejs.org, npm, git).
# Идемпотентно: уже установленное пропускается (обновление — --force).
#
# Использование:
#   ./install.sh                          — всё: таргеты авто (kimi + claude, если найден)
#   ./install.sh --target kimi|claude|all — явный выбор агента
#   ./install.sh --stack go,postgres      — явные стек-профили
#   ./install.sh --no-browser             — без Playwright/Chromium (~150 МБ экономии)
#   ./install.sh --no-skills --no-plugins — только утилиты
#   ./install.sh --skills-src <git-url>   — другой источник скиллов
#   ./install.sh --plugin <git-url>       — добавить плагин (повторяемо; отменяет дефолт)
#   ./install.sh --force                  — обновить уже установленное
#   ./install.sh --check                  — только проверить, ничего не ставить
set -euo pipefail

# В некоторых окружениях (cron, неинтерактивные shell) HOME не задан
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
    *) echo "Неизвестный аргумент: $1" >&2; exit 1 ;;
  esac
  shift
done
case "$TARGET" in kimi|claude|all|auto) ;; *) echo "--target: kimi|claude|all|auto" >&2; exit 1 ;; esac
# Плагин по умолчанию, если не указан ни один
if [ ${#PLUGIN_URLS[@]} -eq 0 ]; then
  PLUGIN_URLS+=("https://github.com/obra/superpowers")
fi

have() { command -v "$1" >/dev/null 2>&1; }
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
skip() { printf '    пропуск: %s\n' "$*"; }
warn() { printf '\033[1;33m    внимание:\033[0m %s\n' "$*"; }

KIMI_HOME="${KIMI_CODE_HOME:-$HOME/.kimi-code}"
CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

# Определение таргетов при auto
DO_KIMI=0; DO_CLAUDE=0
case "$TARGET" in
  kimi)  DO_KIMI=1 ;;
  claude) DO_CLAUDE=1 ;;
  all)   DO_KIMI=1; DO_CLAUDE=1 ;;
  auto)
    DO_KIMI=1  # установщик — часть плагина Kimi, kimi ставим всегда
    { have claude || [ -d "$CLAUDE_HOME" ]; } && DO_CLAUDE=1
    ;;
esac

# Каталог для бинарей: /usr/local/bin при наличии прав, иначе ~/.local/bin
if [ -w /usr/local/bin ]; then BIN_DIR=/usr/local/bin; else BIN_DIR="$HOME/.local/bin"; mkdir -p "$BIN_DIR"; fi
SUDO=""; if [ "$(id -u)" -ne 0 ] && have sudo; then SUDO="sudo"; fi
export PIPX_BIN_DIR="$BIN_DIR"

gh_latest_tag() {
  curl -sSfL "https://api.github.com/repos/$1/releases/latest" | grep -oP '"tag_name":\s*"\K[^"]+'
}

install_gh_binary() { # repo asset_pattern(%TAG% = тег без v) binary_name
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
  log "установка pipx (apt)"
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
  log "установка Chromium для Playwright"
  npx playwright install --with-deps chromium || npx playwright install chromium
}

step() { # cmd description install_fn
  if have "$1" && [ "$FORCE" = 0 ]; then
    skip "$2 ($($1 --version 2>/dev/null | head -1))"
  else
    log "установка: $2"; "$3"
  fi
}

# Установка набора скиллов: клонирует репозиторий и копирует каталоги с SKILL.md
# в skills_dir агента. Источник скиллов — корень репо или подкаталог skills/.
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
  log "скиллов установлено/обновлено: $n → $dest (всего: $(ls "$dest" | wc -l))"
}

# Установка Kimi-плагина из git-url: managed-копия + регистрация в installed.json
install_kimi_plugin() { # git_url
  local url="$1" tmp manifest pid dest
  tmp=$(mktemp -d)
  git clone -q --depth 1 "$url" "$tmp/plugin"
  manifest=""
  [ -f "$tmp/plugin/kimi.plugin.json" ] && manifest="$tmp/plugin/kimi.plugin.json"
  [ -f "$tmp/plugin/.kimi-plugin/plugin.json" ] && manifest="$tmp/plugin/.kimi-plugin/plugin.json"
  if [ -z "$manifest" ]; then
    warn "$url — не Kimi-плагин (нет kimi.plugin.json / .kimi-plugin/plugin.json), пропуск"
    rm -rf "$tmp"; return 0
  fi
  pid=$(python3 -c "import json;print(json.load(open('$manifest'))['name'])")
  dest="$KIMI_HOME/plugins/managed/$pid"
  if [ -d "$dest" ] && [ "$FORCE" = 0 ]; then
    skip "плагин $pid уже установлен"; rm -rf "$tmp"; return 0
  fi
  rm -rf "$dest"; mkdir -p "$dest"; cp -r "$tmp/plugin/." "$dest/"; rm -rf "$dest/.git"
  kimi_register_plugin "$pid" "$dest" "$url"
  rm -rf "$tmp"
  log "плагин $pid → $dest (enabled; активация после /reload или новой сессии)"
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
    "id": pid, "root": dest, "source": "local", "origin": "manual",
    "enabled": True, "installedAt": now, "updatedAt": now, "originalSource": url,
})
json.dump(data, open(path, "w"), ensure_ascii=False, indent=2)
EOF
}

# ---------- проверка без установки ----------
if [ "$CHECK_ONLY" = 1 ]; then
  echo "Проверка наличия:"
  for t in gitleaks sqlfluff pgcli golangci-lint gotestsum ruff node npm playwright flutter; do
    if have "$t"; then echo "  OK   $t — $($t --version 2>/dev/null | head -1)"; else echo "  НЕТ  $t"; fi
  done
  echo "Kimi Code:   скиллы $(ls "$KIMI_HOME/skills" 2>/dev/null | wc -l) шт.; плагины: $(python3 -c "import json;print(', '.join(p['id'] for p in json.load(open('$KIMI_HOME/plugins/installed.json'))['plugins']))" 2>/dev/null || echo 'нет installed.json')"
  echo "Claude Code: $(have claude && claude --version 2>/dev/null || echo 'CLI не найден'); скиллы $(ls "$CLAUDE_HOME/skills" 2>/dev/null | wc -l) шт.; $( [ -f "$CLAUDE_HOME/CLAUDE.md" ] && echo 'CLAUDE.md есть' || echo 'CLAUDE.md нет')"
  exit 0
fi

# ---------- 1. ядро утилит ----------
log "Ядро утилит"
step gitleaks "gitleaks (поиск секретов, cybersec)" install_gitleaks
if have node && [ "$(node -v | grep -oP '\d+' | head -1)" -ge 20 ]; then
  skip "Node.js $(node -v) (>= 20)"
else
  log "установка: Node.js LTS (нужен Playwright)"; install_node20
fi
if [ "$WITH_BROWSER" = 1 ]; then
  step playwright "Playwright + Chromium (tester, app-dev, designer)" install_playwright
fi

# ---------- 2. стек-профили ----------
if [ -z "$STACKS" ]; then
  [ -f go.mod ] && STACKS="$STACKS,go"
  { ls *.sql >/dev/null 2>&1 || [ -d migrations ]; } && STACKS="$STACKS,postgres"
  [ -f pubspec.yaml ] && STACKS="$STACKS,flutter"
  [ -f package.json ] && STACKS="$STACKS,web"
  { [ -f requirements.txt ] || [ -f pyproject.toml ]; } && STACKS="$STACKS,python"
  STACKS="${STACKS#,}"
  [ -n "$STACKS" ] && log "Автодетект стека: $STACKS" || log "Стек не определён автодетектом — только ядро (задайте --stack)"
fi
IFS=',' read -ra STACK_LIST <<< "$STACKS"
for st in "${STACK_LIST[@]}"; do
  case "$st" in
    go)
      step golangci-lint "golangci-lint (линтер Go)" install_golangci_lint
      step gotestsum "gotestsum (отчёты go test)" install_gotestsum
      ;;
    postgres)
      step sqlfluff "sqlfluff (SQL-линтер)" install_sqlfluff
      step pgcli "pgcli (интерактивный SQL CLI)" install_pgcli
      ;;
    python)
      step ruff "ruff (линтер Python)" install_ruff
      ;;
    flutter)
      if have flutter; then skip "flutter ($(flutter --version 2>/dev/null | head -1))"; else warn "flutter не найден — установите по https://docs.flutter.dev/get-started/install"; fi
      ;;
    web)
      warn "web-профиль: eslint/тест-раннеры ставятся в сам проект (package.json), не глобально"
      ;;
    "") : ;;
    *) warn "неизвестный стек-профиль: $st (доступны: go, postgres, flutter, web, python)" ;;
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
    dest="$KIMI_HOME/plugins/managed/agent-orchestration"
    if [ -d "$dest" ] && [ "$FORCE" = 0 ]; then
      skip "плагин agent-orchestration уже установлен"
    else
      rm -rf "$dest"; mkdir -p "$dest"
      (cd "$PLUGIN_DIR" && tar -cf - --exclude=.git .) | tar -xf - -C "$dest"
      kimi_register_plugin "agent-orchestration" "$dest" "self"
      log "плагин agent-orchestration → $dest (enabled; /reload или новая сессия)"
    fi
  fi
fi

# ---------- 4. Claude Code ----------
if [ "$DO_CLAUDE" = 1 ]; then
  log "Claude Code ($CLAUDE_HOME)"
  mkdir -p "$CLAUDE_HOME/skills"
  self_dest="$CLAUDE_HOME/agent-orchestration"
  if [ "$WITH_SELF" = 1 ]; then
    # сам плагин — каталогом рядом с конфигом Claude
    if [ -d "$self_dest" ] && [ "$FORCE" = 0 ]; then
      skip "agent-orchestration уже в $self_dest"
    else
      rm -rf "$self_dest"; mkdir -p "$self_dest"
      (cd "$PLUGIN_DIR" && tar -cf - --exclude=.git .) | tar -xf - -C "$self_dest"
      log "agent-orchestration → $self_dest"
    fi
    # инструкции — через @import в CLAUDE.md (маркированный блок, идемпотентно)
    python3 - "$CLAUDE_HOME/CLAUDE.md" "$self_dest" <<'EOF'
import sys, os
path, dest = sys.argv[1:3]
start, end = "<!-- agent-orchestration:start -->", "<!-- agent-orchestration:end -->"
block = f"{start}\n# Оркестрация агентов (плагин agent-orchestration)\n@{dest}/SYSTEM.md\n{end}"
text = open(path).read() if os.path.exists(path) else ""
if start in text:
    text = text[:text.index(start)] + block + text[text.index(end) + len(end):]
else:
    text = text.rstrip() + ("\n\n" if text.strip() else "") + block + "\n"
open(path, "w").write(text)
EOF
    # хук журналирования сабагентов — merge в settings.json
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
    log "CLAUDE.md (@import SYSTEM.md) и settings.json (хук SubagentStop) обновлены"
  fi
  if [ "$WITH_SKILLS" = 1 ]; then
    # скиллы самого плагина + набор gstack
    for d in "$PLUGIN_DIR"/skills/*/; do
      [ -f "$d/SKILL.md" ] || continue
      name=$(basename "$d")
      if [ -d "$CLAUDE_HOME/skills/$name" ] && [ "$FORCE" = 0 ]; then continue; fi
      rm -rf "$CLAUDE_HOME/skills/$name"; cp -r "$d" "$CLAUDE_HOME/skills/$name"
    done
    install_skill_pack "$SKILLS_SRC" "$CLAUDE_HOME/skills"
  fi
  if [ "$WITH_PLUGINS" = 1 ]; then
    # для Claude плагины ставим как наборы скиллов (универсально и неинтерактивно);
    # полноценная установка плагина — через /plugin в TUI Claude Code
    for url in "${PLUGIN_URLS[@]}"; do install_skill_pack "$url" "$CLAUDE_HOME/skills"; done
  fi
fi

echo
log "Готово. Итог:"
for t in gitleaks sqlfluff pgcli golangci-lint gotestsum ruff node playwright; do
  have "$t" && printf '  %-14s %s\n' "$t" "$($t --version 2>/dev/null | head -1)" || true
done
[ "$DO_KIMI" = 1 ] && echo "  Kimi Code:   скиллы $(ls "$KIMI_HOME/skills" 2>/dev/null | wc -l), плагины: $(python3 -c "import json;print(', '.join(p['id'] for p in json.load(open('$KIMI_HOME/plugins/installed.json'))['plugins']))" 2>/dev/null || echo '?')"
[ "$DO_CLAUDE" = 1 ] && echo "  Claude Code: скиллы $(ls "$CLAUDE_HOME/skills" 2>/dev/null | wc -l), плагин в $CLAUDE_HOME/agent-orchestration"
