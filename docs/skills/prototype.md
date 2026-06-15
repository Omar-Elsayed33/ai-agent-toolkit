# Skill: prototype

## Purpose

Build a throwaway prototype to flesh out a design before committing to it. A prototype is **throwaway code that answers a question** — and the question decides the shape of the artifact. The skill routes between two distinct branches: a runnable terminal app for state/business-logic questions, or several radically different UI variations toggleable from one route.

## What This Skill Does

The skill identifies which question is being answered — from the user's prompt, the surrounding code, or by asking if the user is reachable — and routes to one of two branches. Getting the branch wrong wastes the whole prototype, so the routing decision comes first.

**Two branches:**

- **LOGIC.md** — a runnable interactive terminal app (TUI) for **state / business-logic / data-shape questions**. Used when the question is "does this state machine handle X then Y", "does this data model let me represent this case", or "what should this API look like" — anything where the user wants to **press buttons and watch state change**. The logic is isolated in a small, pure, portable module (a reducer `(state, action) => state`, a state machine, a set of pure functions, or a class with a clear method surface), and a thin throwaway TUI shell wraps it.
- **UI.md** — **several radically different UI variations on a single route**, toggled via a `?variant=` URL search param plus a floating bottom bar. Used when the question is "what should this look like". Variants must be **structurally different** (different layout, hierarchy, primary affordance — not just colour). Default to **3 variants**, capped at 5.

If the branch is genuinely ambiguous and the user isn't reachable, default to whichever branch better matches the surrounding code — a backend module leans logic, a page or component leans UI — and state that assumption at the top of the prototype.

**Shared rules that apply to both branches:**

1. **Throwaway from day one, and clearly marked as such.** Locate the prototype close to where it will be used, but name it so a casual reader sees it's a prototype, not production. For UI routes, obey the project's existing routing convention.
2. **One command to run.** Whatever the project's existing task runner supports (`pnpm <name>`, `python <path>`, `bun <path>`, etc.) — startable without thinking.
3. **No persistence by default.** State lives in memory. If the question explicitly involves a database, hit a scratch DB or local file with a clear "PROTOTYPE — wipe me" name.
4. **Skip the polish.** No tests, no error handling beyond what makes it runnable, no abstractions.
5. **Surface the state.** Print or render the full relevant state after every action (logic) or on every variant switch (UI).
6. **Delete or absorb when done.** When the question is answered, either delete the prototype or fold the validated decision into the real code — don't leave it rotting in the repo.

**Capture the answer durably.** The _answer_ is the only thing worth keeping. Capture it somewhere durable — commit message, ADR, issue, or a `NOTES.md` next to the prototype — along with the question it was answering. If the user is around, that's a quick conversation; if not, leave the placeholder so the verdict can be filled in before the prototype is deleted.

## When To Use

- The user wants to prototype, sanity-check a data model or state machine, mock up a UI, or explore design options.
- The user says "prototype this", "let me play with it", or "try a few designs".
- **Logic branch:** "I'm not sure if this state machine handles the edge case where X then Y", "does this data model actually let me represent the case where...", "I want to feel out what the API should look like before writing it", or anything where the user wants to press buttons and watch state change.
- **UI branch:** "what should this page look like", "I want to see a few options for this dashboard before committing", "try a different layout for the settings screen", or any time the user would otherwise spend a day picking between three vague mockups in their head.

## When Not To Use

- When you need production code — prototypes are written under throwaway constraints (no tests, minimal error handling) and must be rewritten properly when folded in.
- **Don't promote a prototype directly to production.** Rewrite it when you fold it in.
- **Don't add tests** — a prototype that needs tests is no longer a prototype.
- **Don't generalise** ("what if we wanted to support X later") — the prototype answers one question.
- **Logic branch:** don't wire it to the real database (use an in-memory store unless the question is specifically about persistence); don't blur the logic and the TUI together (the pure module must not reference `console.log`, prompts, or terminal escape codes); don't ship the TUI shell into production.
- **UI branch:** don't make variants that differ only in colour or copy (that's a tweak, not a prototype); don't share too much code between variants (a shared `<Header>` is fine, a shared `<Layout>` defeats the point); don't wire variants to real mutations (point them at a stub — read-only is fine).

## Inputs

- **The question being answered** — the single thing the prototype exists to resolve. Stated explicitly before any code: one paragraph in the prototype's README or a top-of-file comment.
- **The branch decision** — logic vs UI, derived from the prompt, the surrounding code, or by asking the user.
- **The host project's conventions** — runtime/language, task runner, routing convention, and component library / styling system. Match these; don't add a new package manager, runtime, or top-level structure just for the prototype.
- **The host page (UI branch)** — for sub-shape A, the existing route to mount variants into; its existing data fetching, params, and auth stay in place.
- **N variants (UI branch)** — defaults to 3, capped at 5.

