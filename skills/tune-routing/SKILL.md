---
name: tune-routing
description: Reviews how tasks were actually routed between models and agents, from local session history, and suggests improvements to the setup.
disable-model-invocation: true
argument-hint: "[days to look back, default 14]"
---

# Tune routing

1. Run `python "$HOME/.claude/skills/tune-routing/report.py" [days]`. It reads local transcripts only. Keep its output on this machine.
2. Look for:
   - agents that were never used, or whose work was redone
   - large searches or routine coding done in the main session that could have been handed off
   - small tasks that were handed off needlessly
   - repeated requests or corrections that deserve a skill, a rule or a memory
   - agents using far more tokens than their results justified
3. Open the few sessions behind a pattern before drawing a conclusion. With few examples, say the evidence is thin.
4. Suggest at most three changes, each with its evidence and the exact edit. Prefer removing or shortening something over adding. Include "change nothing" if that is the right answer.
5. Apply only the changes the user approves. Back up each file to `~/.claude/backups/` first.
