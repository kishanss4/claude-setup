#!/usr/bin/env bash
# Copies the Claude Code setup between ~/.claude and this folder.
#   bash sync.sh save      ~/.claude -> this folder (then commit and push)
#   bash sync.sh restore   this folder -> ~/.claude (existing files are backed up first)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude="${CLAUDE_HOME:-$HOME/.claude}"
# Only these settings are saved. Anything else, such as env values, stays on the computer.
settings_py='
import json, os, sys
mode, live, saved = sys.argv[1:4]
keys = ["model", "enabledPlugins", "attribution", "permissions"]
def load(p):
    return json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
def write(p, d):
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(d, indent=2) + "\n")
if mode == "save":
    d = load(live)
    out = {k: d[k] for k in keys if k in d}
    efforts = {m: {"effortLevel": v["effortLevel"]} for m, v in d.get("modelSettings", {}).items() if "effortLevel" in v}
    if efforts:
        out["modelSettings"] = efforts
    write(saved, out)
else:
    d, new = load(live), load(saved)
    for k in ("model", "attribution"):
        if k in new:
            d[k] = new[k]
    d.setdefault("enabledPlugins", {}).update(new.get("enabledPlugins", {}))
    for m, v in new.get("modelSettings", {}).items():
        d.setdefault("modelSettings", {}).setdefault(m, {}).update(v)
    for kind, rules in new.get("permissions", {}).items():
        have = d.setdefault("permissions", {}).get(kind)
        if isinstance(rules, list):
            have = have or []
            d["permissions"][kind] = have + [r for r in rules if r not in have]
        elif have is None:
            d["permissions"][kind] = rules
    write(live, d)
'
skills=(bake-off find-skills long-run masters-app own-it pc-tune tune-routing wrap-up)

case "${1:-}" in
  save)
    [ -f "$claude/CLAUDE.md" ] && [ -d "$claude/agents" ] || { echo "No setup found in $claude" >&2; exit 1; }
    for s in "${skills[@]}"; do
      [ -d "$claude/skills/$s" ] || { echo "Missing skill: $s (update the list in sync.sh)" >&2; exit 1; }
    done
    rm -rf "$repo/agents" "$repo/skills"
    mkdir -p "$repo/agents" "$repo/skills" "$repo/browser-tester"
    cp "$claude/CLAUDE.md" "$repo/"
    cp "$claude"/agents/*.md "$repo/agents/"
    for s in "${skills[@]}"; do cp -r "$claude/skills/$s" "$repo/skills/"; done
    find "$repo/skills" -name __pycache__ -type d -prune -exec rm -rf {} +
    cp "$claude"/tools/playwright-mcp/package*.json "$repo/browser-tester/"
    python -c "$settings_py" save "$claude/settings.json" "$repo/settings.shared.json"
    echo "Saved. Check with: git status"
    ;;
  restore)
    keep="$claude/backups/before-restore-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$keep/skills" "$claude/agents" "$claude/skills" "$claude/tools/playwright-mcp"
    [ ! -f "$claude/CLAUDE.md" ] || cp "$claude/CLAUDE.md" "$keep/"
    [ ! -f "$claude/settings.json" ] || cp "$claude/settings.json" "$keep/"
    cp -r "$claude/agents" "$keep/"
    for s in "${skills[@]}"; do
      [ ! -d "$claude/skills/$s" ] || cp -r "$claude/skills/$s" "$keep/skills/"
    done
    cp "$repo/CLAUDE.md" "$claude/"
    cp "$repo"/agents/*.md "$claude/agents/"
    for s in "${skills[@]}"; do mkdir -p "$claude/skills/$s"; cp -r "$repo/skills/$s/." "$claude/skills/$s/"; done
    cp "$repo"/browser-tester/package*.json "$claude/tools/playwright-mcp/"
    python -c "$settings_py" restore "$claude/settings.json" "$repo/settings.shared.json"
    # app-tester.md holds full paths, so point them at this computer's home folder
    home="$(cygpath -m "$HOME" 2>/dev/null || echo "$HOME")"
    sed -i.tmp "s|C:/Users/kisha|$home|g" "$claude/agents/app-tester.md" && rm -f "$claude/agents/app-tester.md.tmp"
    echo "Restored. Old files are in $keep. Now do the two install steps in README.md."
    ;;
  *) echo "Usage: bash sync.sh save|restore" >&2; exit 2 ;;
esac
