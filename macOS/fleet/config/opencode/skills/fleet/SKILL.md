---
name: fleet
description: Command reference for the fleet multi-agent team CLI (herdr + supervisor, workers and advisor on configurable harnesses) — creating, messaging, assigning tasks to, scaling and inspecting independent teammate agents. Load when you need exact fleet command syntax or team-coordination rules.
---

# fleet CLI reference (for agents inside a fleet team)

Your identity comes from environment variables set by fleet (FLEET_TEAM, FLEET_AGENT); every command below acts on your own team. Run `fleet whoami` to confirm.

## Inspect
| Command | Use |
|---|---|
| `fleet status` | Team, every agent's status (running/stopped/draining/killed/lost), live herdr state (idle/working/blocked/done), queued messages, task counts |
| `fleet worker list` | Workers with role, harness, model, state, assigned tasks |
| `fleet task list [--mine]` / `fleet task show T3` | Task registry |
| `fleet inbox [-n 20]` / `fleet inbox --show 12` | Messages addressed to you / full text of a message (long messages are truncated on delivery) |

## Messages
- `fleet send <agent> "<text>" [--task T3]` — agent is `supervisor`, `advisor`, or `worker-NN`. Use `-` as the text to read it from stdin (heredoc) for long or multi-line content.
- Delivery: immediate if the target is idle, otherwise queued and delivered automatically when it becomes idle. Never type into another agent's pane yourself, never use `herdr agent prompt` directly.
- Incoming messages appear as a new turn: `[fleet] msg #N from worker-02 (task T3)`. The last line tells you how to reply.

## Tasks
- `fleet task add "<title>" --spec "<goal, files, done-criteria, verification>" [--to worker-NN] [--depends T1,T2] [--files path1,path2]`
  - `--files` declares the files this task edits; fleet refuses a second active task on the same files.
- `fleet task assign T3 worker-02` (re)assigns and delivers the task text. Assigning a `done` task is refused (no duplicate execution); attempts are capped.
- Assignee lifecycle: `fleet task start T3` → `fleet task done T3 --summary "..."` or `fleet task fail T3 --summary "..."`. Done/fail automatically notifies the supervisor.
- `fleet task cancel T3` (supervisor).
- When a worker is stopped or killed, its unfinished tasks go back to `pending` and the supervisor is told to reassign them.

## Advisor (supervisor only)
- `fleet ask "<question>" [--task T3]` starts a consultation; `fleet ask "<follow-up>" --task T3 --followup` continues the same discussion (the advisor keeps its session context).
- Limits per task: `advisor.maxConsultationsPerTask`, `advisor.maxDiscussionRounds` (fleet refuses beyond them).
- Text that looks like a secret (API keys, private keys, passwords) is refused when the recipient's harness sends conversations to an external service (`claude`).
- If the advisor does not reply within `advisor.replyTimeoutSec`, fleet sends you a `[fleet] system` notice — continue without it.
- In teams without an advisor, `fleet ask` fails immediately: work with the team only.

## Scaling (supervisor; the user may also do this)
- `fleet worker add [N] [--role reviewer] [--harness claude|opencode] [--model M]` — new independent agent sessions in new panes. Without --harness/--model, fleet fills the configured worker groups that are short first. Max is `workers.maxCount`.
- `fleet worker stop worker-NN` — graceful: idle workers stop now, busy ones after their current turn.
- `fleet worker kill worker-NN` — immediate; its processes are cleaned up.
- `fleet worker restart worker-NN` — restart the process and resume the same conversation session.
- `fleet worker resume worker-NN` — bring back a stopped worker with its old session.
- `fleet scale N` — set the number of running workers (shrinks idle workers first).
- Workers that the user stopped must not be restarted by agents.

## Do not
- Do not run `herdr server ...`, `herdr workspace close`, `fleet stop`, or global `pkill`/`killall` — stopping the whole team is the user's decision.
- Do not approve permission prompts for other agents.
