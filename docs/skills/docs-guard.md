# Skill: docs-guard

> Reviews generated or changed documentation before it ships. Source: [`skills/docs-guard/`](../../skills/docs-guard/)

[← Skills reference](../SKILLS.md) · [Documentation index](../README.md)

## Purpose

Review **generated or changed documentation before it ships** — READMEs, API
references, docstrings, PHPDoc/JSDoc, changelogs, tutorials, and doc sites —
and verify every claim against the source. The core principle: documentation is
a set of **claims about a codebase, and every claim is checkable**. AI agents
document from memory of how APIs *usually* look rather than from the code in
front of them, and the prose sounds authoritative whether or not it is true.
This skill checks the claims, because it has the source.

## What This Skill Does

`docs-guard` runs in one of three modes:

- **Guard-pass mode** (recommended) — after documentation or docstrings have
  been generated or edited, verify every claim against the source and run the
  self-check before delivery.
- **Live mode** (explicit) — when invoked *before* writing docs, read the actual
  implementation first, document what it does, then run the self-check before
  delivery.
- **Review mode** — when asked to review, audit, or fact-check docs, walk
  [`references/review-checklist.md`](../../skills/docs-guard/references/review-checklist.md)
  against the target docs and produce a findings report with `file:line`
  evidence. Do not rewrite in review mode unless asked.

Before applying the rules, it adapts to the project: read `CLAUDE.md` /
`AGENTS.md` and any docs style guide (project conventions win on conflict),
identify the doc surfaces that must move together (README, reference docs,
docstrings, changelog, examples, config samples), and note the project's version
policy.

### The 10 rules, grouped

**Accuracy — must fix (Rules 1–4):**

1. **Every referenced symbol must exist.** Every function, method, class, hook,
   CLI command, flag, endpoint, config key, env var, and file path is verified
   against the actual source, CLI help output, route table, or schema — by
   reading it, not recalling it. An unverifiable reference does not ship.
   Procedure:
   [`references/verification.md`](../../skills/docs-guard/references/verification.md).
2. **Every code sample must work.** Imports resolve, APIs exist with the
   documented signatures (names, argument order, defaults, return shape), and the
   sample runs outside the author's machine — no hardcoded local paths, no real
   credentials, no implicit prior state. Rules:
   [`references/code-samples.md`](../../skills/docs-guard/references/code-samples.md).
3. **Document the code's actual behavior, not its intended behavior.** Read the
   implementation before describing it. Where code and comments/specs disagree,
   the code is the truth — and flag the disagreement to the user instead of
   silently picking a side.
4. **No unverifiable claims.** Performance numbers, compatibility matrices, scale
   limits, and "production-ready" assertions require a source in the repository
   (benchmark script, CI matrix, changelog entry) or they come out.

**Versioning and drift — should fix (Rules 5–6):**

5. **Versions are explicit.** Features, flags, and behaviors state the version
   that introduced them when the project tracks versions. Prerequisites are
   pinned or ranged, never "latest". Deprecated items say so, with the replacement.
6. **A code change owes a docs change.** On a rename, signature change, new
   default, or removed flag, update every doc surface that mentions it in the
   same change. Grep the docs for the old symbol before finishing.

**Substance — should fix (Rules 7–9):**

7. **No filler, no slop.** Delete docstrings that paraphrase the signature,
   sections that restate their heading, marketing adjectives in technical prose
   ("powerful", "seamless", "blazingly fast"), and intro padding. A docstring
   earns its place by adding contracts the signature cannot express: units,
   ranges, error conditions, side effects, threading/ordering guarantees.
8. **Don't paraphrase upstream docs.** Link to external documentation instead of
   restating it — paraphrased upstream docs drift the moment upstream changes.
   Document only your project's relationship to the external thing.
9. **Examples cover the failure path too.** Show what the error looks like and
   what the caller should do — using the error types the code actually raises
   (verify per Rule 1).

**Structure — worth noting (Rule 10):**

10. **Navigation tells the truth.** Headings describe their sections, the table
    of contents matches the actual headings, internal links and anchors resolve,
    and there are no TODO stubs or "coming soon" sections in published docs —
    unwritten sections are removed, not promised.

### Severity guide

- **Must fix:** Rules 1–4 — false documentation is worse than no documentation;
  readers act on it.
