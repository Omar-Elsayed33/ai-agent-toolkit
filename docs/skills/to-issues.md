# Skill: to-issues

## Purpose

Break a plan, spec, or PRD into independently-grabbable issues on the project
issue tracker. The skill turns a body of planning material into a set of small,
self-contained tickets that an agent (or a human) can pick up and complete one
at a time, in the correct dependency order.

## What This Skill Does

This skill decomposes a plan into issues using **tracer-bullet vertical slices**.
Each slice is a thin path that cuts through **all** integration layers
end-to-end (schema, API, UI, tests) rather than a horizontal slice of a single
layer. A completed slice is demoable or verifiable on its own, and the skill
prefers many thin slices over a few thick ones.

Every slice is classified as either:

- **HITL** (human-in-the-loop) — requires human interaction, such as an
  architectural decision or a design review.
- **AFK** (away-from-keyboard) — can be implemented and merged without human
  interaction.

The skill prefers **AFK** over HITL wherever possible.

Before publishing, it **quizzes the user** on the proposed breakdown — presenting
each slice as a numbered entry (Title, Type, Blocked by, and user stories
covered) and asking whether the granularity feels right, whether the dependency
relationships are correct, whether any slices should be merged or split, and
whether the HITL/AFK classifications are correct. It iterates until the user
approves.

Once approved, it **publishes the issues in dependency order** (blockers first,
so real issue identifiers can be referenced in the "Blocked by" field) using the
issue body template:

- **Parent** — reference to the parent issue (omitted if the source was not an
  existing issue).
- **What to build** — a concise, end-to-end description of the vertical slice,
  not a layer-by-layer implementation. File paths and code snippets are avoided
  because they go stale; the one exception is a decision-encoding snippet from a
  prototype (state machine, reducer, schema, type shape), trimmed to the
  decision-rich parts.
- **Acceptance criteria** — a checklist of verifiable criteria.
- **Blocked by** — a reference to the blocking ticket, or "None - can start
  immediately" if there are no blockers.

Issues ready for AFK agents are published with the correct triage label unless
instructed otherwise. The skill does **not** close or modify any parent issue.

## When To Use

- The user wants to convert a plan, spec, or PRD into issues.
- The user wants to create implementation tickets from existing planning
  material.
- The user wants to break a body of work down into independently-grabbable
  issues.
- An issue reference (issue number, URL, or path) is available and should be
  expanded into child slices.

## When Not To Use

- There is no plan, spec, or PRD yet to break down — produce one first (see the
  [to-prd](to-prd.md) skill).
