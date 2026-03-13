---
name: post-incident
description: "Use when a production incident has been resolved and needs structured post-mortem analysis to prevent recurrence."
---

# Post-Incident Analysis

## Procedure

1. Gather: logs, timestamps, error messages, deploy history
2. Fill in each required section below
3. Run 5-whys on root cause
4. Assign action items to specific destinations

## Required Sections

### Timeline
| Time | Event |
|------|-------|
| T+0  | First alert / error observed |
| T+?  | Investigation started |
| T+?  | Root cause identified |
| T+?  | Fix deployed |
| T+?  | Confirmed resolved |

### Root Cause (5-Whys)

1. **Why** did the failure occur? ->
2. **Why** was that possible? ->
3. **Why** wasn't it caught earlier? ->
4. **Why** didn't monitoring/tests prevent it? ->
5. **Why** was that gap in place? ->

Root cause category: `[config | state | resource | build | auth | dependency]`

### Blast Radius
- **Users affected**: (count or scope)
- **Duration**: (time from first error to resolution)
- **Data impact**: (none / read-only degraded / writes lost)
- **Downstream**: (systems or services affected)

### Fix Applied
- What changed (file paths, config values)
- How verified (test, manual check, monitoring)

### Prevention
Each action item targets exactly one destination:

| Action | Destination | Priority |
|--------|-------------|----------|
| Add configuration guard | Config / env validation | P0 |
| Add automated test | `tests/` | P1 |
| Add monitoring/alerting | Monitoring system | P0 |
| Update documentation | Project docs / runbooks | P1 |
| Add CI gate | CI/CD pipeline | P0-P1 |

## Incident Type Reference

| Incident Type | Common Root Cause | First Check |
|---------------|-------------------|-------------|
| DB connection errors | Singleton going stale; no reconnect logic | Connection pool config, keepalive |
| Server unreachable | Port conflict; process crash; stdio mismatch | `ps aux`, port scan, server logs |
| Memory leak | Unbounded cache; no cleanup on model unload | `top`/`leaks`, allocation pattern |
| Deploy failure | Git author mismatch; missing build step | `git config`, build script order |
| Build failure | Missing codegen step; stale cache | Build tool generate step, `--force` flag |
| Auth/permission error | Token expiry; env var missing; team mismatch | `.env`, deploy platform settings |
| Silent data corruption | Write without validation; race condition | Schema constraints, locking |

## Rules

- Fill ALL sections. Mark unknowns as `[UNKNOWN — needs investigation]`, never skip.
- Timelines use UTC or relative (T+0) format.
- Every post-mortem produces at least one automated guard (test, healthcheck, or CI gate).
- If the same incident type recurs, escalate the prevention tier (manual rule -> automated guard -> CI gate).

## See Also

- Use the debugging-triage skill for the initial investigation before running this post-mortem.
