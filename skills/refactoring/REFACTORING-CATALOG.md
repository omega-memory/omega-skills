# Refactoring Catalog

Detailed recipes for each refactoring pattern. Loaded on-demand from SKILL.md Phase 1.

---

## 1. Extract Method

### When to Use
Function does multiple things, or is longer than 30 lines. Look for comments that say "Step 1:", "Now we...", or blank lines separating logical sections — each section is a candidate.

### Python

```python
# BEFORE
def process_order(order):
    # Validate
    if not order.items:
        raise ValueError("Empty order")
    if order.total < 0:
        raise ValueError("Negative total")

    # Calculate discount
    discount = 0
    if order.customer.is_premium:
        discount = order.total * 0.1
    elif order.total > 100:
        discount = order.total * 0.05

    # Persist
    order.discount = discount
    order.final_total = order.total - discount
    db.save(order)
    return order

# AFTER
def process_order(order):
    _validate_order(order)
    order.discount = _calculate_discount(order)
    order.final_total = order.total - order.discount
    db.save(order)
    return order

def _validate_order(order):
    if not order.items:
        raise ValueError("Empty order")
    if order.total < 0:
        raise ValueError("Negative total")

def _calculate_discount(order):
    if order.customer.is_premium:
        return order.total * 0.1
    if order.total > 100:
        return order.total * 0.05
    return 0
```

### TypeScript

```typescript
// BEFORE
function processOrder(order: Order): Order {
  // validation block...
  // discount block...
  // persist block...
}

// AFTER — same structure, use private methods if in a class
function processOrder(order: Order): Order {
  validateOrder(order);
  order.discount = calculateDiscount(order);
  order.finalTotal = order.total - order.discount;
  await db.save(order);
  return order;
}
```

### Pitfalls
- **Closures over mutable state**: If the extracted code mutates local variables, pass them as parameters and return the new values — don't rely on closure
- **Decorators**: If the original function has decorators (e.g., `@retry`), the decorator stays on the outer function, not the extracted one
- **Error handling**: Keep try/except in the caller unless the extracted function has its own error semantics

### Checklist
- [ ] New method has a descriptive verb-phrase name
- [ ] Parameters are the minimum needed (not passing whole objects for one field)
- [ ] Return type is explicit
- [ ] Original function calls the new one
- [ ] Tests pass unchanged

---

## 2. Extract Module / Extract File

### When to Use
File exceeds 500 lines, or mixes unrelated concerns (e.g., a file handling both HTTP routing and database queries). Look for natural seams: groups of functions that share imports and call each other but don't interact with the rest of the file.

### Steps

1. **Identify the seam**: which functions/classes form a cohesive group?
2. **Create new file** with the group
3. **Move imports** needed by the group
4. **Add re-export** from original module's `__init__.py` (Python) or `index.ts` (TypeScript) to preserve public API
5. **Update internal imports** within the original file to use the new module
6. **Test**: all existing imports and tests must work unchanged

### Python Recipe

```python
# BEFORE: src/services/coordinator.py (4200 lines)
# Contains: session management, metrics, handoffs

# STEP 1: Create src/services/coord_metrics.py
# Move: record_metric(), get_metrics(), _prune_metrics(), METRICS_RETENTION_DAYS

# STEP 2: In coordinator.py, replace moved code with import
from services.coord_metrics import CoordMetricsMixin

# STEP 3: Update __init__.py if metrics were re-exported
# In src/services/__init__.py:
from services.coord_metrics import record_metric  # preserve public API
```

### TypeScript Recipe

```typescript
// BEFORE: src/services/api.ts (800 lines)

// STEP 1: Create src/services/api-auth.ts
// Move auth-related functions

// STEP 2: Re-export from original barrel
// In src/services/index.ts:
export { authenticateUser, refreshToken } from './api-auth';

// STEP 3: Update internal imports
import { authenticateUser } from './api-auth';
```

### Pitfalls
- **Circular imports**: The most common failure. If A imports from B and B imports from A after the split, you need a third module or to restructure
- **Python relative imports**: After moving code, relative imports (`.utils`) may break — switch to absolute imports
- **TypeScript path aliases**: If `@/services/api` was aliased, the alias may need updating in `tsconfig.json`
- **`__all__` / barrel exports**: Forgetting to re-export breaks downstream importers silently (no error until runtime)

