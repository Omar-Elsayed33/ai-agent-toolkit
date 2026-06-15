# Skill: clean-code-guard

> ⭐ The toolkit's primary code-quality guard. Source: [`skills/clean-code-guard/`](../../skills/clean-code-guard/)

[← Skills reference](../SKILLS.md) · [Documentation index](../README.md)

## Purpose

Review **generated or changed production code before it ships**, applying Clean
Code, SOLID, DRY/KISS/YAGNI, **and a layer of LLM-specific failure-mode checks**
that generic "follow clean code" instructions miss. It is the judgement layer
around code quality — not a linter — and works in **any programming language**.

## What This Skill Does

`clean-code-guard` runs in one of three modes:

- **Guard-pass mode** (recommended) — after code is generated/edited/refactored,
  it checks the diff against 23 always-applied imperatives and fixes violations
  before the work is presented, committed, or merged.
- **Live mode** (explicit) — when invoked *before* a risky edit, it applies the
  same imperatives while writing, then runs a self-check before delivery.
- **Review mode** — when asked to review/audit/rate code, it walks
  [`references/review-checklist.md`](../../skills/clean-code-guard/references/review-checklist.md)
  and produces a structured, prioritized findings report (no edits unless asked).

The rule bodies live in linked reference files:
[`naming-and-functions.md`](../../skills/clean-code-guard/references/naming-and-functions.md),
[`comments-and-formatting.md`](../../skills/clean-code-guard/references/comments-and-formatting.md),
[`solid.md`](../../skills/clean-code-guard/references/solid.md),
[`dry-kiss-yagni.md`](../../skills/clean-code-guard/references/dry-kiss-yagni.md),
[`ai-failure-modes.md`](../../skills/clean-code-guard/references/ai-failure-modes.md)
(the highest-leverage file for AI agents), and
[`review-checklist.md`](../../skills/clean-code-guard/references/review-checklist.md).

### Clean code rules (the 23 imperatives, grouped)

It enforces 23 imperative rules across these areas:

### Naming review
Names must reveal intent. It rejects placeholder names like `data`, `data2`,
`result`, `result_final`, `item`, `temp`, `value`, `obj`, `info`, `helper`,
`manager`, `utils`, and unqualified `handle_*` / `process_*` / `do_*`. A name must
answer *why it exists and what it does*.

### Function size review
Functions stay small — target **≤20 lines**, one level of abstraction, one thing.
**Four arguments is the hard ceiling**; at five, introduce a request/config
object. No boolean flag arguments (split into two functions). No output arguments
— a function is a command *or* a query (CQS), never both.

### Duplication review
Delete duplicated **knowledge**, not duplicated **text**: two functions that look
alike but encode different rules are not a DRY violation. The **wrong abstraction
is worse than duplication** — if an abstraction has accumulated per-caller branches,
re-inline it and delete dead branches before re-abstracting (Sandi Metz).

### Comment review
Comments explain **why, never what**. It deletes comments that paraphrase the line
below them, step-number scaffolding comments, and commented-out code (version
control exists). A docstring earns its place only by adding contracts the
signature cannot express.

### Error handling review
**Never swallow errors** with broad catch-all handling — catch only the specific
type you can recover from; otherwise let it propagate. Returning null/empty
"success" from a catch handler is forbidden unless the contract documents it. No
defensive guards for cases the type system/contract already excludes.

### Security basics
**Verify every import and external call** against the installed version (guards
against package/method hallucination — measured ~19.6% hallucination rate across
models). **No hardcoded "success" returns or mock fixtures in production code** —
fail explicitly if unimplemented; never disable or weaken a test to make it pass.

### Performance basics
Complexity ceiling: **cyclomatic ≤10, nesting depth ≤5** — refactor before
exceeding. Enumerate boundary cases (off-by-one, null/empty/one/many, even/odd,
unicode/byte) before writing them.

