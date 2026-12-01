#!/usr/bin/env bash
# install.sh — установка полного списка обязательных утилит плагина agent-orchestration.
# Идемпотентно: уже установленное пропускается. Источники — только официальные
# (apt, pipx, GitHub releases, nodejs.org, npm).
#
# Использование:
#   ./install.sh              — полный список
#   ./install.sh --no-browser — без Playwright/Chromium (экономия ~150 МБ)
#   ./install.sh --check      — только проверить, ничего не ставить
set -euo pipefail

WITH_BROWSER=1
CHECK_ONLY=0
for arg in "$@"; do
  case "$arg" in
    --no-browser) WITH_BROWSER=0 ;;
    --check) CHECK_ONLY=1 ;;
    *) echo "Неизвестный аргумент: $arg" >&2; exit 1 ;;
  esac
done

have() { command -v "$1" >/dev/null 2>&1; }
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
skip() { printf '    пропуск: %s\n' "$*"; }

# Каталог для бинарей: /usr/local/bin при наличии прав, иначе ~/.local/bin
if [ -w /usr/local/bin ]; then
  BIN_DIR=/usr/local/bin
else
  BIN_DIR="$HOME/.local/bin"
  mkdir -p "$BIN_DIR"
fi
SUDO=""
if [ "$(id -u)" -ne 0 ] && have sudo; then SUDO="sudo"; fi
export PIPX_BIN_DIR="$BIN_DIR"

gh_latest_tag() { # owner/repo -> tag (напр. v2.15.0)
  curl -sSfL "https://api.github.com/repos/$1/releases/latest" | grep -oP '"tag_name":\s*"\K[^"]+'
}

install_gh_binary() { # repo asset_pattern(%TAG% = тег без v) binary_name
  local repo="$1" pattern="$2" name="$3"
  local tag url tmp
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
  if have "$1"; then skip "$2 ($($1 --version 2>/dev/null | head -1))"; else log "установка: $2"; "$3"; fi
}

if [ "$CHECK_ONLY" = 1 ]; then
  echo "Проверка наличия утилит:"
  for t in sqlfluff pgcli golangci-lint gitleaks gotestsum node npm playwright; do
    if have "$t"; then echo "  OK   $t — $($t --version 2>/dev/null | head -1)"; else echo "  НЕТ  $t"; fi
  done
  exit 0
fi

step sqlfluff      "sqlfluff (SQL-линтер, sql-dev)"          install_sqlfluff
step pgcli         "pgcli (интерактивный SQL CLI, sql-dev)"  install_pgcli
step golangci-lint "golangci-lint (линтер Go, backend-dev)"  install_golangci_lint
step gitleaks      "gitleaks (поиск секретов, cybersec)"     install_gitleaks
step gotestsum     "gotestsum (отчёты go test, tester)"      install_gotestsum
if have node && [ "$(node -v | grep -oP '\d+' | head -1)" -ge 20 ]; then
  skip "Node.js $(node -v) (>= 20)"
else
  log "установка: Node.js LTS (нужен Playwright)"; install_node20
fi
if [ "$WITH_BROWSER" = 1 ]; then
  step playwright "Playwright + Chromium (tester, app-dev, designer)" install_playwright
fi

echo
log "Готово. Итоговые версии:"
for t in sqlfluff pgcli golangci-lint gitleaks gotestsum node playwright; do
  have "$t" && printf '  %-14s %s\n' "$t" "$($t --version 2>/dev/null | head -1)" || true
done