- **Should fix:** Rules 5–9 — drift debt and noise that buries the signal.
- **Worth noting:** Rule 10 — navigation and polish.

The rule bodies and procedures live in linked reference files:
[`verification.md`](../../skills/docs-guard/references/verification.md) (extracting
and checking claims),
[`code-samples.md`](../../skills/docs-guard/references/code-samples.md) (what makes
a sample shippable),
[`docstrings.md`](../../skills/docs-guard/references/docstrings.md)
(docstring/PHPDoc/JSDoc rules and the paraphrase test),
[`review-checklist.md`](../../skills/docs-guard/references/review-checklist.md)
(the review-mode walk-through), and
[`sources.md`](../../skills/docs-guard/references/sources.md) (research and
style-guide URLs).

## When To Use

- Reactively, after an agent writes or edits docs — *before* publishing.
- After code changes documented behavior (rename, signature, default, flag).
- When the user says: "review the docs", "is this documentation accurate",
  "update the docs", "write a README", "document this API", "add a docstring", or
  "add a changelog entry".
- In live mode, when explicitly invoked before writing docs.

## When Not To Use

- **Production code review** → use [clean-code-guard](clean-code-guard.md). This
  skill reviews what the docs *claim about* the code, not the code itself.
- **Test-code review** → use [test-guard](test-guard.md).
- Marketing copy, blog posts, prose style editing of non-technical writing, or
  documentation-site theming.
- Generating documentation strategy or information architecture from scratch — it
  guards accuracy and substance, not scope decisions.

## Inputs

- The target docs: README, API reference, docstrings/PHPDoc/JSDoc, changelog,
  tutorial, config sample, or doc site — generated, edited, or to be reviewed.
- The **source of truth** to verify against: the codebase, CLI help output, route
  table, schema, changelog, and dependency manifests.
- Optionally, the project's `CLAUDE.md` / `AGENTS.md`, docs style guide, and
  version policy (project conventions win on conflict).

## Outputs

- **Guard/live mode:** verified docs (or docstrings) with every symbol, sample,
  number, and link checked against the source, delivered only after the
  self-check passes.
- **Review mode:** a findings report using the Claim / Reality / Fix format, each
  finding citing the contradicting `file:line`, led by the count
  ("N claims checked, M false, K unverifiable"), Rule 1–4 findings first, then
  drift, then substance, then navigation — and ending with a verdict
  (publish / fix first / do not publish) plus up to three things the docs do well.

## Related Agents

- [technical-writer-agent](../agents/technical-writer-agent.md) — **primary**.
  The writer produces and standardizes documentation; `docs-guard` is the
  accuracy-and-substance guard pass that verifies its output against the source
  and reports docs-vs-code drift.

## Related Commands

- [documentation-generation](../commands/documentation-generation.md) — generates
  docs that this skill then guards for accuracy.
- [project-html-report](../commands/project-html-report.md) — produces a project
  report whose documentation claims this skill can verify.
- [full-feature-review](../commands/full-feature-review.md) — the broader review
  flow whose documentation stage this skill covers.

## Example Usage

```text
# Guard pass after generating docs
I just wrote the README for the orders API — run docs-guard before I publish it.

# Live mode (before writing)
Use docs-guard to document the checkout endpoint: read the implementation first,
then write the reference.

# Review mode
Use docs-guard in review mode on docs/api/ and report findings with file:line
evidence and a publish verdict.
```

### In each tool

- **Claude Code:** install the skill under `~/.claude/skills/` or
  `.claude/skills/`; it auto-triggers on docs requests ("review the docs",
  "document this API", "add a docstring"), or invoke `/docs-guard` explicitly.
- **Codex:** point at `skills/docs-guard/SKILL.md` via `AGENTS.md` (or paste the
  10 rules) as a review rubric, then ask Codex to apply it to the docs.
- **Cursor:** add the skill as a `.cursor/rules/` rule or paste the rules into
  chat, then `@`-reference the doc files for a guard pass.

## Best Practices

- Verify every claim against the source **in this session** — by reading the
  definition site, parser, route table, or schema, not from memory.
- Prefer executable checks when the runtime allows: run `--help`, run the sample,
  run a link checker; source-reading is the floor, not the ceiling.
- When you cannot verify (private dependency, external service, missing schema),
  say so explicitly, downgrade the claim to what is verifiable, and never decorate
  an unverified claim with confident language.
