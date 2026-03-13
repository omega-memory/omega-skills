---
name: debugging-triage
description: "Use when investigating bugs, errors, or unexpected behavior. Triggers: fix, debug, error, crash, broken, not working, 500, timeout, locked, stale, failing test, regression, investigate bug."
---

# Debugging & Triage

Structured approach to diagnosing and fixing bugs. Measure twice, cut once — identify root cause before writing any fix.

## Workflow

```dot
digraph triage {
  rankdir=TB;
  node [shape=box];

  reproduce [label="Phase 1: Reproduce"];
  classify [label="Phase 2: Classify"];
  isolate [label="Phase 3: Isolate"];
  root_cause [label="Phase 4: Root Cause"];
  fix [label="Phase 5: Fix"];
  guard [label="Phase 6: Guard"];
  done [label="Done" shape=doublecircle];

  known [label="Known pattern?" shape=diamond];
  confirmed [label="Root cause\nconfirmed?" shape=diamond];
  tests_pass [label="Tests pass?" shape=diamond];

  reproduce -> classify;
  classify -> known;
  known -> fix [label="yes, known fix"];
  known -> isolate [label="no"];
  isolate -> root_cause;
  root_cause -> confirmed;
  confirmed -> fix [label="yes"];
  confirmed -> isolate [label="no, dig deeper"];
  fix -> tests_pass;
  tests_pass -> guard [label="yes"];
  tests_pass -> fix [label="no, revise"];
  guard -> done;
}
```

---

## Phase 1: Reproduce

Get the exact error before anything else.

**Collect:**
1. **Error message** — exact text, stack trace if available
2. **Trigger** — what action causes it (API call, page load, CLI command, etc.)
3. **Frequency** — always, intermittent, or first-time?
4. **Environment** — which component (server, client, database, CI)?

**For intermittent bugs:**
- Check if it correlates with concurrency (multiple processes/threads active?)
- Check timing (startup race? long-running session?)
- Check database state (locked? corrupted? oversized?)

**Gate:** Can reproduce the error OR have the exact error message/stack trace.

---

## Phase 2: Classify

Match against known failure patterns for your project. Common categories:

| Symptom | Check Category |
|---------|---------------|
| `database is locked` | SQLite concurrency / WAL mode |
| Server slow/crash at startup | Multi-process conflicts, port binding |
| Unexpected exit code | Process management, signal handling |
| `attribute error` on data | Type mismatch, schema drift |
| API 500 error | Server-side exception, missing env var |
| Missing/incomplete data | Query limits, pagination, sync issues |
| Test fails after schema change | Hardcoded counts, stale fixtures |

**If pattern matches:** Jump to Phase 5 with the known fix.
**If no match:** Proceed to Phase 3.

---

## Phase 3: Isolate

Narrow the problem to a specific file and function.

### Layer Identification

```
Which layer is failing?
+-----------+  +----------+  +----------+  +---------+
| Backend   |->| Handler  |->| API      |->| Client  |
| logic     |  | layer    |  | route    |  | UI      |
+-----------+  +----------+  +----------+  +---------+
      |              |              |
+-----------+  +----------+  +----------+
| Database  |  | Queue /  |  | External |
|           |  | Events   |  | service  |
+-----------+  +----------+  +----------+
```

### Techniques

**Check recent changes:**
```bash
git log --oneline -10 src/<suspected_file>
git diff HEAD~5 -- src/<suspected_file>
```

**Check logs:**
```bash
# Application logs
tail -50 logs/app.log 2>/dev/null

# Quick import/syntax test
python3 -c "from myapp.module import function; print(function(test_args))"
```

**Check database state:**
```bash
# SQLite example
python3 -c "
import sqlite3, os
db_path = 'path/to/app.db'
conn = sqlite3.connect(db_path)
wal = db_path + '-wal'
print('WAL size:', os.path.getsize(wal) if os.path.exists(wal) else 0)
print('Tables:', [r[0] for r in conn.execute(\"SELECT name FROM sqlite_master WHERE type='table'\").fetchall()])
"
```

**Gate:** Identified the specific file, function, and line range.

---

## Phase 4: Root Cause

Identify **why** the bug exists, not just **what** fails.

### Common Root Cause Patterns

| Pattern | Example |
|---------|---------|
| **Race condition** | Two processes claim the same resource |
| **Stale state** | Module-level flag not updated after fallback |
| **Missing migration** | Schema version bumped but column not added |
| **Silent truncation** | API response limit cutting off data |
| **Type mismatch** | String expected, got bytes/int/tuple |
| **Lock scope too wide** | Cleanup inside the same lock as writes |
| **Fallback chain wrong** | Fallback to heavy/unavailable dependency |
| **Hardcoded assumption** | Local paths in deployed/serverless code |

### Verification

Before writing a fix, confirm the root cause:
1. Can you explain WHY this specific input triggers the bug?
2. Can you predict what other inputs would also trigger it?
3. Does the fix address the root cause, not just the symptom?

**Gate:** Root cause identified and can be explained in one sentence.

---

## Phase 5: Fix

### Deviation Classification

Classify the fix before applying it. This determines whether you proceed or stop.

| Class | Examples | Action |
|-------|----------|--------|
| **Trivial** (auto-fix) | Missing import, typo, null check, wrong variable name, off-by-one | Fix immediately, note in commit message |
| **Structural** (fix + explain) | New function, changed signature, added parameter, new error path | Fix, explain the reasoning, show before/after |
| **Architectural** (stop + present) | New DB column, new module, changed data flow, new dependency, schema migration | STOP. Present the diagnosis and proposed fix. Wait for approval. |

If unsure, treat it as one level higher (trivial -> structural, structural -> architectural).

**Rules:**
- Minimal change — fix the bug, don't refactor surrounding code
- Before/after evidence — show the error before, show it resolved after
- Don't fix bugs you aren't investigating — note them, file separately

### Fix Verification

```bash
# Run targeted tests
pytest tests/test_<relevant>.py -x -q

# Run full suite to check for regressions
pytest tests/ -x -q
```

**Gate:** Fix applied, tests pass, no regressions.

---

## Phase 6: Guard

Prevent the same bug from happening again.

1. **Write a regression test** that would have caught the bug:
   ```python
   def test_bug_description(self):
       """Regression test for [description]. Fixed in [commit]."""
       # Reproduce the conditions that caused the bug
       result = function_that_broke(edge_case_input)
       assert result["expected_field"] == expected_value
   ```

2. **Document the lesson** in your project's known issues or decision log if it reveals an architectural pattern worth remembering.

---

## Quick Debugging Commands

| What | Command |
|------|---------|
| Test single file | `pytest tests/test_<name>.py -x -q` |
| Test with output | `pytest tests/test_<name>.py -x -s` |
| Recent changes | `git log --oneline -10 <file>` |
| Blame a line | `git blame -L <start>,<end> <file>` |
| Check imports | `python3 -c "from myapp.module import name"` |

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Fixing symptoms instead of root cause | Phase 4 requires explaining WHY |
| Not checking for regressions | Always run full test suite |
| Trying to fix while investigating | Finish diagnosis first, then fix |
| Skipping the regression test | Phase 6 prevents recurrence |

## See Also

- After resolving an incident, run the post-incident skill for structured post-mortem.
