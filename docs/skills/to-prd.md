# Skill: to-prd

> Source: [`skills/to-prd/`](../../skills/to-prd/)

[← Skills reference](../SKILLS.md) · [Documentation index](../README.md)

## Purpose

Turn the **current conversation context and codebase understanding** into a
Product Requirements Document (PRD) and publish it to the project issue tracker.
It is the bridge between an in-progress discussion (or a finished exploration)
and a tracked, agent-ready work item — without restarting the conversation as an
interview.

## What This Skill Does

`to-prd` synthesizes everything already established in the current conversation
and codebase exploration into a structured PRD, then publishes that PRD to the
project issue tracker with the `ready-for-agent` triage label — no additional
triage required.

It explicitly **does NOT interview the user**. It works from context already
gathered; it does not ask a fresh round of discovery questions.

Its process is:

1. **Explore the repo** to understand the current state of the codebase (if not
   already done). It uses the project's domain glossary vocabulary throughout the
   PRD and respects any ADRs in the area being touched.
2. **Sketch the test seams** at which the feature will be tested. It **prefers
   existing seams to new ones** and uses the **highest seam possible**; if new
   seams are needed, it proposes them at the highest point it can — and checks
   with the user that the seams match their expectations.
3. **Write the PRD** using the fixed template below, then **publish it to the
   issue tracker** and apply the `ready-for-agent` label.

The PRD template has seven sections, in this order:

- **Problem Statement** — the problem the user faces, from the user's perspective.
- **Solution** — the solution, from the user's perspective.
- **User Stories** — a long, numbered list in the form
  *"As an `<actor>`, I want a `<feature>`, so that `<benefit>`"*, extensive enough
  to cover all aspects of the feature.
- **Implementation Decisions** — modules to build/modify, their interfaces,
  technical clarifications, architectural decisions, schema changes, API
  contracts, and specific interactions.
- **Testing Decisions** — what makes a good test (test external behavior, not
  implementation details), which modules will be tested, and prior art for the
  tests in the codebase.
- **Out of Scope** — what is deliberately excluded.
- **Further Notes** — any remaining notes about the feature.

Two content rules govern the PRD body:

- **No file paths or code snippets** in Implementation Decisions — they go stale
  quickly.
- **One exception:** if a prototype produced a snippet that encodes a decision
  more precisely than prose can (a state machine, reducer, schema, or type
  shape), it is inlined within the relevant decision, trimmed to the
  decision-rich parts, and briefly noted as coming from a prototype.

## When To Use

- After a design or scoping discussion, when the user wants to **capture the
  agreed feature as a tracked PRD** without re-explaining it.
- When the user says something like "create a PRD from this", "turn this into a
  PRD", or "write this up and put it in the tracker".
- When enough context already exists in the conversation or codebase to write a
  faithful PRD.

## When Not To Use

- When requirements have **not yet been gathered** — this skill does not
  interview; do the discovery first (e.g. with the
  [product-manager-agent](../agents/product-manager-agent.md)).
- When you only need to break an already-written PRD or plan into individual
  tracker items → use the [to-issues](to-issues.md) skill.
- When you need to classify or label existing tracker items → use the
  [triage](triage.md) skill.