- On any code change touching a documented API, grep all doc surfaces for the old
  symbol — samples are where stale references hide.
- Use realistic sample data (including non-ASCII where text handling matters) and
  unmistakable placeholders for secrets (`YOUR_API_KEY`, `example.com`, RFC 5737
  IPs); never paste real-looking tokens.
- In review mode, give accuracy credit — a review that verifies 40 claims and
  finds 2 false is a good result; say so.

## Limitations

- It does **not** review the code itself — that is
  [clean-code-guard](clean-code-guard.md)'s jurisdiction; this skill reviews what
  the docs *claim about* the code.
- It does not generate documentation strategy or information architecture from
  scratch — it guards accuracy and substance, not scope decisions.
- It does not enforce a prose style guide — tone belongs to the project; truth
  belongs to this skill.
- Verification depth is bounded by source availability: an unreachable external
  service or private dependency can only be verified up to the project's own code.
- It is a portable instruction skill (no MCP server, network, API key, or scripts
  required); `agents/openai.yaml` is lightweight display metadata only.

## Arabic Explanation

`docs-guard` مهارة لمراجعة **التوثيق** المُولَّد أو المُعدَّل قبل نشره — مثل ملفات
README ومراجع الـAPI وتعليقات التوثيق (docstrings وPHPDoc وJSDoc) وسجلات التغيير
والدروس ومواقع التوثيق. المبدأ الأساسي: التوثيق مجموعة **ادعاءات عن الشيفرة، وكل
ادعاء قابل للتحقّق**؛ لأن نماذج الذكاء الاصطناعي توثّق من ذاكرتها لكيفية ظهور
الواجهات «عادةً» لا من الشيفرة الفعلية. تعمل بثلاثة أوضاع: «حارس» للتحقّق بعد
الكتابة، و«مباشر» بقراءة التنفيذ قبل الكتابة، و«مراجعة» لإنتاج تقرير بالأدلّة
(`file:line`) دون إعادة كتابة إلا عند الطلب. تطبّق عشر قواعد مجمَّعة: الدقّة
(القواعد 1–4: كل رمز مذكور موجود، وكل مثال شيفرة يعمل، وتوثيق السلوك الفعلي لا
المقصود، ولا ادعاءات غير قابلة للتحقّق) وهي «يجب إصلاحها»؛ ثم الإصدارات والانحراف
(5–6: تحديد الإصدارات بوضوح، وأي تغيير في الشيفرة يستوجب تغييرًا في التوثيق)؛ ثم
الجوهر (7–9: لا حشو، ولا إعادة صياغة لتوثيق خارجي، وتغطية مسار الفشل)؛ ثم البنية
(10: روابط وعناوين صادقة). تتكامل مع
[technical-writer-agent](../agents/technical-writer-agent.md) باعتباره الشريك
الأساسي. ليست بديلًا عن مراجعة الكود ([clean-code-guard](clean-code-guard.md)) ولا
عن مراجعة الاختبارات، ولا تفرض أسلوب صياغة.

## English Explanation

`docs-guard` is the toolkit's documentation accuracy gate. Use it reactively after
any docs are written or changed (and in live mode before writing) to catch the way
AI agents document from memory rather than from the source: invented symbols,
broken code samples, intended-behavior-as-documented, unverifiable performance and
compatibility claims, version drift, paraphrased upstream docs, happy-path-only
examples, and dead navigation. It enforces 10 rules grouped into accuracy
(must-fix 1–4), versioning and drift (5–6), substance (7–9), and structure (10),
and runs in guard-pass, live, or review mode. It produces verified docs
(guard/live) or a Claim / Reality / Fix findings report with `file:line` evidence
and a publish verdict (review). It is the partner of the
[technical-writer-agent](../agents/technical-writer-agent.md), and it complements
[clean-code-guard](clean-code-guard.md) and [test-guard](test-guard.md) without
overlapping their jurisdiction.

## Source Files Reviewed

- [`skills/docs-guard/SKILL.md`](../../skills/docs-guard/SKILL.md)
- `skills/docs-guard/references/` — `verification.md`, `code-samples.md`,
  `docstrings.md`, `review-checklist.md`, `sources.md`
- `skills/docs-guard/agents/openai.yaml` (display metadata)

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Documentation index](../README.md)
