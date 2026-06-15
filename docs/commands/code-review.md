> 📖 Documentation view. Source of truth: [`commands/code-review.md`](../../commands/code-review.md)

# Command: code-review

## Purpose

Run a strict, independent code review on a set of changes (a git diff, a branch,
specific files, or a pasted patch) and return a clear, actionable verdict. The review is
led by the **code-reviewer-agent** and gated by the **clean-code-guard** skill, and it
explicitly includes a dedicated **comment review** pass (misleading, outdated, or
redundant comments; commented-out code; ownerless TODO/FIXME; secrets in comments) on top
of the usual quality, security, performance, test-coverage, migration, and dependency
checks. Optional specialist agents deepen the review for security-, data-, Odoo-, Flutter-,
or AI-heavy changes.

The output is a single, structured review report ending in one of three approval states:
**Approved**, **Approved With Changes**, or **Rejected**. This command reviews only — it
does not write or modify production code.

## When To Use

- Before merging a pull request or feature branch.
- After a coding agent has written, refactored, or fixed code and you want an independent
  quality gate before committing.
- When you want a strict, severity-rated review of a `git diff` against a base branch.
- When you specifically want comments and documentation comments reviewed, not just code.
- When a change touches risk surfaces (auth, tenancy, money/accounting, migrations,
  external APIs, secrets) and you want proportional scrutiny.

Do **not** use this command to implement the fixes it recommends — it is review-only.
Route implementation to the owning agent (see Safety Rules).

## Agents Used

- **code-reviewer-agent** — primary, independent reviewer and quality gate. Establishes
  intent/scope, reviews against the codebase's own standards, traces risk areas read-only,
  severity-rates every finding (Blocker/Major/Minor/Nit), and renders the approval verdict.
- **security-architect-agent** *(optional)* — pulled in for deep security findings: threat
  modeling, OWASP/API risks, secrets exposure, privilege escalation, and multi-tenant data
  leakage. Holds the Blocker until it confirms the risk is closed.
- **database-architect-agent** *(optional)* — for migration impact, schema/index changes,
  query performance (N+1), and data-integrity/data-loss risk.
- **odoo-architect-agent** *(optional)* — for Odoo modules: `ir.rule`/access rights,
  `sudo()` usage, multi-company scoping, and upgrade/migration impact.
- **flutter-lead-agent** *(optional)* — for Flutter changes: state management, isolates,
  offline-first/sync correctness, and secrets in client bundles.
- **ai-architect-agent** *(optional)* — for AI/LLM changes: prompt-injection surface, tool
  permission scope, and data exfiltration via tools.
- **qa-lead-agent** *(optional)* — QA/test-quality owner: derives a test plan from intent,
  validates acceptance-criteria coverage, and reviews whether tests meaningfully cover
  edge/failure/offline/tenant paths. Pairs with the **test-guard** skill on the test-coverage
  pass. Plans and validates quality; does not own production code or the approval verdict.

## Skills Used

- [`clean-code-guard`](../skills/clean-code-guard.md) — the clean-code quality gate run against the changed production
  code: Clean Code, SOLID, DRY, KISS, YAGNI, and LLM-specific failure modes (naming,
  function size, separation of concerns, duplicated logic, dead code, comment quality).
- [`test-guard`](../skills/test-guard.md) *(optional)* — review of any changed or added **test** code (meaningful
  assertions, edge/failure coverage, no test bloat). Pairs with the **qa-lead-agent** on the
  test-coverage pass.
- [`tdd`](../skills/tdd.md) *(optional)* — when the review reveals missing tests and the owner wants to
  drive the fix test-first (red-green-refactor). Implementation is delegated, not done here.

## Required but missing

None — all referenced agents and skills exist in this toolkit.

## Required Inputs

- **Change set to review** — exactly what is under review. One of:
  - a base/head ref pair or branch (e.g. `git diff main...feature/x`), or
  - a list of changed files/paths, or
  - a pasted diff/patch.
- **Intent** — what the change is supposed to do and why (ticket, PR description, or a
  one-line summary). The reviewer cannot judge correctness without intent and will ask for
  it if absent.

## Optional Inputs

- **Stack/context** — language, framework, and version (Odoo version, Flutter SDK), and any
  project style guide or standards to review against.
- **Risk flags** — does the change touch auth, tenancy, money/accounting, migrations,
  external APIs, or production infra? Raise the bar accordingly.
- **Specialist toggles** — request any of security-architect-agent, database-architect-agent,
  odoo-architect-agent, flutter-lead-agent, ai-architect-agent explicitly.