## Outputs

- **Logic branch:** a portable pure logic module (reducer / state machine / pure functions / class) plus a thin throwaway TUI shell that clears the screen each tick and re-renders the full frame (current state pretty-printed and diff-friendly, then keyboard shortcuts at the bottom). Runnable in one command via the project's task runner.
- **UI branch:** several structurally different variant components (`VariantA`, `VariantB`, `VariantC`, ...) wired through a single switcher on one route, gated by `?variant=`, with a floating bottom bar (left arrow, variant label, right arrow) that updates the URL, responds to `←`/`→` keys, is visually distinct from the page, and is **hidden in production builds**.
- **The run command or URL** handed to the user.
- **The captured answer** — the verdict and the question it answered, recorded durably (commit message, ADR, issue, or `NOTES.md`).
- **A clean repo afterward** — the prototype is deleted or absorbed; no variant components or switcher left lying around.

## Related Agents

- [flutter-lead-agent](../agents/flutter-lead-agent.md)
- [ai-architect-agent](../agents/ai-architect-agent.md)
- [product-manager-agent](../agents/product-manager-agent.md)

## Related Commands

- [full-feature-review](../commands/full-feature-review.md)
- [architecture-review](../commands/architecture-review.md)

## Example Usage

**Logic branch — sanity-checking a state machine:**

> "I'm not sure this order state machine handles a refund that arrives after the order is already cancelled. Prototype it so I can play with it."

The skill states the question, isolates the transitions in a pure state machine module, and builds a TUI that re-renders the full state after each keystroke:

```text
Order state: CANCELLED
  paid:        true
  refunded:    false
  cancelled_at: 2026-06-15T10:02:00Z   (dim)

[p] pay   [c] cancel   [r] refund   [t] tick clock   [q] quit
```

The user presses `r` after `c` and sees whether the model allows (or rejects) a post-cancellation refund — that "wait, that shouldn't be possible" moment is the bug in the idea.

**UI branch — three layouts for an existing page:**

> "Show me a few options for the settings page before I commit."

Plan, stated in one line at the top of the prototype:

> "Three variants of the settings page, switchable via `?variant=`, on the existing `/settings` route."

The route keeps its existing data fetching; only the rendered subtree swaps:

```tsx
// pseudo-code — adapt to the project's framework
const variant = searchParams.get('variant') ?? 'A';
return (
  <>
    {variant === 'A' && <VariantA {...data} />}
    {variant === 'B' && <VariantB {...data} />}
    {variant === 'C' && <VariantC {...data} />}
    <PrototypeSwitcher variants={['A', 'B', 'C']} current={variant} />
  </>
);
```

The user flips through `/settings?variant=A|B|C` with the floating bar or arrow keys, then says "I want the header from B with the sidebar from C" — the actual design they want.

## Best Practices

- **State the question first**, in writing, before any code. A prototype that answers the wrong question is pure waste.
- **Keep the logic module portable** (logic branch): pure, no I/O, no terminal code, no `console.log` for control flow. The TUI imports it; nothing flows the other direction. This is what survives past the prototype's lifetime.
- **Re-render, don't append** (logic branch): clear the screen and redraw the whole frame each tick so the user sees one stable view. The frame should fit on one screen. Use bold for field names/headers, dim for less important context.
- **Prefer sub-shape A** (UI branch): mount variants in an existing page so they butt up against the real header, sidebar, data, and density. An empty route hides design problems a populated one exposes. Only use sub-shape B (a new throwaway route) when the thing genuinely has no existing home.
- **Make variants structurally different** (UI branch): different layout, information hierarchy, and primary affordance. If two drafts come out too similar, redo one with explicit "do not use a card grid" guidance.
- **Make the switcher obviously not part of the design** (UI branch): high-contrast pill, subtle shadow; don't intercept `←`/`→` when an `<input>`, `<textarea>`, or `[contenteditable]` is focused; gate it on `NODE_ENV !== 'production'`.
- **One command to run** — wire it into the existing task runner so the user never types a path.
- **Capture the answer and clean up** — record which variant or decision won and why, then delete the losers / switcher and fold the winner into real code (rewritten to production standards).

## Limitations

