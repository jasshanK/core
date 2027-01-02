---
name: Herdr Core Worktrees
description: Use when asked to coordinate, inspect, or launch experiment workers in Herdr Core (hc), including from Herdr Mobile.
---

Herdr Core (`hc`) and Herdr TUI (`herdr`) own different terminals. Before
controlling Core, verify from your shell tool that `HC_TERMINAL_ID` is set and
`hc get "$HC_TERMINAL_ID"` succeeds. If not, explain that the session should be
started inside Core with `opencode-core`; don't guess a target. For TUI-owned
worktrees, use the `herdr-worktrees` skill instead.

- Inspect the coordinator and its workers with `hc get` and `hc ls --json`.
  Match workers by `parent` and the `worktree` label. Use explicit terminal
  addresses; don't inspect unrelated sessions.
- When the user asks for parallel experiments, keep the coordinator in the
  original checkout. Run `git status --short` and flag required changes that
  aren't committed. Use `git worktree add -b <branch> <absolute-worktree-path> <base-ref>`
  to create one sibling checkout per task from a committed ref. Use distinct
  branches and paths; do not change the coordinator's checkout.
  Launch each worker with
  `hc run --bg --parent "$HC_TERMINAL_ID" --name <worker> --cwd <absolute-worktree-path> --label worktree=<branch> opencode-core`.
  Capture the returned address; don't assume it. Check readiness before
  delivering a bounded task with `hc send <worker> <task>`. Launch independent
  tasks without `--wait` so workers can run in parallel. Ask each worker for a
  short handoff and tell it not to delegate again.
- Use `hc wait --timeout <seconds> <worker>` or `hc read --lines <count> <worker>`
  to check a worker. Idle or done is not proof that tests passed.
  Bring back the branch, changes, test results, and blockers, not full terminal
  transcripts. Never force input past a blocked agent, merge, push, or clean
  up worktrees without the user's approval.
- If the user requests a shared board, load the release-matched `hc --skill`
  guide or check `hc schema` for `doc.get` and `doc.set`. Update only the
  worker's own entry and reread before retrying a version conflict. Do not
  assume a board already exists.
