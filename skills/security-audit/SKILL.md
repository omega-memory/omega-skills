---
name: security-audit
description: "Review code for security vulnerabilities against OWASP Top 10, scan for hardcoded secrets, check dependency CVEs, and audit authentication/authorization patterns. Produces a scored security findings report. Report only, no fixes. Triggers: security audit, security review, OWASP, vulnerability scan, secret scan, CVE check, pentest, threat model."
---

# Security Audit

Structured security review of code and dependencies. **Report only. Do not fix anything without approval.**

## Step 1: Scope

Confirm with the user:
1. **What** is being audited (specific module, PR, or full codebase)
2. **Where** the code lives (exact directory path)
3. **Language/framework** (Python, TypeScript/Next.js, etc.)
4. **Threat level** -- quick scan (15 min) or deep audit (full OWASP)

## Step 2: Secret Scanning

Scan for hardcoded credentials, API keys, tokens, and sensitive data.

### Patterns to Search

Use Grep tool with regex patterns for:
- API keys (long alphanumeric strings assigned to key-like variable names)
- AWS access key IDs (starting with AKIA)
- Private key file headers
- JWT tokens (base64-encoded dot-separated segments)
- Database connection strings with embedded credentials
- Generic secret/password/token assignments

### Files to Check
- `.env*` files committed to repo
- Config files (`*.json`, `*.yaml`, `*.toml`)
- Source code (inline credentials)
- CI/CD configs (`.github/workflows/`, `Dockerfile`)
- Test fixtures with real credentials

### Output
List every finding with file:line reference and severity (CRITICAL/HIGH/MEDIUM).

## Step 3: Dependency Vulnerability Check

Use available tools to check for known vulnerabilities:
- **Python**: Run pip-audit if available, otherwise check pinned versions against known CVE databases
- **JavaScript/TypeScript**: Run npm audit, check for known vulnerable packages

Report: package name, installed version, CVE ID, severity, fixed version.

## Step 4: OWASP Top 10 Review

Evaluate each category. Rate as **Pass**, **Needs Work**, or **Fail** with specific evidence.

### 1. Injection (A01)
- Are database queries parameterized? Any string concatenation in queries?
- Are system commands invoked safely without shell interpolation?
- Is user input ever placed directly into templates?

### 2. Broken Authentication (A02)
- Are passwords hashed with modern algorithms (bcrypt/argon2)?
- Is there rate limiting on auth endpoints?
- Are sessions properly invalidated on logout?
- Are tokens validated (signature, expiry, issuer)?

### 3. Sensitive Data Exposure (A03)
- Is PII logged in plaintext?
- Are error messages leaking stack traces to users?
- Is HTTPS enforced?
- Are sensitive fields excluded from API responses?

### 4. XML External Entities (A04)
- Is XML parsing configured to prevent external entity resolution?
- Are safe XML parsing libraries used?

### 5. Broken Access Control (A05)
- Are authorization checks on every endpoint?
- Can users access other users' resources by changing IDs?
- Are admin routes properly protected?
- Is CORS configured correctly (not wildcard in production)?

### 6. Security Misconfiguration (A06)
- Are debug modes disabled in production?
- Are default credentials changed?
- Are unnecessary features/ports disabled?
- Are security headers set (CSP, HSTS, X-Frame-Options)?

### 7. Cross-Site Scripting / XSS (A07)
- Is user input sanitized before rendering?
- Is raw HTML ever inserted into the DOM without escaping?
- Are Content Security Policy headers configured?

### 8. Insecure Deserialization (A08)
- Are serialization libraries used safely with untrusted input?
- Is input validated before deserialization?

### 9. Using Components with Known Vulnerabilities (A09)
- Covered by Step 3 (dependency check)
- Also check: pinned versions vs floating, last update dates

### 10. Insufficient Logging & Monitoring (A10)
- Are authentication events logged?
- Are authorization failures logged?
- Are logs structured (not just print statements)?
- Is there alerting on suspicious patterns?

## Step 5: Authentication & Authorization Patterns

Deep review of auth implementation:
- Token storage (httpOnly cookies vs localStorage)
- Session management (expiry, rotation, revocation)
- API key management (scoping, rotation, revocation)
- Role-based access control implementation
- OAuth/OIDC implementation correctness

## Step 6: Scoring

| Category | Points | Scoring |
|----------|--------|---------|
| Secret Scanning | 10 | -2 per CRITICAL, -1 per HIGH finding |
| Dependencies | 10 | -3 per CRITICAL CVE, -1 per HIGH CVE |
| OWASP (10 items) | 50 | 5 per item (Pass=5, Needs Work=2.5, Fail=0) |
| Auth Patterns | 10 | Holistic assessment |
| **Total** | **80** | |

### Scoring Thresholds

| Score | Rating | Meaning |
|-------|--------|---------|
| 70-80 | **Excellent** | Production-ready, well-hardened |
| 55-69 | **Good** | Solid foundation, minor issues |
| 40-54 | **Needs Work** | Significant vulnerabilities present |
| < 40 | **Critical** | Do not ship without remediation |

## Step 7: Report

Save to `docs/audits/YYYY-MM-DD-[project]-security-audit.md`:

```markdown
# Security Audit: [Project/Module Name]
**Date**: YYYY-MM-DD
**Scope**: [what was audited]
**Auditor**: [agent name]

## Score: X/80 (Rating)

## Critical Findings (fix before shipping)
1. [Finding] -- [file:line] -- [severity] -- [remediation]

## High Findings (fix soon)
1. [Finding] -- [file:line] -- [severity] -- [remediation]

## Medium Findings (address in next sprint)
1. [Finding] -- [file:line] -- [severity] -- [remediation]

## Detailed OWASP Review
### A01 Injection -- [Pass/Needs Work/Fail]
[Evidence with file:line references]
...

## Top 3 Priorities
1. [Most critical fix]
2. [Second]
3. [Third]

## Recommendation
[One paragraph: overall security posture and what should happen next.]
```

**Wait for user to decide next steps. Do not fix anything without approval.**

## Common Mistakes

| Mistake | Prevention |
|---------|------------|
| Only checking source code, missing config files | Step 2 includes all file types |
| Reporting low-severity advisories as critical | Focus on CRITICAL and HIGH only |
| Missing SSRF in internal API calls | Check any URL construction from user input |
| Ignoring test files with real credentials | Test fixtures are in scope |
| Not checking CI/CD configs for secret leaks | GitHub Actions, Dockerfiles are in scope |

## Integration with Other Skills

### refactoring
Security audit can run as a focused pass after code review. Code review catches logic bugs; security audit catches vulnerability patterns.

### post-incident
Security vulnerabilities are a class of bugs. When debugging unexpected behavior, consider whether it has security implications.