- **Throwaway by design.** Prototype code is written without tests, abstractions, or full error handling and is not production-ready; it must be rewritten when folded in.
- **No persistence by default.** State is in-memory and lost on exit unless the question is specifically about persistence (then a clearly-named scratch store).
- **Answers exactly one question.** No generalisation or future-proofing; a second question generally means a second prototype.
- **Branch routing is decisive.** Choosing logic vs UI wrong wastes the whole effort; ambiguity is resolved by the surrounding code with a stated assumption when the user is unreachable.
- **Logic prototypes are terminal-driven** — the TUI shell is optimised for hand-driving from a terminal and is not the artifact worth keeping (the pure module is).
- **UI prototypes are read-only by default** — variants point at stubs rather than real mutations.
- **Requires host-project conventions** — relies on the project's existing runtime, task runner, routing, and styling system; in a project with no obvious runtime (e.g. a docs repo), the logic branch asks rather than inventing one.

## Arabic Explanation

شرح عربي دقيق:

النموذج الأولي (prototype) هو **كود مؤقت يُكتب للإجابة عن سؤال واحد**، ثم يُحذف. نوع السؤال هو الذي يحدد شكل النموذج، لذلك أول خطوة هي اختيار المسار الصحيح — والخطأ في هذا الاختيار يُهدر العمل كله.

هناك مساران:

- **مسار المنطق (LOGIC.md):** تطبيق طرفية (terminal) تفاعلي صغير يُستخدم حين يكون السؤال عن **منطق العمل أو آلة الحالة (state machine) أو شكل البيانات** — أي عندما يريد المستخدم أن يضغط أزرارًا ويراقب تغيّر الحالة. يُعزل المنطق في وحدة نقية ومحمولة (reducer أو state machine أو دوال نقية أو صنف بواجهة واضحة)، ويُبنى حولها غلاف طرفية مؤقت يمسح الشاشة في كل دورة ويُعيد عرض الحالة كاملة، ثم اختصارات لوحة المفاتيح في الأسفل.
- **مسار الواجهة (UI.md):** عدة **بدائل مختلفة جذريًا للواجهة** على مسار (route) واحد، يتم التبديل بينها عبر معامل في الرابط `?variant=` وشريط عائم في أسفل الشاشة. يُستخدم حين يكون السؤال "كيف يجب أن يبدو هذا؟". الافتراضي **ثلاثة بدائل** بحد أقصى خمسة، ويجب أن تختلف **في البنية** (التخطيط والتسلسل والوظيفة الأساسية) لا في اللون فقط. يُفضَّل دمج البدائل داخل صفحة موجودة فعلًا (sub-shape A)، ولا يُنشأ مسار جديد إلا عند الضرورة القصوى.

قواعد مشتركة بين المسارين: الكود مؤقت ومُعلَّم بوضوح، يُشغَّل بأمر واحد عبر أدوات المشروع القائمة، بلا تخزين دائم افتراضيًا (الحالة في الذاكرة)، بلا صقل أو اختبارات أو تجريد زائد، مع إظهار الحالة كاملة بعد كل تغيير، ثم حذف النموذج أو دمج القرار المُتحقَّق منه في الكود الحقيقي عند الانتهاء.

الأهم: **الإجابة هي الشيء الوحيد الذي يستحق الاحتفاظ به**. تُسجَّل الإجابة في مكان دائم (رسالة commit أو ADR أو issue أو ملف `NOTES.md` بجوار النموذج) مع السؤال الذي تجيب عنه قبل حذف النموذج.

## English Explanation

A prototype is throwaway code whose only job is to answer one question, after which it is deleted or absorbed. Because the question determines the artifact, the first move is choosing the branch — and choosing wrong wastes the effort.

The **logic branch** builds a small interactive terminal app for questions about business logic, state transitions, or data shape: the user drives a state model by hand, pressing keys and watching the full state re-render each tick. The actual logic lives behind a small, pure, portable interface (reducer, state machine, pure functions, or a class) so the validated piece can later be lifted into the real codebase while the TUI shell is discarded.

The **UI branch** generates several structurally different variations of a screen on a single route, switched via a `?variant=` URL param and a floating bottom bar. It strongly prefers mounting variants inside an existing page (so they're judged against real header, sidebar, data, and density) over a standalone throwaway route. Default to three variants, capped at five, and they must disagree about structure — not just colour. The switcher updates the URL, responds to arrow keys, stays visually distinct, and is hidden in production builds.

Both branches share the same discipline: throwaway and clearly marked, runnable in one command, in-memory by default, unpolished, state always surfaced, and deleted or absorbed when done. The durable output is the answer — captured in a commit message, ADR, issue, or `NOTES.md` alongside the question it resolved — never the prototype code itself, which is rewritten to production standards if its decision is folded back in.

## Source Files Reviewed

- `skills/prototype/SKILL.md`
- `skills/prototype/LOGIC.md`
- `skills/prototype/UI.md`

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Documentation index](../README.md)