### Technical debt review
**No speculative anything** (YAGNI): no optional parameter, config flag, env var,
toggle, interface, factory, or base class without a present-day caller. **Strip
dead code** before delivery. **Read before write** — read the file and a neighbor,
match the existing style, use the project's helpers/error types/logging.

### Refactoring discipline
**Preserve observable behavior** when refactoring — same inputs/outputs/exceptions/
side effects/ordering. A bug found while refactoring is flagged separately and
fixed as its own change; never bundle a bug fix into a refactor.

### Approval impact
In review mode, findings are prioritized (behavioral bugs and brittleness first,
style last). These findings feed directly into an approval decision: unresolved
**must-fix** violations (swallowed errors, hallucinated APIs, hardcoded success,
behavior-changing "refactors") are blockers that should push a review verdict
toward **Approved With Changes** or **Rejected**.

## When To Use

- Reactively, after a coding agent writes/edits/refactors/fixes code — *before*
  presenting, committing, or merging.
- When the user asks: "review this PR", "is this safe to merge?", "make this
  cleaner", "audit this code", "refactor this", "fix this bug".
- Proactively (live mode) when explicitly invoked before a risky edit.

## When Not To Use

- Factual/conceptual questions, CI/tooling config, git workflow.
- Running or debugging tests.
- Pure architecture discussion, prose writing, data analysis.
- **Test-code review** → use [test-guard](test-guard.md) instead.
- As a replacement for linters/formatters/type checkers — it is the judgement
  layer, not mechanical verification.

## Inputs

- A diff, changed files, or target file(s) of **production** code (any language).
- Optionally, the project's `CLAUDE.md` / `AGENTS.md` and conventions (project
  rules win on conflict).

## Outputs

- **Guard/live mode:** corrected code (violations fixed) plus a short note of what
  changed and why.
- **Review mode:** a prioritized findings report — rule, location, why it
  violates, and a concrete fix — with must-fix issues called out first.

## Related Agents

- [code-reviewer-agent](../agents/code-reviewer-agent.md) — primary partner; see below.
- The implementation agents whose output it guards:
  [odoo-architect-agent](../agents/odoo-architect-agent.md),
  [flutter-lead-agent](../agents/flutter-lead-agent.md),
  [devops-agent](../agents/devops-agent.md),
  [database-architect-agent](../agents/database-architect-agent.md),
  [ai-architect-agent](../agents/ai-architect-agent.md).

### How it works with `code-reviewer-agent`

The [code-reviewer-agent](../agents/code-reviewer-agent.md) is an independent,
review-only quality gate that renders a verdict (Approved / Approved With Changes /
Rejected). `clean-code-guard` is the **rule engine** it leans on for the clean-code
dimension: the agent runs the skill's review-mode checklist, folds the findings
into its severity-rated list, and lets unresolved must-fix violations drive the
verdict. The agent adds intent-vs-implementation judgement, cross-stack risk, and
the final decision; the skill supplies the concrete, sourced rules.

### How it works with the `code-review` command

The [code-review](../commands/code-review.md) command orchestrates exactly this
pairing: it invokes `code-reviewer-agent` with `clean-code-guard` (plus optional
specialist agents) to review a diff — including the dedicated **comment review** —
and emit findings by severity, a Clean Code Guard findings section, and an
approval status.

## Related Commands

- [code-review](../commands/code-review.md) — primary use.
- [full-feature-review](../commands/full-feature-review.md) — the code-review stage.
- [odoo-module-review](../commands/odoo-module-review.md),
  [flutter-feature-review](../commands/flutter-feature-review.md) — stack-specific reviews.
- [release-readiness](../commands/release-readiness.md) — the code-quality gate.

## Example Usage

```text
# Guard pass after generation
I just implemented the checkout endpoint — run clean-code-guard on the diff before I commit.

# Review mode
Use clean-code-guard in review mode on src/payments/ and report findings by severity.

# Inside the code-review command
Use the code-review command on the current diff against main with
code-reviewer-agent and clean-code-guard, including comment review and a verdict.
```

