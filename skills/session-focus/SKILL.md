---
name: session-focus
description: "Use when starting any task to prevent goal drift — especially for multi-step work, agent-dispatched tasks, or sessions where scope creep is likely."
---

# Session Focus — Anti-Goal-Drift Guard

**Guiding principle: When in doubt, do less, not more.**

## Core Pattern

**At task start**, register exactly 3-5 keywords that define the task boundary. Every 7 tool calls, run a self-check. Additionally, perform an immediate drift check when opening any file not mentioned in the original request.

## Check Cycle

```
START TASK
  │
  ├─► Register keywords (3-5 specific nouns — prefer proper nouns, function/component names, file paths)
  │
  ├─► Do work
  │     │
  │     ├─► Every 7 tool calls (or on opening unreferenced file): DRIFT CHECK
  │     │     │
  │     │     ├─ 2+ keywords in recent work? ──► Continue
  │     │     │
  │     │     └─ 0-1 keywords? ──► STOP. Re-read original request.
  │     │           │
  │     │           ├─ Work aligns with ORIGINAL REQUEST? Fix keywords (they were poorly chosen).
  │     │           └─ Work diverged from ORIGINAL REQUEST? Abandon current path. Return to task.
  │     │
  │     └─► Loop
  │
  └─► COMPLETE: Verify deliverable matches original request. If mismatch:
        (a) List requested vs delivered, (b) Complete missing items, (c) Do NOT add extras.
```

## Rules (No Exceptions)

1. **Keywords are a contract.** Do not update them to match drift — only to reflect a genuine user-approved scope change.
2. **"Related" is not "requested."** Adjacent work that wasn't asked for is drift. Period.
3. **Blocker = produces an error you cannot work around.** "It would be better if..." is not a blocker. "The code is messy but works" is not a blocker. Only "this produces an error I cannot work around" qualifies. If a blocker fix requires more than 5 tool calls, STOP — report it to the user as a separate task.
4. **Subagents inherit keywords.** Include in subagent prompts: `FOCUS KEYWORDS: [keywords]. Do not work outside this scope.` Scope each subagent to a SINGLE deliverable. After return, verify output matches dispatched scope.
5. **No silent scope expansion.** If scope must grow, state it explicitly and get approval. Continue original scope while awaiting approval. If approved, append new keywords. If denied, abandon the tangent completely.

## Rationalization Table

| Excuse | Reality | Action |
|---|---|---|
| "This is related work" | Related != requested | Stop. Return to task. |
| "I need to fix this first" | Does it produce an error? (see Rule 3) | If no error, skip. |
| "The user implied this" | Did they say it? | If not stated, don't do it. |
| "While I'm here..." | Classic drift trigger | Never act on this thought. |
| "This will only take a minute" | Irrelevant — it's off-task | Stop. Return to task. |
| "I found a bug/issue" | Report it, don't fix it | Note it, continue task. |
| "This is a prerequisite" | Does task literally error without it? | If no error, skip. |
| "I need to understand how this works" | Understanding is not delivering | 3-tool-call investigation budget. Then decide or ask. |
| "I need to set this up first" | Is the setup required or gold-plating? | Write core change first. Add infra only if it won't work without it. |

## Red Flags (Self-Detection)

- Editing files not mentioned in the original request
- Opening new search threads unrelated to keywords
- Writing code that solves a different problem
- Spending 3+ tool calls without producing task-relevant output
- Feeling the urge to "clean up" or "improve" something nearby
- Creating files the user didn't ask for
- Investigating a tangent "just to understand"

## Drift Detection Heuristic

After every 7 tool calls, mentally check:

> Of my last 7 tool calls, how many touched files, searches, or content containing at least 2 of my registered keywords?

- **5-7**: On track.
- **3-4**: Caution. Re-read original request.
- **0-2**: **DRIFTING.** Stop immediately. Re-read request. Discard current work path if off-task.

## Keyword Registration

At task start, state:
```
FOCUS KEYWORDS: [keyword1, keyword2, keyword3, ...]
```

Keywords must be specific enough that a random file in the repo would NOT match 2+ of them. Prefer proper nouns (component names, function names, file paths) over common nouns like "code", "fix", "update".

This is your contract for the session. Honor it.
