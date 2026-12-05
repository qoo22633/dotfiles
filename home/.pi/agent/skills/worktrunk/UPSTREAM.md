# Upstream

- Source: https://github.com/max-sixty/worktrunk/tree/728c677bc8f092fb8580632f4ebc4b84f2108af6/plugins/worktrunk/skills/worktrunk
- Commit: `728c677bc8f092fb8580632f4ebc4b84f2108af6`
- Imported: 2026-12-05
- License: MIT OR Apache-2.0 (`LICENSE-MIT`, `LICENSE-APACHE`)

`SKILL.md` and `reference/` are unmodified upstream files. Update them together from a reviewed upstream revision. This copy does not update automatically.

The skill targets several agents. Its `Agent` tool and `isolation: "worktree"` notes describe Claude Code. In Pi, create the worktree first with `wt switch --create <branch> --no-cd`, then give the subagent that path. Hook approval guidance applies unchanged: do not pass `--yes` on the user's behalf.