- When the issue tracker and label vocabulary have not been configured (see
  [Limitations](#limitations)).

## Inputs

- The **current conversation context** — the discussion, decisions, and
  clarifications already made.
- The **codebase** — explored for current state, domain glossary vocabulary, and
  any relevant ADRs.
- **Test seams** confirmed with the user.
- A configured **issue tracker** and **triage label vocabulary** (provided via
  setup — see [Limitations](#limitations)).

## Outputs

- A **PRD** written to the configured project issue tracker, structured with the
  seven template sections above.
- The **`ready-for-agent`** triage label applied to that tracker item (no further
  triage step needed).

## Related Agents

- [product-manager-agent](../agents/product-manager-agent.md) — strong overlap.
  The PM agent is the one that **authors PRDs** (gathering requirements, defining
  problem/solution and acceptance criteria); this skill **automates the
  publishing step** — synthesizing existing context into the PRD template and
  pushing it to the tracker with the `ready-for-agent` label. Use the agent to
  do the product thinking; use this skill to get the result into the tracker.

## Related Commands

- [full-feature-review](../commands/full-feature-review.md) — a multi-stage
  feature review where a published, agent-ready PRD is the natural starting point.
- Pairs with the [to-issues](to-issues.md) skill (break a PRD/plan into
  individual tracker items) and the [triage](triage.md) skill (classify and label
  tracker items).

## Example Usage

```text
# After a scoping discussion
We've settled the design — create a PRD from this conversation and publish it to the tracker.

# Explicit invocation
/to-prd

# Synthesize from current context
Turn what we've discussed about the balance-display feature into a PRD with the ready-for-agent label.
```

## Best Practices

- **Gather context first.** This skill synthesizes; it does not interview. Make
  sure the problem, solution, and key decisions are already established in the
  conversation.
- **Confirm the test seams** with the user before writing — prefer existing
  seams, use the highest seam possible, and propose new seams at the highest
  point.
- **Use the project's domain glossary** vocabulary throughout the PRD and respect
  area-relevant ADRs.
- **Keep Implementation Decisions prose-first** — no file paths or snippets,
  except a trimmed prototype-derived snippet that encodes a decision more
  precisely than prose can.
- **Make User Stories extensive** — cover all aspects of the feature in the
  *"As an actor, I want a feature, so that benefit"* form.
- **Define good tests as external-behavior tests** and cite prior art in the
  codebase.

## Limitations

- **Requires external setup not bundled in this toolkit.** The skill depends on
  the project issue tracker and the triage label vocabulary (including the
  `ready-for-agent` label) being provided to the agent. The source instructs
  running `/setup-matt-pocock-skills` if they have not been provided. That setup
  command is **not part of this toolkit** — you must configure the tracker and
  label mapping yourself before this skill can publish.
- **Does not interview the user.** If the underlying context is thin or wrong,
  the PRD will be too — quality depends entirely on the prior conversation and
  codebase exploration.
- The skill's instructions describe publishing and labeling; the actual tracker
  integration is environment-specific and out of scope of the skill file itself.

## Arabic Explanation

`to-prd` مهارة تُحوّل سياق المحادثة الحالية وفهم قاعدة الشيفرة إلى **وثيقة متطلبات
منتج (PRD)** ثم تنشرها في متتبّع المهام للمشروع وتضع عليها وسم `ready-for-agent`
دون الحاجة إلى تصنيف إضافي. المهارة **لا تُجري مقابلة مع المستخدم** — بل تُلخّص ما
هو معروف بالفعل. خطواتها: استكشاف المستودع واستخدام مصطلحات قاموس المجال واحترام
قرارات التصميم (ADRs)؛ ثم تحديد «نقاط الاختبار» (seams) مع تفضيل القائم منها
واستخدام أعلى نقطة ممكنة والتحقق من توقّعات المستخدم؛ ثم كتابة الوثيقة وفق قالب من
سبعة أقسام: بيان المشكلة، والحل، وقصص المستخدم (قائمة مرقّمة طويلة بصيغة «بصفتي…
أريد… حتى…»)، وقرارات التنفيذ، وقرارات الاختبار، وما هو خارج النطاق، وملاحظات
إضافية. قاعدتان مهمتان: لا مسارات ملفات ولا مقتطفات شيفرة في قرارات التنفيذ —
باستثناء مقتطف ناتج عن نموذج أولي يُجسّد قرارًا بدقّة لا يقدر النص عليها (آلة حالات،
أو مُخفِّض، أو مخطّط، أو شكل نوع). تتداخل بقوة مع
[product-manager-agent](../agents/product-manager-agent.md) الذي يؤلّف الوثائق،
بينما تتولّى هذه المهارة أتمتة النشر. تحتاج إلى إعداد متتبّع المهام ومفردات الوسوم
عبر `/setup-matt-pocock-skills`، وهو إعداد **غير مضمَّن** في هذه الأدوات.

## English Explanation

`to-prd` converts the current conversation and codebase context into a PRD and
publishes it to the issue tracker with the `ready-for-agent` label — without
interviewing the user. It first explores the repo (using the domain glossary and
respecting ADRs), then sketches the test seams (preferring existing ones, at the
highest point, confirmed with the user), then writes the PRD against a fixed
seven-section template (Problem Statement, Solution, User Stories, Implementation
Decisions, Testing Decisions, Out of Scope, Further Notes) and pushes it to the
tracker. Implementation Decisions stay prose-only — no file paths or snippets —
except a trimmed prototype-derived snippet that encodes a decision more precisely
than prose. It overlaps strongly with the
[product-manager-agent](../agents/product-manager-agent.md): the PM agent authors
PRDs, while this skill automates publishing them. It pairs with the
[to-issues](to-issues.md) and [triage](triage.md) skills and feeds the
[full-feature-review](../commands/full-feature-review.md) command. It requires an
issue tracker and label vocabulary configured via `/setup-matt-pocock-skills`,
which is **not bundled** in this toolkit.

## Source Files Reviewed

- [`skills/to-prd/SKILL.md`](../../skills/to-prd/SKILL.md)

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Documentation index](../README.md)
