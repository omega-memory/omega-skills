---
name: qa-test-design
description: "Test quality engineering: feature decomposition into test cases, boundary analysis, assertion quality, flaky test prevention, test architecture. Use before writing tests to design what to test and how. Triggers: test design, test plan, what should I test, test cases, boundary testing, edge cases, test architecture, flaky tests, test quality."
---

# QA Test Design & Quality Engineering

Design high-quality tests before writing them. This skill covers **what** and **how** to test.

## The Rule

**8 deep tests beat 20 shallow tests.** Every test should justify its existence by covering a distinct behavior, boundary, or failure mode. If two tests exercise the same code path with similar inputs, one is redundant.

## Step 1: Feature Decomposition

Break the feature into testable behaviors. Use this template:

```
Feature: [name]
============================================
Positive Cases (happy path):
  1. [expected input] -> [expected output]
  2. [variant input] -> [variant output]

Negative Cases (rejection):
  1. [invalid input] -> [expected error/rejection]
  2. [unauthorized access] -> [403/error]

Boundary Cases (edges):
  1. [minimum valid input] -> [expected output]
  2. [maximum valid input] -> [expected output]
  3. [just below minimum] -> [rejection]
  4. [just above maximum] -> [rejection]

Error Cases (failure modes):
  1. [dependency unavailable] -> [graceful degradation]
  2. [timeout] -> [retry or error]
  3. [corrupt data] -> [safe rejection]

State Transitions:
  1. [initial state] -> [action] -> [final state]
  2. [state A] -> [invalid action] -> [state A unchanged]
============================================
```

### Decomposition Checklist

- [ ] Every public method/endpoint has at least one positive and one negative test
- [ ] Every conditional branch has a test that exercises it
- [ ] Every error handling path has a test that triggers it
- [ ] Boundary values identified for all numeric/string inputs
- [ ] State transitions mapped if the feature is stateful

## Step 2: Boundary Analysis

For every input parameter, identify:

| Parameter | Type | Min | Max | Special Values |
|-----------|------|-----|-----|---------------|
| `name` | string | 1 char | 255 chars | empty, whitespace-only, unicode, emoji |
| `count` | int | 0 | 10000 | -1, MAX_INT, float |
| `email` | string | a@b.c | 254 chars | no @, double @, special chars |
| `date` | datetime | epoch | far future | leap day, DST transition, midnight |

### Boundary Test Pattern

For each boundary, write tests at these points:
- **At minimum**: `count = 0` (should pass)
- **Below minimum**: `count = -1` (should reject)
- **At maximum**: `count = 10000` (should pass)
- **Above maximum**: `count = 10001` (should reject)
- **Typical**: `count = 42` (should pass, sanity check)

## Step 3: Assertion Quality

### Assertion Types

| Type | When to Use | Example |
|------|------------|---------|
| **State assertion** | Verify output matches expected value | `assert result == expected` |
| **Behavioral assertion** | Verify side effects occurred | `mock_db.insert.assert_called_once_with(data)` |
| **Structural assertion** | Verify shape of complex output | `assert "id" in result and isinstance(result["id"], str)` |
| **Negative assertion** | Verify something did NOT happen | `assert not mock_email.send.called` |
| **Exception assertion** | Verify correct error raised | `with pytest.raises(ValueError, match="too long")` |

### Assertion Rules

1. **One logical assertion per test.** Multiple `assert` statements are fine if they verify the same logical outcome (e.g., checking both status code and body of an API response).
2. **Assert the right thing.** Don't assert implementation details (internal method called); assert observable behavior (correct output returned).
3. **Use precise matchers.** `assert result == 42` not `assert result > 0`. `match="specific message"` not bare `pytest.raises(Exception)`.
4. **Avoid snapshot tests for logic.** Snapshots are for UI rendering, not for verifying business logic.

### Weak vs Strong Assertions

| Weak (avoid) | Strong (prefer) |
|--------------|-----------------|
| `assert result is not None` | `assert result == expected_value` |
| `assert len(items) > 0` | `assert len(items) == 3` |
| `pytest.raises(Exception)` | `pytest.raises(ValueError, match="invalid email")` |
| `assert "error" in response` | `assert response.status == 400 and response.json()["code"] == "INVALID_INPUT"` |
| `assert mock.called` | `mock.assert_called_once_with(expected_args)` |

## Step 4: Test Architecture

### Fixture Design

```python
# Good: focused fixtures that compose
@pytest.fixture
def user():
    return User(name="test", email="test@example.com")

@pytest.fixture
def authenticated_user(user):
    user.authenticate("valid_token")
    return user

# Bad: god fixture that does everything
@pytest.fixture
def setup_everything():
    db = create_db()
    user = create_user(db)
    token = authenticate(user)
    # ... 20 more lines
    return db, user, token, ...
```

