---
name: refactoring
description: "Use when code needs restructuring without changing behavior. Triggers: refactor, extract method, rename, move module, inline, simplify, clean up code, restructure, reduce duplication, god class, long method, too many parameters."
---

# Refactoring

Structured approach to changing code structure without changing behavior. Every step is verified before proceeding.

## The Rule

**Never change structure and behavior in the same step.** If you need to add a feature AND refactor, do the refactoring first (with tests proving no behavior change), commit, then add the feature.

## Bundled Files

- `REFACTORING-CATALOG.md` — Detailed recipes per pattern with Python and TypeScript examples, checklists, and common pitfalls

## Workflow

```dot
digraph refactoring {
  rankdir=TB;
  node [shape=box];

  discover [label="Phase 0: Discover\n(optional)"];
  plan [label="Phase 1: Plan"];
  baseline [label="Phase 2: Baseline"];
  execute [label="Phase 3: Execute"];
  verify [label="Phase 4: Verify"];
  report [label="Phase 5: Report"];
  done [label="Done" shape=doublecircle];

  user_target [label="User specified\ntarget?" shape=diamond];
  user_approve [label="User approves\nplan?" shape=diamond];
  tests_pass [label="Tests pass?" shape=diamond];
  scope_large [label="Scope L?" shape=diamond];

  discover -> plan;
  user_target -> discover [label="no"];
  user_target -> plan [label="yes"];
  plan -> scope_large;
  scope_large -> user_approve [label="S/M"];
  scope_large -> "Write detailed plan" [label="yes"];
  "Write detailed plan" -> user_approve;
  user_approve -> baseline [label="yes"];
  user_approve -> plan [label="revise"];
  baseline -> execute;
  execute -> tests_pass;
  tests_pass -> execute [label="yes, next step"];
  tests_pass -> "Revert + retry smaller" [label="no"];
  "Revert + retry smaller" -> execute;
  execute -> verify [label="all steps done"];
  verify -> report -> done;
}
```

**Every phase is gated.** Present results, get user approval, then proceed.

---

## Phase 0: Discover (Optional)

Skip if the user already specified a refactoring target. Use when pointed at a file or module with "clean this up" or "refactor this."

Scan the target for refactoring signals:

| Signal | Threshold | Suggested Pattern |
|--------|-----------|-------------------|
| Function length | > 30 lines | Extract Method |
| File length | > 500 lines | Extract Module |
| Parameter count | > 5 params | Introduce Parameter Object |
| Nesting depth | > 4 levels | Flatten Conditional / Extract |
| Duplicated blocks | 3+ occurrences | Extract shared helper |
| Class method count | > 15 methods | Extract Class |
| Import count | > 20 imports | Extract Module (file does too much) |

Present top 3 opportunities ranked by impact (how much cleaner) vs risk (how many callers):

```
Discovery: src/services/data_store.py
================================================
1. Extract Module — metrics logic (lines 3950-4044)
   Impact: HIGH (94 lines, self-contained)
   Risk: LOW (2 internal callers)

2. Extract Method — _clean_stale_sessions (lines 1100-1155)
   Impact: MEDIUM (55 lines, nested loops)
   Risk: LOW (1 caller)

3. Introduce Parameter Object — register_session (6 params)
   Impact: LOW (readability only)
   Risk: MEDIUM (public API change)
================================================
```

**Gate:** User selects a target (or provides their own).

---

## Phase 1: Plan

Name the pattern, assess risk, estimate scope.

### 1a. Identify Pattern

Load the specific recipe from `REFACTORING-CATALOG.md`. Common patterns:

| Pattern | When to Use | Risk |
|---------|-------------|------|
| Extract Method | Function > 20 lines or doing multiple things | Low |
| Extract Module | File > 500 lines or mixing concerns | Medium |
| Rename | Name doesn't communicate intent | Low |
| Inline | Abstraction adds complexity without value | Low |
| Move | Code is in the wrong module/directory | Medium |
| Replace Conditional with Polymorphism | Complex if/elif chains on type | High |
| Introduce Parameter Object | Function takes > 5 related parameters | Medium |
| Flatten Nested Conditionals | > 3 levels of nesting | Low |
| Remove Dead Code | Unreachable or unused code | Low |
| Extract Class | Class with > 15 methods or mixed responsibilities | High |

### 1b. Assess Risk and Scope

```bash
# Count callers / importers (blast radius)
grep -r "from.*target_module.*import\|import.*target_module" src/ --include="*.py" -l | wc -l

# Count test coverage of target
grep -r "target_function\|TargetClass" tests/ --include="*.py" -l | wc -l
```

**Risk score** (1-5):

| Factor | Low (1) | Medium (3) | High (5) |
|--------|---------|------------|----------|
| Pattern risk | Rename, Inline | Extract Module, Move | Replace Conditional, Extract Class |
| Callers | 0-2 files | 3-10 files | 10+ files |
| Test coverage | Well tested | Partially tested | No tests |

Average the three factors. Round up.

**Scope estimate:**
- **S** (1-2 steps): Rename, Inline, Remove Dead Code
- **M** (3-5 steps): Extract Method, Flatten Conditional
- **L** (6+ steps): Extract Module, Move, Extract Class — **recommend writing a detailed plan first**