- **Test scope** — whether to run test-guard over changed test files.
- **Severity threshold for approval** — e.g. "block on any Major" (default verdict logic is
  defined by the code-reviewer-agent: Blockers ⇒ Rejected; Majors ⇒ Approved With Changes).
- **Output destination** — inline report (default) or a written review file.

## Workflow

1. **Establish intent and scope** — *code-reviewer-agent.* Read the ticket/PR/spec and
   identify the exact diff/branch/files under review. Run read-only `git log --oneline`,
   `git diff <base>...<head> --stat`, and `git diff <base>...<head>`. If intent is missing,
   stop and ask (or escalate to product-manager-agent / the author).
2. **Detect stack, conventions, and risk surface** — *code-reviewer-agent.* Identify
   language/framework/version and the project's existing standards; flag whether the change
   touches auth, tenancy, money, migrations, external APIs, or infra so rigor scales up.
3. **Read the change in context** — *code-reviewer-agent.* Open changed files plus their
   callers, callees, and tests (Grep/Glob); trace the execution path. Never judge lines in
   isolation.
4. **Run the clean-code gate** — *clean-code-guard skill.* Evaluate the changed production
   code for clean code, SOLID/DRY/KISS/YAGNI, naming, function size, separation of concerns,
   duplicated logic, dead code, and LLM failure modes. Capture findings for the report.
5. **Review correctness and quality** — *code-reviewer-agent.* Check logic, error handling,
   null/empty/boundary cases, concurrency, and failure/rollback paths against intent.
6. **Review security risks** — *code-reviewer-agent*, escalating to **security-architect-agent**
   for anything non-trivial. Cover authN/authZ, injection, secrets exposure, unsafe defaults,
   and **multi-tenant data leakage** (can tenant A reach tenant B via DB/cache/files/queues/keys).
   Never print real secret values — report location and recommend rotation.
7. **Review performance risks** — *code-reviewer-agent*, escalating to **database-architect-agent**
   for query/index concerns. Cover algorithmic cost, N+1, unbatched I/O, hot-path allocations,
   blocking the UI/event loop, and caching.
8. **Review migration impact and backward compatibility** — *code-reviewer-agent* +
   **database-architect-agent** (and **odoo-architect-agent** for Odoo). Cover schema/data
   migration safety, data-loss risk, and breaking changes to APIs/contracts/behavior.
9. **Review dependency changes** — *code-reviewer-agent.* Assess new/updated dependencies
   for necessity, health, license, platform support, version pinning, and supply-chain/CVE
   risk; verify advisories via WebSearch/WebFetch rather than memory.
10. **Dedicated comment & documentation review** — *code-reviewer-agent.* Inspect comments
    and doc comments for: misleading comments; outdated comments that no longer match the
    code; comments that explain bad code instead of fixing it; missing comments for complex
    logic; excessive/noise comments; commented-out code; TODO/FIXME without owner, date, or
    context; and **sensitive data (secrets, tokens, internal URLs) inside comments**.
11. **Review test coverage** — *qa-lead-agent* + **test-guard skill** (optional).
    Confirm tests exist, assert meaningful behavior (not trivia), and cover edge/failure
    paths; validate acceptance-criteria coverage and list concrete gaps. The code-reviewer-agent
    folds these findings into the verdict; qa-lead-agent owns the test-quality assessment, not
    the approval status.
12. **Stack-specific deep passes** *(as applicable)* — **odoo-architect-agent** (record
    rules, `sudo()`, multi-company), **flutter-lead-agent** (offline/sync, client-side
    secrets), **ai-architect-agent** (prompt injection, tool scope).
13. **Classify and synthesize** — *code-reviewer-agent.* Severity-rate every finding
    (Blocker/Major/Minor/Nit) with evidence (`path:line`), separate verified findings from
    open questions, and label preferences vs defects.
14. **Render the verdict** — *code-reviewer-agent.* Produce the structured report (see
    Output Format) ending in exactly one approval status with justification. Do not soften
    the verdict under pressure; do not implement the fixes.

## Output Format

A single review report with these sections:

1. **Executive Summary** — one paragraph: what the change does, overall quality, scope
   reviewed, intent assumed, and the headline reason for the verdict.
2. **Files Reviewed** — list of files/paths in scope (and what was out of scope).
3. **Findings by Severity** — grouped **Blocker → Major → Minor → Nit**, each as
   `ID | Category | Location (path:line) | Finding | Why it matters | Suggested direction`.
4. **Clean Code Guard Findings** — output from the clean-code-guard gate (naming, function
   size, separation of concerns, duplication, dead code, SOLID/DRY/KISS/YAGNI, LLM failure
   modes).