### Factory Pattern (for varying test data)

```python
def make_user(**overrides):
    defaults = {"name": "test", "email": "test@example.com", "role": "user"}
    return User(**{**defaults, **overrides})

# Tests are clear about what varies:
def test_admin_access():
    admin = make_user(role="admin")
    assert admin.can_access("/admin")

def test_user_denied():
    user = make_user(role="user")
    assert not user.can_access("/admin")
```

### Test Isolation Rules

1. **No shared mutable state** between tests. Each test gets fresh state.
2. **No test ordering dependencies.** Tests must pass in any order.
3. **No file system side effects.** Use `tmp_path` fixture or in-memory alternatives.
4. **No network calls in unit tests.** Mock external services.
5. **Database tests use transactions.** Rollback after each test.

## Step 5: Flaky Test Prevention

### Common Causes & Fixes

| Cause | Symptom | Fix |
|-------|---------|-----|
| **Time dependence** | Fails around midnight/DST | Freeze time with `freezegun` or `time_machine` |
| **Random ordering** | Passes alone, fails in suite | Remove shared state, use fresh fixtures |
| **Race conditions** | Intermittent in CI | Use proper synchronization, avoid `sleep()` |
| **Floating point** | `0.1 + 0.2 != 0.3` | Use `pytest.approx()` or integer math |
| **Timezone** | Fails in CI (UTC) but passes locally | Explicitly set timezone in tests |
| **File system ordering** | Different order on different OS | Sort results before comparing |
| **Port conflicts** | Fails when parallel tests bind same port | Use dynamic port allocation |

### Flaky Test Checklist

Before marking a test as complete:
- [ ] Does it pass 10 runs in a row? (`pytest --count=10` with `pytest-repeat`)
- [ ] Does it pass with `pytest -p no:randomly` (fixed order)?
- [ ] Does it pass with `pytest --randomly-seed=X` (different random orders)?
- [ ] Does it clean up after itself (no temp files, no zombie processes)?
- [ ] Does it work in a fresh environment (no local state dependency)?

## Step 6: Race Condition Awareness

For concurrent/async code:

| Pattern | Test Strategy |
|---------|--------------|
| Producer/consumer | Test with controlled ordering: produce first, then consume |
| Shared resource access | Use lock assertions or thread-safe counters |
| Async event handling | Use `asyncio` test utilities with explicit event ordering |
| Database concurrent writes | Test with explicit transaction isolation |

### Concurrency Test Template

```python
async def test_concurrent_writes_dont_lose_data():
    """Verify that N concurrent writes all succeed without data loss."""
    store = create_store()
    n_writers = 10

    async def write(i):
        await store.put(f"key_{i}", f"value_{i}")

    await asyncio.gather(*[write(i) for i in range(n_writers)])

    # All writes should be present
    for i in range(n_writers):
        assert await store.get(f"key_{i}") == f"value_{i}"
```

## Output Format

```
Test Design: [feature name]
============================================
Total test cases:    14
  Positive:          4
  Negative:          3
  Boundary:          4
  Error:             2
  State transition:  1

Boundary parameters: count (0-10000), name (1-255 chars)
Flaky risk:          LOW (no time/network/concurrency)

Test cases:
  1. [positive] valid input returns expected output
  2. [positive] alternate valid input works
  3. [negative] empty input rejected with ValueError
  4. [negative] unauthorized user gets 403
  5. [boundary] count=0 accepted (minimum)
  6. [boundary] count=-1 rejected (below minimum)
  7. [boundary] count=10000 accepted (maximum)
  8. [boundary] count=10001 rejected (above maximum)
  9. [error] database unavailable returns graceful error
  10. [error] timeout after 5s returns timeout error
  11. [state] initial -> activate -> active
  12. [negative] name with only whitespace rejected
  13. [positive] unicode name accepted
  14. [negative] duplicate key returns conflict error
============================================
Ready to implement.
```

## Integration with Other Skills

### architecture
Architecture designs the system; QA test design ensures the design is testable. Invoke during architecture to identify test requirements early.

### refactoring
Design characterization tests before refactoring to lock in existing behavior.

### debugging-triage
When a flaky test is identified, use debugging-triage to investigate the root cause using the flaky test checklist from Step 5.

## Common Mistakes

| Mistake | Prevention |
|---------|------------|
| Testing implementation, not behavior | Assert outputs and side effects, not internal calls |
| One test per method | One test per behavior; a method may have 5+ behaviors |
| Copying test data everywhere | Use factories and fixtures |
| Testing framework code | Don't test that Django ORM saves correctly; test your logic |
| 100% coverage as the goal | Coverage is a floor, not a ceiling; focus on meaningful tests |
| No negative tests | Always test what should NOT happen alongside what should |
