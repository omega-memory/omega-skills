---
name: performance
description: "Data-driven performance profiling and optimization. Measure first, optimize second. Covers baseline metrics, bottleneck identification, bundle size analysis, Core Web Vitals deep optimization, N+1 detection, and load testing. Triggers: performance, slow, optimize, profiling, bottleneck, bundle size, Core Web Vitals, LCP, CLS, INP, N+1 query, load test, flamegraph, latency."
---

# Performance Profiling & Optimization

Structured approach to performance work. Central rule: **never optimize without measurement data.**

## The Rule

**Measure first. Always.** Optimization without profiling data is guessing. Guessing leads to premature optimization, which adds complexity without improving the actual bottleneck. The workflow is always: measure -> identify bottleneck -> optimize bottleneck -> measure again.

## Step 1: Establish Baseline

Before any optimization, capture the current state.

### Web (Next.js / Frontend)

```
Baseline Metrics
============================================
LCP:              [X.Xs] (target: < 2.5s)
CLS:              [X.XX] (target: < 0.1)
INP:              [Xms]  (target: < 200ms)
TTFB:             [Xms]  (target: < 800ms)
Bundle size (JS): [X KB] gzipped
Bundle size (CSS):[X KB] gzipped
Lighthouse score: [X/100]
============================================
Source: [how measured: Lighthouse, WebPageTest, real user data]
```

### How to Measure

| Tool | What It Measures | When to Use |
|------|-----------------|-------------|
| `next build` output | Bundle sizes per route | After every build |
| Lighthouse (Chrome DevTools) | LCP, CLS, INP, TTFB, accessibility | During development |
| `@next/bundle-analyzer` | JS bundle composition treemap | When bundle seems large |
| Vercel Analytics | Real user CWV data | Production monitoring |
| Chrome DevTools Performance tab | Flamegraph, main thread blocking | Debugging specific slowness |

### Backend (Python / API)

```
Baseline Metrics
============================================
P50 latency:      [Xms]
P95 latency:      [Xms]
P99 latency:      [Xms]
Throughput:        [X req/s]
Memory usage:      [X MB]
DB query count:    [X queries per request]
Slowest query:     [Xms] -- [query description]
============================================
Source: [how measured: cProfile, logging, APM]
```

### How to Measure

| Tool | What It Measures | When to Use |
|------|-----------------|-------------|
| `cProfile` / `py-spy` | Python function-level CPU time | General profiling |
| `EXPLAIN ANALYZE` | SQL query execution plan | Slow query investigation |
| `time.perf_counter()` wrapping | Wall clock time for specific operations | Targeted timing |
| SQLite `.timer on` | Per-query timing | Database optimization |
| Memory profiler (`tracemalloc`) | Memory allocation by line | Memory leak investigation |

**Gate:** Baseline must be recorded before any optimization work.

## Step 2: Identify Bottleneck

### The 80/20 Rule

80% of performance issues come from:
1. **N+1 queries** -- loading related data in a loop instead of a join/batch
2. **Unoptimized images** -- large images not compressed, not lazy-loaded, wrong format
3. **Unnecessary JavaScript** -- loading code that isn't needed on initial render
4. **Missing indexes** -- full table scans on frequently-queried columns
5. **Synchronous blocking** -- blocking the main thread/event loop with heavy computation

### Bottleneck Identification Checklist

- [ ] Profile CPU time: which functions consume the most time?
- [ ] Profile I/O: how many database queries per request?
- [ ] Check for N+1: does query count scale with data size?
- [ ] Check bundle: what's the largest JS chunk and is it needed?
- [ ] Check images: are images optimized, lazy-loaded, correctly sized?
- [ ] Check rendering: is the main thread blocked during interaction?

### N+1 Detection

```python
# BAD: N+1 -- one query per item
users = db.query("SELECT * FROM users")
for user in users:
    posts = db.query(f"SELECT * FROM posts WHERE user_id = {user.id}")
    # N additional queries

# GOOD: batch load
users = db.query("SELECT * FROM users")
user_ids = [u.id for u in users]
posts = db.query(f"SELECT * FROM posts WHERE user_id IN ({','.join(user_ids)})")
```

## Step 3: Optimize the Bottleneck

Only optimize what the profiling data identified. Common optimizations:

### Web / Core Web Vitals

