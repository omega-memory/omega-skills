[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![Stars](https://img.shields.io/github/stars/omega-memory/omega-skills)](https://github.com/omega-memory/omega-skills)
[![omega-memory](https://img.shields.io/pypi/v/omega-memory?label=omega-memory&color=green)](https://pypi.org/project/omega-memory/)

# OMEGA Skills — Battle-Tested Claude Code Skills

**Curated skills for Claude Code that enforce real engineering discipline.**

These aren't generic prompt templates. They're structured workflows with gates, scoring rubrics, and anti-drift guards. Built from hundreds of hours of real-world agent sessions where we learned what makes AI coding agents actually reliable.

## Skills

| Skill | What It Does | What Makes It Different |
|-------|-------------|------------------------|
| **[session-focus](skills/session-focus/SKILL.md)** | Prevents goal drift during multi-step tasks | Keyword contracts, 7-call drift checks, rationalization table that kills every excuse for scope creep |
| **[refactoring](skills/refactoring/SKILL.md)** | Restructures code without changing behavior | Gated phases with mandatory test baselines, revert protocol on failure, [full pattern catalog](skills/refactoring/REFACTORING-CATALOG.md) with Python/TS recipes |
| **[security-audit](skills/security-audit/SKILL.md)** | OWASP Top 10 review with scoring | Quantified 80-point scoring rubric, not just a checklist — produces a graded report with prioritized findings |
| **[qa-test-design](skills/qa-test-design/SKILL.md)** | Designs tests before writing them | Boundary analysis tables, weak-vs-strong assertion guide, flaky test prevention checklist |
| **[performance](skills/performance/SKILL.md)** | Data-driven profiling and optimization | "Measure first, always" rule enforced at every step — baseline, bottleneck, optimize, measure again |
| **[architecture](skills/architecture/SKILL.md)** | System design with ADRs and tradeoff analysis | Forces 2-3 approaches with explicit tradeoffs before any implementation |
| **[debugging-triage](skills/debugging-triage/SKILL.md)** | Structured bug investigation | 6-phase workflow: reproduce, classify, isolate, root cause, fix, guard — with deviation classification for fix scope |
| **[post-incident](skills/post-incident/SKILL.md)** | Post-mortem after production incidents | 5-whys template, blast radius assessment, mandatory automated guard as output |
| **[pushback](skills/pushback/SKILL.md)** | Strategic challenge before high-stakes decisions | 7 Founder Traps detection, steel-man-first protocol, auto-detect mode for irreversible decisions |

## Install

### One-liner

```bash
curl -fsSL https://raw.githubusercontent.com/omega-memory/omega-skills/main/install.sh | bash
```

### Manual

```bash
git clone https://github.com/omega-memory/omega-skills.git
cp -r omega-skills/skills/* ~/.claude/skills/
```

### Select specific skills

```bash
git clone https://github.com/omega-memory/omega-skills.git
cp -r omega-skills/skills/session-focus ~/.claude/skills/
cp -r omega-skills/skills/refactoring ~/.claude/skills/
# ... pick what you need
```

After installing, Claude Code automatically discovers skills in `~/.claude/skills/` and makes them available via `/skill-name` commands.

## Usage

Once installed, invoke any skill by name in Claude Code:

```
/session-focus    — before starting any multi-step task
/refactoring      — when restructuring code
/security-audit   — before shipping to production
/qa-test-design   — before writing tests
/performance      — when something is slow
/architecture     — before building something new
/debugging-triage — when investigating a bug
/post-incident    — after resolving a production issue
/pushback         — before any decision where being wrong is expensive
```

## Enhanced by OMEGA Memory

These skills work standalone — no dependencies required.

When paired with [OMEGA Memory](https://github.com/omega-memory/omega-memory), skills gain persistent context across sessions: debugging insights carry forward, architectural decisions are remembered, and post-incident lessons inform future triage. But that's optional. The workflows, gates, and checklists work on their own.

```bash
pip install omega-memory
```

## License

Apache-2.0 — same as [omega-memory](https://github.com/omega-memory/omega-memory).
