# My Claude Code setup

A private backup of how I have Claude Code set up: Opus leads, and hands work to other models and effort levels when it helps.

- `CLAUDE.md`: the routing rules and how I like work done
- `agents/`: seven helpers, each with its own model and effort
- `skills/`: instructions Claude opens when a job needs them
- `browser-tester/`: the pinned browser package used by `app-tester`

No logins, chat history, memory notes or settings are stored here.

## Save new changes

In Git Bash:

```bash
cd ~/claude-setup
bash sync.sh save
git add -A && git commit -m "Update setup" && git push
```

If you add or remove a skill of your own, update the `skills=(...)` list in `sync.sh`.

## Set up another computer

1. Install Claude Code, Git and Node.js, then clone this repo.
2. Run `bash sync.sh restore`. It backs up any files it replaces.
3. Install the browser tester: `cd ~/.claude/tools/playwright-mcp && npm ci --ignore-scripts`. It uses Microsoft Edge.
4. In Claude Code, install the `frontend-design` plugin from `/plugin`.
5. Choose Opus with `/model` and `high` with `/effort`, then start a new chat.
