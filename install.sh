#!/usr/bin/env bash
# DGHarness installer: put claudebase at ~/claudebase (pinned commit), seed ~/.claude/settings.local.json,
# then run claudebase's own installer, which renders ~/.claude/settings.json and installs the plugins.
# Usage: ./install.sh [--dry-run] [--copy] [--verbose]   (all flags are passed to claudebase's installer)
set -euo pipefail

REPO_URL=https://github.com/luckkim123/claudebase.git
PIN=f6ba1729f0d235a65aa08e5d3e3ede18c4c16343
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CB="$HOME/claudebase"   # the hooks in settings.json hardcode ~/claudebase, so this path is fixed
LOCAL="$HOME/.claude/settings.local.json"
SETTINGS="$HOME/.claude/settings.json"

DRY=0
for a in "$@"; do [[ $a == --dry-run ]] && DRY=1; done
say() { printf '[dgharness] %s\n' "$*"; }
run() { if [[ $DRY -eq 1 ]]; then say "dry-run: $*"; else "$@"; fi; }

for t in git python3; do command -v "$t" >/dev/null || { say "missing required tool: $t"; exit 1; }; done
command -v claude >/dev/null || say "WARNING: 'claude' not in PATH - plugins will not be installed; install Claude Code and re-run"
command -v node >/dev/null || say "WARNING: 'node' not in PATH - the node-based hooks will fail"

# 1. claudebase at the pinned commit (same one as the machine this was captured on)
if [[ -d "$CB/.git" ]]; then
  head=$(git -C "$CB" rev-parse HEAD)
  [[ $head == "$PIN" ]] || say "WARNING: $CB is at ${head:0:12}, not the pinned ${PIN:0:12}; leaving it as is"
elif [[ -e "$CB" ]]; then
  say "$CB exists but is not a git clone; move it away first"; exit 1
else
  run git clone -q "$REPO_URL" "$CB"
  run git -C "$CB" checkout -q -B main "$PIN"   # main at the pin, still tracking origin/main, so a later git pull fast-forwards
fi

# 2. per-machine settings: seed only when absent, never overwrite
if [[ -e "$LOCAL" ]]; then
  say "keeping existing $LOCAL"
elif [[ $DRY -eq 1 ]]; then
  say "dry-run: would write $LOCAL from settings.local.json with env.PATH filled in"
else
  mkdir -p "$HOME/.claude"
  # Claude Code env blocks are not shell-expanded and hooks do not source ~/.bashrc, so PATH must be literal
  python3 - "$HERE/settings.local.json" "$LOCAL" <<'PY'
import json, os, shutil, sys
src, dst = sys.argv[1:]
d = json.load(open(src))
home = os.path.expanduser('~')
node = shutil.which('node')
dirs = ([os.path.dirname(node)] if node else []) + [home + '/.local/bin', '/usr/local/sbin', '/usr/local/bin', '/usr/sbin', '/usr/bin', '/sbin', '/bin']
d.setdefault('env', {})['PATH'] = ':'.join(dict.fromkeys(dirs))
json.dump(d, open(dst, 'w'), ensure_ascii=False, indent=2)
PY
  say "wrote $LOCAL"
fi

# 3. claudebase's installer re-renders settings.json and keeps no backup, so keep the first one
[[ -f $SETTINGS ]] && run cp -n "$SETTINGS" "$SETTINGS.bak-dgharness"

# 4. claudebase's own installer
if [[ -f $CB/installer/install.sh ]]; then
  bash "$CB/installer/install.sh" "$@"
elif [[ $DRY -eq 1 ]]; then
  say "dry-run: claudebase not cloned yet, would run $CB/installer/install.sh $*"
else
  say "missing $CB/installer/install.sh"; exit 1
fi
