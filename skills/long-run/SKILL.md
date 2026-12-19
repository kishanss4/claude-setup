---
name: long-run
description: Method for long jobs such as model training, dataset downloads, scraping, big renders and batch processing, locally or on Kaggle/Colab. Use when planning, starting, checking, resuming or stopping a job that takes more than a few minutes, or when asked how training is going. Not for normal builds or tests.
---

# Long runs

**Before starting**
- Do a tiny end-to-end run first: a few samples or one batch, through saving and reloading a checkpoint.
- Check disk space, memory, GPU availability and whether the user is gaming or needs the machine. Estimate the total time from the tiny run.
- For ML: check for leakage between train, validation and test data, duplicates, class balance and label errors. Set a simple baseline to beat. Data problems cost more than model choices.
- Make it resumable: regular checkpoints, safe to rerun, retries for downloads, and a log file. Fix the random seed and save the config.

**While running**
- Run it in the background. Check at sensible intervals rather than constantly.
- When asked for progress, read the log and answer in a few lines: how far, time left, the key number and its trend, and anything worrying.
- Stop early and explain if the loss is NaN, results stop improving, or the machine overheats.

**Stopping and finishing**
- To stop, save a checkpoint first, end only the job you started, confirm it has exited, and note the exact command to resume.
- Judge the result on held-out data, including examples unlike the training set. Report the weak cases, not only the headline accuracy.
