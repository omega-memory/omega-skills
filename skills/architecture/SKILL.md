---
name: architecture
description: "Design systems before building them: Architecture Decision Records (ADRs), API contract design, data model design, tradeoff analysis between approaches. Use before writing implementation plans. Triggers: architecture, system design, API design, schema design, data model, ADR, design decision, tradeoff analysis, how should we build, technical design."
---

# Architecture & API Design

Structured workflow for designing systems before building them. Produces Architecture Decision Records (ADRs), API contracts, and data models that feed into implementation plans.

## When to Use

- **New feature** requiring new endpoints, tables, or modules
- **"How should we build X?"** questions
- **Cross-module changes** affecting multiple systems
- **API design** (new REST/GraphQL/RPC endpoints)
- **Data model changes** (new tables, schema migrations)
- **Integration design** (connecting to external services)

## Step 1: Requirements & Constraints

Gather before designing:

```
Requirements & Constraints
================================================
Feature:       [what we're building]
Users:         [who uses it, how many]
Data:          [what data flows in/out, volume]
Performance:   [latency, throughput requirements]
Constraints:   [must use X, can't change Y, budget Z]
Non-goals:     [explicitly out of scope]
================================================
```

### Questions to Ask
- Who are the consumers of this API/system?
- What's the expected scale (now and 12 months out)?
- What existing systems does this interact with?
- Are there compliance or security requirements?
- What's the reversibility requirement? (Can we change our mind later?)

**Gate:** Present requirements summary. User confirms or adjusts.

## Step 2: Propose Approaches

Always propose **2-3 approaches** with explicit tradeoffs. Never present just one.

### Approach Template

```markdown
## Approach A: [Name]
**Summary**: [1-2 sentences]
**Architecture**:
[text diagram or description of components and data flow]

**Pros**:
- [specific benefit with evidence]
- [specific benefit]

**Cons**:
- [specific cost/risk]
- [specific cost/risk]

**Effort**: [Small/Medium/Large] — [rough scope: N files, N endpoints]
**Reversibility**: [Easy/Hard] — [what changes if we want to undo this]
```

### Tradeoff Matrix

| Criterion | Approach A | Approach B | Approach C |
|-----------|-----------|-----------|-----------|
| Simplicity | ++ | + | - |
| Performance | + | ++ | ++ |
| Maintainability | ++ | + | - |
| Effort | Small | Medium | Large |
| Reversibility | Easy | Hard | Hard |

**Gate:** User selects an approach.

## Step 3: Architecture Decision Record (ADR)

Document the decision for future reference.

### ADR Template

```markdown
# ADR-NNN: [Title]
**Date**: YYYY-MM-DD
**Status**: Accepted
**Deciders**: [who approved]

## Context
[What is the issue that we're seeing that motivates this decision?]

## Decision
[What is the change that we're proposing and/or doing?]

## Consequences
### Positive
- [benefit 1]
- [benefit 2]

### Negative
- [tradeoff 1]
- [tradeoff 2]

### Neutral
- [side effect that's neither good nor bad]

## Alternatives Considered
### [Approach B Name]
[Why we didn't choose this: specific reasons]

### [Approach C Name]
[Why we didn't choose this: specific reasons]
```

Save to: `docs/decisions/ADR-NNN-[kebab-title].md`

**Gate:** User reviews and approves ADR.

## Step 4: API Contract Design

If the feature involves APIs, design the contract before implementation.

### REST Endpoint Design

For each endpoint:

```markdown
### [METHOD] /api/v1/[resource]
**Purpose**: [what it does]
**Auth**: [none / api-key / bearer token / session]

**Request**:
```
[METHOD] /api/v1/resource?query=value
Content-Type: application/json

