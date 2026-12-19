---
name: wrap-up
description: Saves the state of the work so a later session can continue smoothly. Use when the user is stopping, closing, shutting down or switching tasks ("I'm closing", "end the session", "stop for now"), or when a long session is about to lose its context.
---

# Wrap up

Be quick; the user is leaving.

1. **Make it safe.** Finish or undo half-made edits. Save checkpoints for running jobs, then stop only what you started, unless the user wants it left running.
2. **Update the status file.** Use the project's existing one, such as `docs/STATUS.md` or a worklog; otherwise create `STATUS.md`. Keep it to one screen and replace old content instead of adding to it:
   - **Now:** what works, and how that was checked
   - **In progress:** what is half done, and where
   - **Next:** the next steps, most important first
   - **Waiting on the user:** decisions, logins or keys needed, never the secret values
   - **Run and test:** exact commands, including how to resume any job
   - **Watch out:** known bugs and things that already failed
3. **Commit** only if the user has allowed commits in this project. Otherwise say that changes are uncommitted.
4. **Close** in three lines or fewer: what is saved, what is still running, and what to do first next time.

Skip the file if nothing worth continuing was done.