| Problem | Solution |
|---------|----------|
| LCP > 2.5s (image) | `priority` prop on LCP image, use `next/image` with AVIF/WebP, preload |
| LCP > 2.5s (TTFB) | Server-side caching, edge rendering, reduce server processing |
| CLS > 0.1 | Set explicit `width`/`height` on images, use `next/font`, avoid dynamic injection above fold |
| INP > 200ms | Defer non-critical JS, use `startTransition`, move work to Web Worker |
| Large bundle | Dynamic imports (`next/dynamic`), tree-shake unused deps, check `@next/bundle-analyzer` |
| Render blocking CSS | Inline critical CSS, defer non-critical styles |
| Too many requests | Consolidate API calls, use React Server Components for data fetching |

### Backend / API

| Problem | Solution |
|---------|----------|
| N+1 queries | Batch loading, JOINs, or eager loading |
| Missing index | Add index on frequently-filtered columns (use `CONCURRENTLY`) |
| Slow query | Rewrite query, add covering index, denormalize if needed |
| High memory | Stream large results, use generators, process in chunks |
| CPU bottleneck | Cache computed results, use more efficient algorithm |
| Blocking I/O | Use async I/O, connection pooling, background tasks |

### Database Query Optimization

```sql
-- Step 1: Get the execution plan
EXPLAIN ANALYZE SELECT * FROM events WHERE user_id = 'abc123' AND created_at > '2026-01-01';

-- Step 2: Look for
--   Seq Scan (should be Index Scan on large tables)
--   Nested Loop (possible N+1)
--   Sort (without index support)
--   High actual rows vs estimated rows (stale statistics)

-- Step 3: Fix
CREATE INDEX CONCURRENTLY idx_events_user_created ON events(user_id, created_at);
```

## Step 4: Measure Again

After optimization, re-measure using the same method as Step 1.

```
Optimization Results
============================================
Metric          Before    After     Change
LCP             3.2s      1.8s      -44%
Bundle (JS)     245 KB    178 KB    -27%
P95 latency     420ms     180ms     -57%
Query count     24        3         -88%
============================================
Target met: YES / NO
```

**Gate:** Improvement must be measurable. If the metric didn't improve, the optimization was wrong. Revert and re-investigate.

## Step 5: Prevent Regression

After a successful optimization:

- [ ] Add performance budget to build config (bundle size limit)
- [ ] Add query count assertion to relevant tests
- [ ] Document the optimization in commit message (before/after numbers)
- [ ] Set up monitoring for the metric if not already tracked

### Performance Budgets (Next.js)

```js
// next.config.ts -- experimental performance budgets
// Or use bundlewatch / size-limit in CI:
// package.json:
// "size-limit": [{ "path": ".next/static/**/*.js", "limit": "200 KB" }]
```

## Output Format

```
Performance Report: [what was profiled]
============================================
Baseline:
  LCP: 3.2s | CLS: 0.05 | INP: 180ms | Bundle: 245 KB

Bottleneck identified:
  LCP dominated by unoptimized hero image (1.2 MB PNG, not lazy-loaded)
  Bundle includes unused charting library (67 KB)

Recommended optimizations:
  1. Convert hero to AVIF, add priority prop (-1.2s LCP, HIGH impact)
  2. Dynamic import chart library (-67 KB bundle, MEDIUM impact)
  3. Add caching headers to API responses (-200ms TTFB, MEDIUM impact)

Estimated improvement: LCP 3.2s -> ~1.8s
============================================
```

## Integration with Other Skills

### refactoring
When a bottleneck is caused by code structure (e.g., synchronous processing that should be async), invoke `refactoring` to restructure safely while preserving behavior.

### architecture
Performance requirements should be established during architecture. This skill validates that the architecture meets its performance targets.

## Common Mistakes

| Mistake | Prevention |
|---------|------------|
| Optimizing without measuring | The Rule: measure first, always |
| Optimizing the wrong thing | Profile first, optimize the actual bottleneck |
| Caching everything | Caching adds complexity; only cache what profiling shows is slow |
| Premature code splitting | Split when bundle analyzer shows the chunk is large AND unused on initial load |
| Adding indexes blindly | Check `EXPLAIN ANALYZE` first; indexes slow writes |
| Micro-optimizing hot loops | Usually the bottleneck is I/O, not CPU |
| Not measuring after optimization | Step 4 is mandatory; verify the improvement is real |