### 1c. Present Plan

```
Refactoring Plan
================================================
Pattern:    Extract Method
Target:     src/services/data_store.py:245-310
Reason:     65-line method handling both validation and persistence
Expected:   Two methods: validate_input() and persist_to_db()
Risk:       2/5 (low pattern risk, 3 callers, well tested)
Scope:      M (4 steps)
Blast radius: 3 files import target
================================================
```

**Gate:** User approves. For Scope L, recommend writing a detailed plan first.

---

## Phase 2: Baseline

Establish test proof that current behavior is captured.

### 2a. Run Existing Tests

```bash
# Python
pytest -x tests/ -q
# TypeScript
npm test  # or: npx vitest run
```

Record exact output: "246 passed in 1.23s"

### 2b. Write Characterization Tests (if needed)

If the target code has no tests, write them before touching anything:

```python
def test_current_behavior_of_target():
    """Characterization test: documents existing behavior before refactoring."""
    result = target_function(known_input)
    assert result == observed_output  # Whatever it actually returns
```

Rules:
- Test the **public interface** only
- Cover happy path + 2 edge cases minimum
- Include error handling paths
- Do NOT fix bugs — document them as comments
- Tests must PASS against current code

### 2c. Snapshot Public API Surface

Record what's exported so you can verify it's unchanged later:

```bash
# Python: exported names
python3 -c "import target_module; print([x for x in dir(target_module) if not x.startswith('_')])"

# TypeScript: exported names
grep -E "^export " src/target.ts
```

**Gate:** Tests pass. Baseline recorded. API surface documented.

---

## Phase 3: Execute

Each step must be:
1. A single, named transformation
2. Completable in under 5 minutes
3. Independently verifiable (tests still pass)
4. Committable on its own

### Step Template

```
Step N: [Pattern Name] — [specific target]
1. Make the change
2. Run tests: pytest -x tests/ -q
3. Verify: same test count, all passing
4. If tests fail: REVERT immediately, analyze why
```

### Revert Protocol

If tests fail after any step:
1. **Do not debug.** Revert immediately: `git checkout -- <file>`
2. Analyze why — was the step too large?
3. Break into smaller steps
4. Retry

### Commit Cadence

- Scope S: commit once after all steps
- Scope M: commit after every 2-3 successful steps
- Scope L: commit after every step

### Language-Specific Moves

Load the relevant recipe from `REFACTORING-CATALOG.md` for detailed checklists. Key gotchas:

**Python:**
- Update `__init__.py` re-exports when moving code
- Fix relative imports after module extraction
- Preserve `__all__` export list

**TypeScript:**
- Update barrel exports (`index.ts`) when moving code
- Fix path aliases after file moves
- Preserve default vs named export distinction

---

## Phase 4: Verify

After all steps complete:

### 4a. Tests Match Baseline

```bash
pytest -x tests/ -q
# Before: 246 passed in 1.23s
# After:  246 passed in 1.20s  <- count must match (or increase if you added characterization tests)
```

If test count **decreased**: STOP. A test was accidentally broken.

### 4b. Lint Clean

```bash
# Python
ruff check src/
# TypeScript
npx eslint src/
```

### 4c. Imports Resolve

```bash
# Python: check no broken imports
python3 -c "import target_module"
# TypeScript: type check
npx tsc --noEmit
```

### 4d. API Surface Unchanged

Compare with Phase 2 snapshot. All public names, signatures, and return types must be identical.

### 4e. No Stale References

For Move/Extract Module patterns:
```bash
# Ensure no references to old location remain
grep -r "old_module_name\|old_function_name" src/ --include="*.py"
```

---

## Phase 5: Report

```
Refactoring Complete
================================================
Pattern:     Extract Method
Target:      src/services/data_store.py
Steps:       4 executed, 0 reverted
Tests:       246/246 passing (unchanged)
Lint:        Clean
Files changed: 2 (data_store.py, test_store.py)

Changes:
- Extracted _validate_input() (lines 245-270)
- Extracted _persist_to_db() (lines 271-310)
- Original store_data() now delegates to both
- No public API changes

Metrics:
- Longest function: 65 -> 28 lines
- Total file lines: 890 -> 895 (+5 from signatures)
================================================
```

---

## Common Mistakes

| Mistake | Prevention |
|---------|------------|
| Refactoring and adding features simultaneously | The Rule: never mix structural and behavioral changes |
| No tests before refactoring | Phase 2 is mandatory, not optional |
| Large steps | Break into steps completable in < 5 minutes |
| Not reverting on test failure | Revert immediately, analyze, retry smaller |
| Changing public API during refactoring | Phase 4d checks API surface unchanged |
| Skipping linter after refactoring | Dead imports are common artifacts |
| Scope L without a plan | Phase 1 recommends writing a detailed plan for 6+ steps |

## Integration with Other Skills

- **session-focus**: Register refactoring keywords to prevent scope drift during execution
- **debugging-triage**: If tests fail during Phase 3, revert first, then debug
- **qa-test-design**: Design characterization tests for Phase 2 when coverage is missing