5. **Security Findings** — auth, injection, secrets exposure, unsafe defaults, **multi-tenant
   data leakage**; secret values never printed (location + rotate).
6. **Performance Findings** — complexity, N+1, blocking, memory, caching, hot-path issues.
7. **Comment Review Findings** — misleading/outdated comments, comments masking bad code,
   missing comments for complex logic, excessive comments, commented-out code, ownerless/
   contextless TODO/FIXME, and sensitive data in comments.
8. **Test Coverage Gaps** — missing/weak tests and uncovered edge/failure paths (tests to add).
9. **Suggested Fixes** — prioritized and actionable, split into **Required for approval** vs
   **Nice to have**. Example snippets are illustrative only — no full implementations.
10. **Approval Status** — exactly one, with justification:
    - **Approved** — no Blockers/Majors.
    - **Approved With Changes** — no Blockers; listed Majors must be addressed (or explicitly
      accepted by the owner).
    - **Rejected** — one or more Blockers, or the change is unreviewable/untestable/not
      aligned with intent. State exactly what must change to move it forward.

End with assumptions made and anything that blocked a complete review.

## Safety Rules

- **Review-only.** This command never writes or modifies production code and never applies
  fixes. If asked to implement, decline and delegate to the owning agent (odoo-architect-agent /
  flutter-lead-agent / devops-agent / database-architect-agent / ai-architect-agent).
- **Read-only verification only.** Use `git diff`, `git log`, `git blame`, Grep/Glob, and
  read-only analyzers. Do not run production-mutating or intrusive commands.
- **Never print real secrets.** If a secret is found in code or comments, report its
  location only and recommend immediate rotation; treat any exposed secret as compromised.
- **Verify before asserting.** Trace the code and quote `path:line`. Anything unverified is
  an open question, not a finding. Verify CVE/version/library facts via WebSearch/WebFetch,
  not memory.
- **Independence over pressure.** Deadlines and authorship never soften the verdict. Hold
  Blockers; the owner may override explicitly and on record — the reviewer does not fake
  approval.
- **Correctness and security first**, then performance, then maintainability, then style;
  label nits as nits and preferences as preferences.

## Example Usage

> "Use code-review to review the current git diff against main using code-reviewer-agent and
> clean-code-guard. Include comment review and approval status."

Other examples:

- "Run code-review on `git diff main...feature/pos-sync`. It touches multi-tenant POS sync —
  pull in security-architect-agent and flutter-lead-agent, and flag any secrets in comments."
- "code-review these files: `src/billing/*.py`. Migration included — add database-architect-agent
  for migration impact and backward compatibility, and test-guard for the new tests."
- "Review this pasted patch with code-review. Intent: fix the invoice rounding bug. Be strict
  on comment quality and dead code."

## Platform Notes

### Claude Code

Save as a slash command at `.claude/commands/code-review.md` (project) or
`~/.claude/commands/code-review.md` (global). Invoke with `/code-review` plus the change set
and intent. The code-reviewer-agent and any optional specialist agents are launched via the
Agent/Task tool by name; **clean-code-guard** and **test-guard** auto-trigger after code/test
changes or can be invoked explicitly as `/clean-code-guard` and `/test-guard`. This complements
the built-in `/code-review` and `/security-review` commands — use those for a quick pass and
this command for the full, gated, comment-aware review.

### Codex

No native sub-agents. Paste this command body into the prompt and treat each agent as a role
persona the model adopts in sequence (e.g. "As the code-reviewer-agent, …", then "As the
security-architect-agent, …"). Reference the change set and project conventions via an
`AGENTS.md` file at the repo root so the personas share context. Run the clean-code-guard and
comment-review steps as explicit checklist passes.

### Cursor

Paste this command into the chat, or save it under `.cursor/rules/` so it is available as a
rule. The agents become role instructions ("act as an independent code reviewer", "act as a
security architect"); run the workflow steps in order and feed each step's findings into the
synthesis. Use Cursor's diff view to provide the change set.

### Generic AI

Copy the Workflow as a structured prompt and run each agent/skill step sequentially, feeding
the output of each step forward into the next. Keep the review-only and never-print-secrets
rules explicit. Assemble the final report in the Output Format order and end with exactly one
approval status.

## Related Commands

- [full-feature-review](full-feature-review.md)
- [security-audit](security-audit.md)
- [release-readiness](release-readiness.md)
- [odoo-module-review](odoo-module-review.md)
- [flutter-feature-review](flutter-feature-review.md)

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
