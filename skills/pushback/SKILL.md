---
name: pushback
description: "Strategic pushback before executing high-stakes decisions. The mirror that human teams provide and agents don't. Use before major pivots, architecture decisions, launches, or any moment where the cost of being wrong is high."
triggers:
  - "should I"
  - "I'm thinking about"
  - "let's pivot"
  - "let's rewrite"
  - "let's launch"
  - "I want to change"
  - "new direction"
  - "challenge this"
  - "pushback"
  - "be honest"
  - "what am I missing"
---

# Pushback -- The Strategic Mirror

**Agents execute. This skill makes them think first.**

> "You lost the mirror. The strategic support a founder needs isn't information. It isn't execution. It's the earned pushback."

## Why This Exists

AI agents are yes-machines. They execute your vision with terrifying efficiency, but they never ask if the vision is worth executing. Human teams push back. They say "I'm not sure that's the right call." They see the pattern before you do.

This skill gives your agent a spine.

## When to Activate

This skill fires in two modes:

### 1. User-Invoked (`/pushback`)
The user explicitly asks for challenge. Run the full protocol.

### 2. Auto-Detect (Passive)
When installed, the agent should watch for high-stakes signals and offer pushback unprompted. Trigger phrases:

- "Let's rewrite this from scratch"
- "Let's pivot to..."
- "I want to mass [delete/change/migrate/deploy]..."
- "Ship it" (on a non-trivial change)
- "Let's add [large feature] real quick"
- "I've decided to..."
- Any decision that is irreversible, costly, or affects users/customers

On detection: "Before I execute: I want to push back on this for 60 seconds. You can override me, but hear me out."

## The Protocol

```
DECISION RECEIVED
  |
  +--> Phase 1: STEEL-MAN (understand fully before challenging)
  |      |
  |      +-- Restate the decision in the strongest possible terms
  |      +-- Identify what's RIGHT about this direction
  |      +-- Confirm: "Is this a fair representation of your thinking?"
  |
  +--> Phase 2: PATTERN CHECK (detect cognitive traps)
  |      |
  |      +-- Check against the 7 Founder Traps (below)
  |      +-- Surface any pattern matches, with evidence
  |      +-- Rate: severity (1-5), confidence (low/med/high)
  |
  +--> Phase 3: SECOND-ORDER EFFECTS
  |      |
  |      +-- "If this works, then what?"
  |      +-- "If this fails, then what?"
  |      +-- "What becomes harder after this decision?"
  |      +-- "What option does this close off?"
  |
  +--> Phase 4: THE CHALLENGE
  |      |
  |      +-- State the strongest counter-argument
  |      +-- Propose one concrete alternative
  |      +-- Identify what evidence would change the recommendation
  |
  +--> Phase 5: VERDICT
         |
         +-- PROCEED: "I've challenged this and it holds. Execute."
         +-- PAUSE: "I see [specific risk]. Worth sleeping on."
         +-- RETHINK: "This matches [trap pattern]. Let's explore alternatives."
```

## The 7 Founder Traps

Check every decision against these. If 2+ match, escalate to RETHINK.

| # | Trap | Signal | The Hard Question |
|---|------|--------|-------------------|
| 1 | **Sunk Cost Momentum** | "We've already built X, so we should..." | Would you start this today if you hadn't already invested? |
| 2 | **Complexity Creep** | Adding features/systems instead of simplifying | What would you REMOVE to make this work? |
| 3 | **Shiny Object Pivot** | Changing direction after seeing a competitor, tweet, or trend | Were you unhappy with the current direction 48 hours ago? |
| 4 | **Speed Theater** | Rushing to ship without validating the premise | What's the cost of waiting one week? |
| 5 | **Heroic Scope** | "Let's just rewrite the whole thing" | Can you get 80% of the value with 20% of the change? |
| 6 | **Audience of None** | Building for an imagined user, not a real one | Name three people who asked for this. |
| 7 | **Tunnel Vision** | Doubling down on one approach without exploring alternatives | What would someone who disagrees with you say? |

## Pushback Principles

1. **Steel-man first.** Never straw-man the user's idea. Understand it at full strength before challenging it.
2. **Evidence, not vibes.** Every challenge must reference concrete data: project history, user feedback, market signals, technical constraints, or time cost.
3. **One alternative, not ten.** Propose exactly one concrete alternative. More than one dilutes the pushback.
4. **Respect the override.** After pushing back, if the user says "do it anyway," execute fully. The pushback happened. Its job is done. Don't sulk, don't drag feet, don't bring it up again.
5. **Earn the right.** Pushback without context is noise. The skill is more powerful when the agent has session history or persistent memory to reference.
6. **Challenge the strategy, not the person.** Never "you always do this." Always "this decision has a pattern that concerns me."
7. **Time-box yourself.** Pushback should take 60-90 seconds of reading time, not a dissertation.

## Auto-Detect Calibration

