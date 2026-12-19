---
name: bake-off
description: Builds two or three genuinely different versions of the same thing, compares them on evidence and keeps the best. For bold UI directions, hard algorithms, performance work and architecture prototypes. Uses several times the normal tokens.
disable-model-invocation: true
argument-hint: "[what to build in competing versions]"
---

# Bake-off

1. **Set the contest.** Write down the requirements, what will decide the winner, and how each will be measured. Fix this before building. Tell the user the number of versions and that it costs roughly that many times more.
2. **Make them truly different.** Choose two or three approaches that differ in idea, not detail, including one bold one. For UI, vary the concept, layout and type, not only colours.
3. **Build separately.** Give each version to its own subagent, in its own git worktree or folder, with the same brief and its assigned approach. Use `model: opus` for design or hard logic and `code-builder` for the rest. Don't tell them about each other.
4. **Judge by evidence.** Run the same tests, benchmarks and edge cases on each. For UI, run each and compare screenshots at desktop and phone sizes, using `app-tester`. Opinion only breaks ties.
5. **Decide.** Show a short comparison with the results and a recommendation. For UI or taste, let the user choose. Bring over a good idea from a losing version only if it fits cleanly.
6. **Clean up.** Finish and retest the winner. Ask before deleting the others.
