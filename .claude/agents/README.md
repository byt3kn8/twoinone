# Claude Code agents

Small helpers for working on Twoinone with Claude Code. Each file here is a
subagent. Ask for one by name in a Claude Code session started in this repo.

| Agent | Use it for | Example |
|---|---|---|
| `ticket-coach` | Starting a ticket: plain explanation, skeletons, test steps | "Use ticket-coach on #13" |
| `pr-reviewer` | Senior-dev review before you merge | "Use pr-reviewer on PR 33" |
| `daily-planner` | Plan today in short blocks and check pace vs Sprint 2 | "Use daily-planner to plan my day" |

They read the repo and GitHub only. None of them edit code, post on
GitHub or merge. Update dates and KPIs in `daily-planner.md` when the
sprint plan changes.
