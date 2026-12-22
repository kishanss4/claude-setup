# My Claude Code setup

A private backup of how I have Claude Code set up: Opus leads, and hands work to other models and effort levels when it helps.

- `CLAUDE.md`: the routing rules and how I like work done
- `agents/`: seven helpers, each with its own model and effort
- `skills/`: instructions Claude opens when a job needs them
- `browser-tester/`: the pinned browser package used by `app-tester`
- `settings.shared.json`: model, effort, plugins, permission rules and the commit attribution setting

No logins, chat history or memory notes are stored here. Other settings, such as environment values, are left out on purpose.

## Save new changes

In Git Bash:

```bash
cd ~/claude-setup
bash sync.sh save
git add -A && git commit -m "Update setup" && git push
```

If you add or remove a skill of your own, update the `skills=(...)` list in `sync.sh`.

## Set up another computer

1. Install Claude Code, Git, Node.js and Python, then clone this repo.
2. Run `bash sync.sh restore`. It backs up any files it replaces and merges the saved settings into yours.
3. Install the browser tester: `cd ~/.claude/tools/playwright-mcp && npm ci --ignore-scripts`. It uses Microsoft Edge.
4. In Claude Code, install the `frontend-design` plugin from `/plugin`.
5. Start a new chat. `/model` and `/effort` should show Opus and high.