### In each tool

- **Claude Code:** install the skill under `~/.claude/skills/` or
  `.claude/skills/`; it auto-triggers on review/refactor requests, or invoke
  `/clean-code-guard` explicitly. It pairs with the `/code-review` slash command.
- **Codex:** paste the skill's imperatives (or point at
  `skills/clean-code-guard/SKILL.md` via `AGENTS.md`) as a review rubric, then ask
  Codex to apply it to the diff.
- **Cursor:** add the skill as a `.cursor/rules/` rule or paste the imperatives
  into chat, then `@`-reference the changed files for a guard pass.

## Best Practices

- Run it as a **guard pass on the diff**, not on the whole codebase.
- Read the relevant reference file when you hit a rule you can't fully justify, or
  when the user pushes back (cite the primary source).
- Keep refactors and bug fixes as **separate** changes.
- Let the project's own linter/formatter/type-checker handle mechanical checks;
  use this skill for judgement.

## Limitations

- It does **not** run linters, static analysis, formatters, or tests — those are
  tool-level concerns.
- It does not enforce language-specific style preferences — defer to project tooling.
- It is a portable instruction skill (no MCP server, network, API key, or scripts
  required); `agents/openai.yaml` is lightweight display metadata only.
- Project conventions override the skill's defaults on conflict (document the
  exception).

## Arabic Explanation

`clean-code-guard` هي مهارة مراجعة **كود الإنتاج** قبل دمجه أو تسليمه. تطبّق مبادئ
Clean Code وSOLID وDRY/KISS/YAGNI، بالإضافة إلى طبقة فحوصات خاصة بأخطاء النماذج
اللغوية (مثل ابتلاع الأخطاء، واختلاق دوال/مكتبات غير موجودة، وإرجاع نجاح وهمي).
تعمل بثلاثة أوضاع: «حارس» بعد كتابة الكود لإصلاح المخالفات، و«مباشر» أثناء الكتابة،
و«مراجعة» لإنتاج تقرير مرتّب بالأولوية. تركّز على الأسماء الدالّة، وحجم الدوال
(≤20 سطرًا، ≤4 وسائط)، وحذف التكرار المعرفي، والتعليقات التي تشرح «لماذا» لا «ماذا»،
ومعالجة الأخطاء المحدّدة، والتعقيد (≤10)، وإزالة الكود الميت والمضاربة. تتكامل مع
[code-reviewer-agent](../agents/code-reviewer-agent.md) وأمر
[code-review](../commands/code-review.md): المخالفات الحرجة غير المُعالَجة تدفع
القرار نحو «موافقة بشروط» أو «رفض». ليست بديلًا عن أدوات الفحص الآلي (linters)
ولا تشغّل الاختبارات.

## English Explanation

`clean-code-guard` is the toolkit's production-code quality gate. Use it
reactively after any code is written or changed (and proactively before risky
edits) to catch the systematic ways both humans and LLMs ship bad code — vague
names, oversized functions, swallowed errors, hallucinated APIs, hardcoded
"success", speculative complexity, and behavior-changing "refactors". It produces
fixed code (guard/live) or a prioritized findings report (review), and it is the
rule engine behind the [code-reviewer-agent](../agents/code-reviewer-agent.md) and
the [code-review](../commands/code-review.md) command, where unresolved must-fix
findings drive the approval verdict. It complements, but never replaces, the
project's linters, type checkers, and tests.

## Source Files Reviewed

- [`skills/clean-code-guard/SKILL.md`](../../skills/clean-code-guard/SKILL.md)
- `skills/clean-code-guard/references/` — `naming-and-functions.md`,
  `comments-and-formatting.md`, `solid.md`, `dry-kiss-yagni.md`,
  `ai-failure-modes.md`, `review-checklist.md`, `sources.md`
- `skills/clean-code-guard/agents/openai.yaml` (display metadata)

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Documentation index](../README.md)