### Checklist
- [ ] New file has a clear, single responsibility
- [ ] All imports in new file resolve
- [ ] Original file imports from new file (no duplication)
- [ ] Re-exports preserve public API surface
- [ ] No circular imports
- [ ] Tests pass with zero changes to test files

---

## 3. Rename

### When to Use
Name doesn't communicate intent. Variables named `data`, `result`, `tmp`, `x`. Functions named `process`, `handle`, `do_thing`.

### Steps

1. **Choose the new name**: should describe WHAT it is, not HOW it's used
2. **Find all references**: `grep -rn "old_name" src/ tests/`
3. **Rename in definition**
4. **Rename all references** (use replace-all in editor or `sed`)
5. **Test**

### Python

```bash
# Find all references
grep -rn "old_name" src/ tests/ --include="*.py"

# Rename (use Edit tool with replace_all=true, not sed)
```

### TypeScript

```bash
# Find all references
grep -rn "oldName" src/ tests/ --include="*.ts" --include="*.tsx"
```

### Pitfalls
- **String references**: Config files, SQL queries, serialized data may reference the old name as a string — grep won't catch these in non-code files
- **Dynamic access**: `getattr(obj, "old_name")` or `obj["oldName"]` won't be caught by simple rename
- **API contracts**: If the name is part of a public API (JSON field, URL path), renaming is a breaking change — not a refactoring

### Checklist
- [ ] New name is descriptive (verb for functions, noun for variables/classes)
- [ ] All references updated (grep returns zero matches for old name)
- [ ] No string-based references remain
- [ ] Tests pass unchanged

---

## 4. Inline

### When to Use
An abstraction (variable, method, class) exists but adds indirection without value. One-line wrapper functions. Variables that are used exactly once right after assignment.

### Python

```python
# BEFORE: unnecessary variable
temp_result = calculate_total(items)
return temp_result

# AFTER
return calculate_total(items)

# BEFORE: one-line wrapper
def get_user_name(user):
    return user.name

# AFTER: inline at call sites
# Replace get_user_name(user) with user.name everywhere
```

### Pitfalls
- **Debugging**: Inlined expressions are harder to inspect in debuggers — only inline if the expression is simple
- **Multiple callers**: If a wrapper is called from 5+ places, inlining creates duplication — leave it

### Checklist
- [ ] Inlined expression is simple and readable
- [ ] No duplication created
- [ ] Tests pass unchanged

---

## 5. Move

### When to Use
A function, class, or constant lives in the wrong module. Symptoms: it imports everything from module B but nothing from its own module A.

### Steps

1. **Copy** the function/class to the new location
2. **Update imports** at the new location
3. **Add re-export** at old location: `from new_module import moved_thing`
4. **Test** — everything should still work via the re-export
5. **Update callers** one by one to import from new location
6. **Remove re-export** once no caller uses old path
7. **Test** again

### Pitfalls
- **Move in two phases**: first add re-export (safe), then update callers (also safe). Never delete before all callers are updated
- **Circular imports**: If moving creates a cycle, you may need to extract a third module
- **Type-only imports**: TypeScript `import type` may need separate handling

### Checklist
- [ ] Function exists at new location
- [ ] Re-export at old location (temporary)
- [ ] All callers updated to new import
- [ ] Re-export removed
- [ ] No references to old location remain
- [ ] Tests pass at each step

---

## 6. Introduce Parameter Object

### When to Use
Function takes more than 5 related parameters. Parameters are always passed together. Multiple functions share the same parameter set.

### Python

```python
# BEFORE
def create_session(session_id, pid, project, task, capabilities, metadata):
    ...

# AFTER
@dataclass
class SessionConfig:
    session_id: str
    pid: int | None = None
    project: str | None = None
    task: str | None = None
    capabilities: list[str] | None = None
    metadata: dict | None = None

def create_session(config: SessionConfig):
    ...
```

### TypeScript

```typescript
// BEFORE
function createSession(sessionId: string, pid: number, project: string, task: string): void

// AFTER
interface SessionConfig {
  sessionId: string;
  pid?: number;
  project?: string;
  task?: string;
}

function createSession(config: SessionConfig): void
```

### Pitfalls
- **Public API change**: This changes function signatures — not safe for public APIs without a deprecation period
- **Over-grouping**: Only group parameters that are semantically related and travel together

### Checklist
- [ ] All grouped parameters are semantically related
- [ ] Default values preserved in the object
- [ ] All callers updated
- [ ] Tests pass

---

## 7. Replace Conditional with Polymorphism