{
  "field": "type — description",
  "nested": {
    "field": "type — description"
  }
}
```

**Response (200)**:
```json
{
  "data": { "id": "string", "created_at": "ISO8601" },
  "meta": { "total": "number" }
}
```

**Error Responses**:
| Code | Body | When |
|------|------|------|
| 400 | `{"error": "message"}` | Invalid input |
| 401 | `{"error": "unauthorized"}` | Missing/invalid auth |
| 404 | `{"error": "not found"}` | Resource doesn't exist |
| 409 | `{"error": "conflict"}` | Duplicate or version conflict |
```

### Design Principles
- **Consistent naming**: plural nouns for collections (`/users`, not `/user`)
- **Consistent error shape**: always `{"error": "message"}` or `{"error": "code", "message": "detail"}`
- **Pagination**: use `?limit=N&offset=N` or cursor-based
- **Versioning**: path-based (`/api/v1/`) for breaking changes
- **Idempotency**: PUT and DELETE must be idempotent

## Step 5: Data Model Design

If the feature requires new data storage:

### Schema Template

```markdown
## Table: [name]
**Purpose**: [what this stores]

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | UUID | no | gen_random_uuid() | Primary key |
| ... | ... | ... | ... | ... |
| created_at | TIMESTAMP | no | now() | Creation time |
| updated_at | TIMESTAMP | no | now() | Last update |

**Indexes**:
- `idx_[table]_[column]` on [column] — [why: query pattern X needs this]

**Constraints**:
- UNIQUE on [columns] — [why]
- FK to [table].[column] — [cascade behavior]

**Migration notes**:
- [Any data migration needed from existing tables]
- [Backwards compatibility: can old code still work during rollout?]
```

### Data Model Principles
- **Normalize first**, denormalize only when you have measured performance data
- **Every index has a justification** (the query pattern that needs it)
- **Foreign keys are explicit** with documented cascade behavior
- **Soft delete vs hard delete**: decide per table and document why
- **Audit trail**: decide if this table needs `created_by`, `updated_by`

## Step 6: Integration Points & Failure Modes

For systems that connect to external services or other modules:

```markdown
## Integration: [Service/Module Name]
**Direction**: [inbound / outbound / bidirectional]
**Protocol**: [REST / gRPC / WebSocket / message queue / filesystem]

**Happy path**: [what happens when everything works]

**Failure modes**:
| Failure | Impact | Mitigation |
|---------|--------|-----------|
| Service down | [what breaks] | [retry? fallback? circuit breaker?] |
| Slow response | [user impact] | [timeout? async?] |
| Bad data | [corruption risk] | [validation? schema check?] |

**Testing strategy**: [how to test this integration: mocks? staging? contract tests?]
```

## Step 7: Implementation Plan Handoff

Summarize the architecture into an implementation plan outline:

```markdown
## Implementation Plan (from Architecture)
**ADR**: ADR-NNN
**Approach**: [selected approach name]

### Build Order (respects dependencies)
1. [Data model / migration] — no dependencies
2. [Core business logic] — depends on (1)
3. [API endpoints] — depends on (2)
4. [Client integration] — depends on (3)
5. [Tests] — depends on (1-4)

### Files to Create/Modify
| File | Action | Purpose |
|------|--------|---------|
| ... | Create | ... |
| ... | Modify | ... |

### Risk Areas
- [Where things are most likely to go wrong]
- [What to test most carefully]
```

## Common Mistakes

| Mistake | Prevention |
|---------|------------|
| Jumping to implementation without design | This skill exists to prevent that |
| Only one approach considered | Always propose 2-3 with tradeoffs |
| Over-engineering for hypothetical scale | Design for current needs + 12 months |
| No ADR for significant decisions | If it affects > 3 files, write an ADR |
| API design that leaks implementation details | Design from the consumer's perspective |
| Schema without index justification | Every index needs a query pattern |

## Integration with Other Skills

### qa-test-design
API contracts and data models define test cases. Design tests against the contract before implementing.

### performance
Performance requirements should be established during architecture. Use the performance skill to validate targets are met.

### security-audit
Run a security audit against the architecture before building. Catch auth and access control gaps early.
