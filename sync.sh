#!/usr/bin/env bash
# Copies the Claude Code setup between ~/.claude and this folder.
#   bash sync.sh save      ~/.claude -> this folder (then commit and push)
#   bash sync.sh restore   this folder -> ~/.claude (existing files are backed up first)
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude="${CLAUDE_HOME:-$HOME/.claude}"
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
    echo "Saved. Check with: git status"
    ;;
  restore)
    keep="$claude/backups/before-restore-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$keep/skills" "$claude/agents" "$claude/skills" "$claude/tools/playwright-mcp"
    [ ! -f "$claude/CLAUDE.md" ] || cp "$claude/CLAUDE.md" "$keep/"
    cp -r "$claude/agents" "$keep/"
    for s in "${skills[@]}"; do
      [ ! -d "$claude/skills/$s" ] || cp -r "$claude/skills/$s" "$keep/skills/"
    done
    cp "$repo/CLAUDE.md" "$claude/"
    cp "$repo"/agents/*.md "$claude/agents/"
    for s in "${skills[@]}"; do mkdir -p "$claude/skills/$s"; cp -r "$repo/skills/$s/." "$claude/skills/$s/"; done
    cp "$repo"/browser-tester/package*.json "$claude/tools/playwright-mcp/"
    # app-tester.md holds full paths, so point them at this computer's home folder
    home="$(cygpath -m "$HOME" 2>/dev/null || echo "$HOME")"
    sed -i.tmp "s|C:/Users/kisha|$home|g" "$claude/agents/app-tester.md" && rm -f "$claude/agents/app-tester.md.tmp"
    echo "Restored. Old files are in $keep. Now do the two install steps in README.md."
    ;;
  *) echo "Usage: bash sync.sh save|restore" >&2; exit 2 ;;
esac