### When to Use
Complex if/elif/switch chains that branch on type or category. Adding a new type means editing the conditional.

### Python

```python
# BEFORE
def calculate_area(shape):
    if shape.type == "circle":
        return math.pi * shape.radius ** 2
    elif shape.type == "rectangle":
        return shape.width * shape.height
    elif shape.type == "triangle":
        return 0.5 * shape.base * shape.height

# AFTER
class Circle:
    def area(self):
        return math.pi * self.radius ** 2

class Rectangle:
    def area(self):
        return self.width * self.height

class Triangle:
    def area(self):
        return 0.5 * self.base * self.height
```

### Pitfalls
- **High risk**: This is a structural AND behavioral boundary — test very thoroughly
- **Serialization**: If objects are serialized/deserialized, polymorphism adds complexity
- **Don't do this for 2-3 branches**: Only worth it for 4+ branches or when new types are frequently added

### Checklist
- [ ] Each class has a single responsibility
- [ ] All branches covered by a class
- [ ] Factory method to create the right type
- [ ] Tests cover each type
- [ ] Old conditional fully removed

---

## 8. Flatten Nested Conditionals

### When to Use
More than 3 levels of if/else nesting. Hard to follow which branch you're in.

### Python

```python
# BEFORE
def process(data):
    if data:
        if data.is_valid:
            if data.has_permission:
                return do_work(data)
            else:
                raise PermissionError()
        else:
            raise ValueError("Invalid")
    else:
        raise ValueError("No data")

# AFTER: early returns (guard clauses)
def process(data):
    if not data:
        raise ValueError("No data")
    if not data.is_valid:
        raise ValueError("Invalid")
    if not data.has_permission:
        raise PermissionError()
    return do_work(data)
```

### Pitfalls
- **Side effects**: If earlier branches have side effects, reordering with guard clauses may change behavior — test carefully
- **else branches with logic**: If the else branches do work (not just return/raise), flattening is harder

### Checklist
- [ ] Guard clauses at the top
- [ ] Happy path at the bottom (un-nested)
- [ ] No behavior change (same inputs -> same outputs)
- [ ] Tests pass unchanged

---

## 9. Remove Dead Code

### When to Use
Unreachable code, unused functions, commented-out blocks, unused imports.

### Detection

```bash
# Python: unused imports and variables
ruff check src/ --select F401,F841

# Python: unused functions (heuristic — check callers)
grep -rn "def suspicious_function" src/ tests/

# TypeScript: unused exports
npx ts-prune
```

### Pitfalls
- **Dynamic dispatch**: `getattr()`, `__getitem__`, reflection — function may be called without a static reference
- **Plugin systems**: Functions registered via decorators or config may appear unused
- **Test utilities**: Functions only used in tests look unused when grepping src/
- **Public API**: Something may be unused internally but part of the published API

### Checklist
- [ ] Confirmed truly unused (not dynamic, not plugin, not API)
- [ ] Removed completely (no commented-out code left behind)
- [ ] Lint clean after removal
- [ ] Tests pass

---

## 10. Extract Class / Split God Class

### When to Use
Class has more than 15 methods, or methods cluster into groups that don't share state.

### Steps

1. **Identify clusters**: group methods by which instance variables they access
2. **Extract data + methods** for each cluster into a new class
3. **Original class delegates** to new classes (composition, not inheritance)
4. **Preserve interface**: original class methods become thin wrappers

### Python (Mixin approach)

```python
# BEFORE: DataManager with 50+ methods

# AFTER: Split into mixins
class SessionMixin:
    """Session registration, heartbeat, cleanup."""
    def register_session(self, ...): ...
    def deregister_session(self, ...): ...

class MetricsMixin:
    """Metrics recording and aggregation."""
    def record_metric(self, ...): ...
    def get_metrics(self, ...): ...

class DataManager(SessionMixin, MetricsMixin):
    """Facade — preserves original interface."""
    pass
```

### Pitfalls
- **Shared state**: If two clusters share instance variables, extraction is harder — may need to pass shared state via constructor
- **Inheritance vs composition**: Mixins (Python) are convenient but can create diamond inheritance. Composition is safer
- **Large blast radius**: God classes often have many importers — use re-exports to preserve API

### Checklist
- [ ] Each new class has a single responsibility
- [ ] Shared state handled explicitly (not via inheritance magic)
- [ ] Original interface preserved (wrappers or re-exports)
- [ ] All 15+ methods accounted for
- [ ] Tests pass without modification