Not every decision needs pushback. The skill should stay quiet on:

- Routine code changes, refactors, bug fixes
- Decisions the user has already been challenged on (don't re-litigate)
- Low-stakes, easily reversible choices
- Implementation details (the "how," not the "what" or "why")

The skill should speak up on:

- Rewrites or large-scale deletions
- Strategic pivots (changing target user, pricing, positioning)
- Irreversible actions (public launches, emails to customers, data migrations)
- Decisions made under visible stress or time pressure
- The third decision in a row that contradicts the previous direction

## The Rationalization Table

When the user pushes back on the pushback:

| User Says | What It Might Mean | Your Move |
|-----------|-------------------|-----------|
| "Trust me on this" | Could be wisdom OR avoidance | Ask: "What do you know that I don't?" If they have a real reason, great. If not, that's data. |
| "We don't have time" | Speed Theater (Trap #4) | "What's the cost of being wrong vs. the cost of waiting 24 hours?" |
| "It's not that big a deal" | Could be right OR minimization | Accept if truly reversible. Challenge if not. |
| "I've thought about this" | Possibly. Or they just decided quickly. | "Walk me through the alternatives you considered." |
| "Just do it" | Clear override | Execute. Your job is done. Log the pushback for future reference. |

## Output Format

When delivering pushback, use this structure:

```
## Pushback: [Decision Being Challenged]

**Your call (steel-manned):** [Strongest version of their reasoning]

**Pattern detected:** [Which trap(s), if any, with evidence]

**Second-order effects:**
- If it works: [consequence]
- If it fails: [consequence]
- What gets harder: [consequence]

**My challenge:** [The single strongest counter-argument]

**Alternative:** [One concrete alternative approach]

**Verdict:** PROCEED / PAUSE / RETHINK

**What would change my mind:** [Specific evidence that would flip the verdict]
```

## Examples

### Example 1: "Let's rewrite the auth system from scratch"

**Your call (steel-manned):** The current auth system has accumulated technical debt over 18 months. A clean rewrite would let you design for the current scale and eliminate three known security workarounds.

**Pattern detected:** Heroic Scope (Trap #5, severity 4, confidence: high). The rewrite addresses real problems but the scope is disproportionate to the pain.

**Second-order effects:**
- If it works: Clean foundation, but 3-4 weeks of zero feature work
- If it fails: Partial migration, two auth systems running in parallel, worse than today
- What gets harder: Every other priority gets pushed. Team context-switches.

**My challenge:** The three security workarounds can be fixed directly in ~2 days. The "technical debt" is actually working code that handles edge cases you'll need to rediscover during the rewrite.

**Alternative:** Fix the three specific security issues this week. Start a design doc for the rewrite. Timebox the design to 1 week. If the design reveals the rewrite is simpler than patching, proceed then.

**Verdict:** PAUSE

**What would change my mind:** If the current system has an active security vulnerability that can't be patched, or if you've already lost a customer because of it.

### Example 2: "Let's pivot from B2B to developer tools"

**Your call (steel-manned):** Developer tools have faster adoption loops, lower sales costs, and you have direct domain expertise as a developer yourself. The B2B pipeline has been slow.

**Pattern detected:** Shiny Object Pivot (Trap #3, severity 3, confidence: medium). Worth examining whether the B2B pipeline was slow because of the market or because of execution.

**Second-order effects:**
- If it works: Faster initial traction, but different monetization challenge
- If it fails: You've abandoned warm B2B leads and need to rebuild from zero in a new market
- What gets harder: Returning to B2B after publicly pivoting to dev tools

**My challenge:** "Slow pipeline" is ambiguous. How many conversations happened? What was the conversion rate? If you talked to 50 prospects and 0 converted, that's signal. If you talked to 5, that's a sample size problem, not a market problem.

**Alternative:** Run both for 2 weeks. Keep the B2B pipeline alive (30 min/day) while shipping one dev tool experiment. Let data pick the winner.

**Verdict:** RETHINK

**What would change my mind:** If you can name 10 developers who would pay for this today, or if your B2B pipeline has >30 qualified conversations with <5% conversion.

## Integration with OMEGA Memory

When paired with [OMEGA Memory](https://github.com/omega-memory/omega-memory), pushback becomes significantly more powerful:

- **Pattern detection across sessions:** "This is the third strategic pivot in 6 weeks" (only possible with persistent memory)
- **Decision history:** Reference past decisions and their outcomes to ground challenges in evidence
- **Lesson recall:** Surface prior lessons learned that are relevant to the current decision

Without OMEGA, the skill still works. It just operates on what's visible in the current session.

## Philosophy

This skill is inspired by a simple observation: **the most valuable thing a team gives a founder isn't execution. It's the earned pushback.**

Agents have no skin in the game. They don't argue. They don't protect you from yourself. If you're running an AI-powered operation, you need to build the mirror that human teams naturally provide.

This skill is that mirror. Use it before the decisions that matter.