- The issue tracker and triage label vocabulary have not been provided to the
  agent (see [Limitations](#limitations)).
- The goal is to triage or label existing issues rather than create new ones —
  use the [triage](triage.md) skill.
- You need to modify or close a parent/source issue — this skill explicitly does
  not do that.

## Inputs

- **Conversation context** — whatever plan, spec, or PRD material is already in
  the conversation.
- **Optional issue reference** — an issue number, URL, or path passed as an
  argument; if provided, the skill fetches it from the issue tracker and reads
  its full body and comments.
- **Codebase (optional)** — explored when needed so issue titles and
  descriptions use the project's domain glossary vocabulary and respect ADRs in
  the area being touched.
- **Issue tracker + triage label vocabulary** — must have been provided to the
  agent (see [Limitations](#limitations)).

## Outputs

- A user-approved, numbered breakdown of vertical slices (Title, Type =
  HITL/AFK, Blocked by, user stories covered).
- One published issue per approved slice on the project issue tracker, created
  in dependency order, each following the Parent / What to build / Acceptance
  criteria / Blocked by template.
- Issues for AFK agents carry the correct triage label unless instructed
  otherwise.
- The parent/source issue is left unchanged.

## Related Agents

- [product-manager-agent](../agents/product-manager-agent.md) — owns the upstream
  plan/spec/PRD and the user stories the slices are derived from.
- [cto-agent](../agents/cto-agent.md) — relevant for architectural decisions that
  surface as HITL slices.

## Related Commands

- [full-feature-review](../commands/full-feature-review.md) — useful for
  validating a feature once its slices are implemented.
- Pairs with the [to-prd](to-prd.md) skill (produces the plan this skill consumes)
  and the [triage](triage.md) skill (manages labels on the issues it creates).

## Example Usage

```text
to-issues
```

```text
to-issues #142
```

```text
to-issues https://<issue-tracker>/project/issues/142
```

Typical flow:

1. The skill gathers context from the conversation, fetching the referenced
   issue's body and comments if a reference was passed.
2. It optionally explores the codebase to align titles/descriptions with the
   domain glossary and ADRs.
3. It drafts tracer-bullet vertical slices and presents them as a numbered list
   with Title, Type (HITL/AFK), Blocked by, and user stories covered.
4. It quizzes the user on granularity, dependencies, splitting/merging, and
   HITL/AFK classification, iterating until approved.
5. It publishes the approved slices to the issue tracker in dependency order,
   using the issue template and applying the correct triage label for
   AFK-ready issues.

## Best Practices

- Make each slice a **complete vertical path** through every layer, not a
  horizontal slice of one layer.
- Ensure each completed slice is demoable or verifiable on its own.
- Prefer **many thin slices** over a few thick ones.
- Prefer **AFK** slices over HITL where possible.
- Describe **end-to-end behavior** in "What to build"; avoid file paths and code
  snippets that go stale. Inline a snippet only when it encodes a decision more
  precisely than prose (state machine, reducer, schema, type shape), trimmed to
  the decision-rich parts and noted as coming from a prototype.
- Use the project's **domain glossary vocabulary** in titles and descriptions,
  and respect ADRs in the area being touched.
- Publish in **dependency order** so "Blocked by" can reference real issue
  identifiers.
- Get explicit **user approval** of the breakdown before publishing.

## Limitations

- **Requires the issue tracker and triage label vocabulary to be configured.**
  The source skill states the issue tracker and triage label vocabulary "should
  have been provided to you — run `/setup-matt-pocock-skills` if not." That
  `/setup-matt-pocock-skills` mapping is **not bundled in this toolkit**. Without
  it, the skill has no concrete issue tracker to publish to and no triage label
  vocabulary to apply, so the publish step (and correct labeling) cannot run as
  described.
- The skill **does not modify or close** any parent/source issue by design.
- Codebase exploration is **optional**; if skipped, titles/descriptions may not
  fully align with the domain glossary or ADRs.

## Arabic Explanation

شرح عربي دقيق:

تقوم هذه المهارة بتحويل خطة أو مواصفات أو وثيقة متطلبات منتج (PRD) إلى مجموعة من
"الإصدارات/التذاكر" (issues) على متعقّب المهام بحيث يستطيع أي وكيل أو شخص التقاط
كل تذكرة وإنجازها بمفردها.

الفكرة الأساسية هي تقسيم الخطة إلى **شرائح رأسية** على شكل "رصاصات تتبّع"
(tracer-bullet vertical slices). كل شريحة تمرّ عبر **جميع الطبقات** من البداية إلى
النهاية (قاعدة البيانات، الواجهة البرمجية API، واجهة المستخدم UI، والاختبارات)،
وليست شريحة أفقية لطبقة واحدة فقط. ويجب أن تكون كل شريحة مكتملة قابلة للعرض أو
للتحقق منها بمفردها، مع تفضيل عدد كبير من الشرائح الرفيعة على عدد قليل من الشرائح
السميكة.

تُصنَّف كل شريحة إما:

- **HITL** (تتطلب تدخّل الإنسان) — مثل قرار معماري أو مراجعة تصميم.
- **AFK** (يمكن تنفيذها ودمجها دون تدخّل بشري).

وتُفضَّل شرائح AFK على HITL كلما أمكن.

قبل النشر، تعرض المهارة التقسيم المقترح كقائمة مرقّمة (العنوان، النوع HITL/AFK،
"محجوبة بواسطة" أي الشرائح التي يجب إنجازها أولًا، وقصص المستخدم المغطّاة)، ثم
تسأل المستخدم عن مدى ملاءمة درجة التفصيل، وصحّة علاقات الاعتماد، وهل يجب دمج أو
تقسيم بعض الشرائح، وهل التصنيف HITL/AFK صحيح، وتكرّر ذلك حتى يوافق المستخدم.

بعد الموافقة، تنشر التذاكر **بترتيب الاعتماد** (الحاجبة أولًا) باستخدام القالب:
القسم الأب (Parent)، وماذا نبني (What to build)، ومعايير القبول (Acceptance
criteria)، و"محجوبة بواسطة" (Blocked by). وتُضاف وسوم الفرز (triage labels)
الصحيحة للتذاكر الجاهزة لوكلاء AFK ما لم يُطلب خلاف ذلك. ولا تقوم المهارة بإغلاق
أو تعديل أي تذكرة أب.

ملاحظة مهمة: تعتمد المهارة على وجود متعقّب مهام مُعرَّف ومفردات وسوم الفرز عبر
`/setup-matt-pocock-skills`، وهذا الإعداد **غير مضمَّن** في هذه الحزمة، لذا لا
تعمل خطوة النشر والوسم كما هو موصوف بدونه.

## English Explanation

The to-issues skill converts existing planning material (a plan, spec, or PRD)
into independently-grabbable tickets on the issue tracker. It decomposes the work
into tracer-bullet vertical slices — each cutting end-to-end through every layer
(schema, API, UI, tests) so a finished slice is demoable on its own — and favors
many thin slices over a few thick ones. Slices are tagged HITL (needs human
interaction) or AFK (mergeable without it), with AFK preferred.

The skill presents the breakdown as a numbered list, quizzes the user on
granularity, dependencies, splitting/merging, and HITL/AFK classification, and
iterates until approved. It then publishes the issues in dependency order using a
fixed template (Parent, What to build, Acceptance criteria, Blocked by), applies
the correct triage label to AFK-ready issues, and never modifies or closes the
parent issue. It depends on an issue tracker and triage label vocabulary supplied
via `/setup-matt-pocock-skills`, which is not bundled in this toolkit.

## Source Files Reviewed

- `skills/to-issues/SKILL.md`

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Documentation index](../README.md)
