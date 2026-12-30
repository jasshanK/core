---
name: Herdr Worktree Experiments
description: Use when asked to run parallel experiments in separate Herdr worktrees or check their OpenCode workers from the main session.
---

Keep the main OpenCode session in its original checkout. Use Herdr's CLI for
visible worker sessions, not OpenCode's internal subagent or worktree tools.
Only operate inside a Herdr pane (`HERDR_ENV=1`, with `HERDR_PANE_ID` and
`HERDR_WORKSPACE_ID` set). Otherwise explain the requirement and stop.

## Start experiments

1. Only spawn workers when the user requests delegation or parallel experiments.
   Identify the parent workspace, choose the Git base ref, and run
   `git status --short` in the source repo. New worktrees use committed content;
   flag any staged, unstaged, or untracked changes the workers need before
   launching. Do not copy changes or commit them implicitly.
2. Give each task a distinct branch, label, and narrow scope. Use
   `herdr worktree create --workspace "$HERDR_WORKSPACE_ID" --branch <branch> --base <ref> --label <label> --no-focus`.
   Read the worktree and `.result.root_pane.pane_id` from the JSON result.
   Never infer IDs or pass `--trust-repository` to bypass a trust error.
3. Start the worker with `herdr agent start <name> --kind opencode --pane <pane-id>`.
   Once ready, use `herdr agent prompt <name> <task>` without `--wait` to launch
   independent tasks in parallel. Tell each worker what it owns and ask for a
   short handoff: changes, tests and results, and blockers. Workers must not
   delegate again, merge, push, or remove worktrees.

## Check experiments

- Use `herdr worktree list --workspace "$HERDR_WORKSPACE_ID"` for worktrees and
  `herdr agent list` for live workers. Match by workspace/pane ID, not display
  order. Report the branch, checkout path, and worker state for each experiment.
- For details, use `herdr agent read <worker> --source visible --lines 25` or ask
  an idle worker for a short handoff. For a blocking check, use a bounded
  `herdr agent wait <worker> --timeout <milliseconds>`. If a worker is blocked,
  report what it needs instead of answering approvals for the user. `idle` or
  `done` alone does not mean tests passed.
- Keep the main context small: bring back findings and test results, not entire
  transcripts. Leave worktrees and branches available for review; only merge,
  push, close, or remove them at the user's explicit request.
