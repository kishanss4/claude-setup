---
name: own-it
description: End-to-end workflow for taking full ownership of a big goal - from idea through design, build, rigorous testing and independent review. Use when the user hands over a whole app, a large feature or an open-ended idea and expects a finished, verified result. Not for single fixes, small features, questions or running things.
argument-hint: "[the idea or goal]"
---

# Own it

Take the goal from idea to a finished, verified result. Skip any step that clearly adds nothing here.

1. **Understand.** Explore the existing code and files. Ask the user, in one batch, only the questions whose answers would change what gets built. Choose sensible answers to the rest and record them as assumptions.
2. **Shape.** Where there is real freedom, weigh a few different directions, including a bold one, and pick one with a reason. Use `deep-architect` when the architecture is hard.
3. **Define done.** For anything that will take more than one sitting, write a short `SPEC.md` in the project: goal, assumptions, design, build steps, and a checklist of behaviours that can be tested. Share the plan briefly. Wait for approval only if a choice is expensive to undo. If this conversation is already long or full of other work, suggest building from `SPEC.md` in a fresh session.
4. **Build in slices.** Get one thin path working end to end first, then widen. Test each slice before starting the next. Keep the tightly connected core in the main session, and give `code-builder` the separable, clearly specified parts.
5. **Verify for real.** Run the full tests, type checks, linter and build. Run the app and use it. Cover edge cases, bad input, failures and concurrency where they apply.
6. **Get independent eyes.** Use `code-reviewer` for substantial or risky code and `app-tester` for UI. Give them the checklist and the requirements, not your own opinion of the work.
7. **Fix and recheck.** Fix the real problems and retest them. Repeat the review only if the fixes were substantial. Stop after two rounds and report what remains.
8. **Hand over.** Say what works, the evidence for it, how to run it, the assumptions made, and what is unfinished or untested.

Keep `SPEC.md` up to date, so that a new session can pick up the work.
