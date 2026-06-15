# Skill: tdd

> Test-driven development with a strict red-green-refactor loop. Source: [`skills/tdd/`](../../skills/tdd/)

[← Skills reference](../SKILLS.md) · [Documentation index](../README.md)

## Purpose

Drive feature work and bug fixes test-first, so that tests verify **behavior through
public interfaces** rather than implementation details. The core principle from the
source: code can change entirely; tests shouldn't. A good test reads like a
specification ("user can checkout with valid cart") and survives refactors because it
does not care about internal structure.

## What This Skill Does

`tdd` runs a disciplined **red-green-refactor** loop and enforces that tests describe
*what* the system does, not *how* it does it.

**Behavior over implementation.** Good tests are integration-style: they exercise real
code paths through public APIs. Bad tests are coupled to internals — they mock internal
collaborators, test private methods, assert on call counts/order, or verify through
external means (for example, querying the database directly instead of using the
interface). The warning sign is a test that breaks on refactor when behavior hasn't
changed. See [tests.md](../../skills/tdd/tests.md) and
[mocking.md](../../skills/tdd/mocking.md).

**The anti-pattern: horizontal slices.** Do **not** write all tests first, then all
implementation. Treating RED as "write all tests" and GREEN as "write all code" produces
crap tests: written in bulk they test *imagined* behavior, end up asserting the *shape*
of things (data structures, signatures) instead of user-facing behavior, become
insensitive to real changes, and commit you to a test structure before you understand
the implementation.

**The correct approach: vertical tracer-bullet slices.** One test → one implementation →
repeat. Each test responds to what you learned from the previous cycle, so you know
exactly which behavior matters and how to verify it.

```text
WRONG (horizontal):
  RED:   test1, test2, test3, test4, test5
  GREEN: impl1, impl2, impl3, impl4, impl5

RIGHT (vertical):
  RED→GREEN: test1→impl1
  RED→GREEN: test2→impl2
  RED→GREEN: test3→impl3
  ...
```

### Workflow

1. **Planning.** Use the project's domain glossary so test names and interface
   vocabulary match the project's language, and respect ADRs in the area you're
   touching. Before writing code: confirm the needed interface changes with the user,
   confirm and prioritize which behaviors to test, identify
   [deep modules](../../skills/tdd/deep-modules.md) (small interface, deep
   implementation), design interfaces for
   [testability](../../skills/tdd/interface-design.md), list behaviors (not
   implementation steps), and get user approval. You can't test everything — confirm
   which behaviors matter most and focus on critical paths and complex logic.
2. **Tracer bullet.** Write ONE test confirming ONE thing (RED → test fails), then
   minimal code to pass (GREEN → test passes). This proves the path works end-to-end.
3. **Incremental loop.** For each remaining behavior: write the next test (RED → fails),
   then minimal code to pass (GREEN → passes). One test at a time; only enough code to
   pass the current test; don't anticipate future tests; keep tests on observable
   behavior.
4. **Refactor.** Only after all tests pass, look for
   [refactor candidates](../../skills/tdd/refactoring.md): extract duplication, deepen
   modules (move complexity behind simple interfaces), apply SOLID where natural,
   consider what new code reveals about existing code, and run tests after each refactor
   step.

**Never refactor while RED.** Get to GREEN first.

## When To Use

- Building a feature or fixing a bug **test-first**.
- The user mentions "red-green-refactor", asks for integration tests, or asks for
  test-first development.
- Designing a new public interface where you want testability and deep modules baked in
  from the start.

## When Not To Use

- The horizontal "write all tests, then all code" workflow — this skill explicitly
  forbids it.
- Reviewing already-written **production** code for quality — use
  [clean-code-guard](clean-code-guard.md).
- Pure architecture discussion, prose, or configuration with no behavior to verify.
- Cases where the user has not confirmed which behaviors matter — plan first.

## Inputs

- The feature or bug to implement, and the **public interface** changes it requires.
- A prioritized list of **behaviors to test** (confirmed with the user), expressed in
  the project's domain vocabulary.
- Relevant project context: domain glossary, ADRs for the area being touched, and the
  existing public API/test suite.

## Outputs

- Tests written one at a time, each describing observable behavior through the public
  interface and worded to survive internal refactors.
- Minimal implementation that makes the current test pass — no speculative features.
- A green test suite, followed by refactors applied only while green (duplication
  removed, modules deepened, SOLID applied where natural), with tests re-run after each
  step.

## Related Agents

- [code-reviewer-agent](../agents/code-reviewer-agent.md) — reviews the resulting tests
  and production code for quality and behavior-vs-implementation coupling.
- [flutter-lead-agent](../agents/flutter-lead-agent.md) — applies the loop to Flutter
  feature work.
- It pairs with **any implementation agent**: the agent writes the code while this skill
  governs the test-first discipline (one test → one implementation, never refactor while
  RED).

## Related Commands

- [full-feature-review](../commands/full-feature-review.md) — the broader feature gate
  where test-first work is reviewed.
- [flutter-feature-review](../commands/flutter-feature-review.md) — the Flutter-specific
  feature review.

## Example Usage

```text
# Plan first
I want to build the checkout flow test-first. Use the tdd skill: confirm the public
interface, list the behaviors to test, and get my approval before writing code.

# Tracer bullet then incremental loop
Use the tdd skill. Write one failing test for "user can checkout with valid cart", make
it pass with minimal code, then continue one behavior at a time.

# Refactor only when green
All tests pass — now use the tdd skill's refactor step to extract duplication and deepen
modules, running the tests after each change.
```

### In each tool

- **Claude Code:** install the skill under `~/.claude/skills/` or `.claude/skills/`; it
  triggers on TDD / red-green-refactor / integration-test / test-first requests, or
  invoke `/tdd` explicitly.
- **Codex:** point at `skills/tdd/SKILL.md` via `AGENTS.md` (or paste the
  red-green-refactor workflow), then ask Codex to drive one test → one implementation.
- **Cursor:** add the skill as a `.cursor/rules/` rule (or paste the workflow into
  chat), then `@`-reference the file under test and step through the loop.

## Best Practices

- Verify behavior through the **public interface**; never assert on private methods,
  internal collaborators, or by querying state out-of-band.
- Mock at **system boundaries only** (external APIs, databases — prefer a test DB,
  time/randomness, sometimes the file system); never mock your own classes or anything
  you control. See [mocking.md](../../skills/tdd/mocking.md).
- Design for testability: accept dependencies, don't create them (dependency injection);
  return results rather than producing side effects; keep the surface area small. See
  [interface-design.md](../../skills/tdd/interface-design.md).
- Prefer SDK-style interfaces (one function per external operation) over a single generic
  fetcher, so each mock returns one shape with no conditional logic in test setup.
- Favor [deep modules](../../skills/tdd/deep-modules.md): small interface, deep
  implementation; avoid shallow modules.
- Per-cycle check: the test describes behavior (not implementation), uses the public
  interface only, would survive an internal refactor, the code is minimal for this test,
  and no speculative features were added.

## Limitations

- It is a portable instruction/workflow skill — it does **not** run a test runner, build
  tooling, or coverage tools for you.
- It does not decide *which* behaviors are critical — you must confirm and prioritize
  with the user ("you can't test everything").
- It governs test-first discipline, not production-code quality review (that is
  [clean-code-guard](clean-code-guard.md)) and not framework-specific test mechanics.
- Mocking guidance is about *where* to mock (boundaries), not a substitute for a project
  test strategy.

## Arabic Explanation

`tdd` مهارة للتطوير المقاد بالاختبارات وفق حلقة صارمة **أحمر-أخضر-إعادة هيكلة**
(red-green-refactor). المبدأ الأساسي: يجب أن تتحقق الاختبارات من **السلوك عبر الواجهات
العامة** لا من تفاصيل التنفيذ؛ فقد يتغيّر الكود بالكامل بينما تبقى الاختبارات صالحة.
الاختبار الجيد تكاملي (integration-style) يصف *ماذا* يفعل النظام لا *كيف* يفعله، وينجو من
إعادة الهيكلة؛ أما الاختبار السيّئ فيكون مرتبطًا بالتفاصيل الداخلية (تقليد المتعاونين
الداخليين، اختبار الدوال الخاصة، التحقّق من عدد الاستدعاءات، أو الفحص عبر وسائل خارجية).

النمط الخاطئ هو **الشرائح الأفقية**: كتابة كل الاختبارات أولًا ثم كل الكود — وهذا ينتج
اختبارات رديئة تختبر سلوكًا متخيَّلًا وتفقد حساسيتها للتغييرات الحقيقية. النمط الصحيح هو
**الشرائح الرأسية عبر رصاصات التتبّع (tracer bullets)**: اختبار واحد ← تنفيذ واحد ←
وتُكرَّر الحلقة. سير العمل: التخطيط (تأكيد الواجهة والسلوكيات مع المستخدم واحترام قاموس
النطاق وقرارات المعمارية) ← الرصاصة التتبّعية (اختبار واحد ينجح من طرف إلى طرف) ← الحلقة
التدريجية (اختبار تلو الآخر بأقل كود) ← إعادة الهيكلة (إزالة التكرار وتعميق الوحدات وتطبيق
SOLID). القاعدة الحاسمة: **لا تُعِد الهيكلة وأنت في الحالة الحمراء** — اوصل إلى الأخضر
أولًا. القنع (mocking) عند حدود النظام فقط، والتصميم لقابلية الاختبار عبر حقن الاعتماديات
وإرجاع النتائج بدل الآثار الجانبية والوحدات العميقة ذات الواجهة الصغيرة.

## English Explanation

`tdd` is the toolkit's test-first discipline. It drives feature and bug work through a
strict red-green-refactor loop whose central rule is that tests verify behavior through
public interfaces, so they survive refactors. It bans the horizontal anti-pattern
(all tests, then all code), which yields tests of imagined behavior and the *shape* of
things, in favor of vertical tracer-bullet slices: one test → one implementation,
repeated, with each cycle informed by the last. The workflow is plan (confirm the
interface and prioritized behaviors with the user, design for deep modules and
testability) → tracer bullet (one end-to-end test) → incremental loop (one focused test
and the minimal code to pass it) → refactor (extract duplication, deepen modules, apply
SOLID — only when green, running tests after each step). You never refactor while RED.
Mock only at system boundaries, inject dependencies, and prefer returning results over
side effects.

## Source Files Reviewed

- [`skills/tdd/SKILL.md`](../../skills/tdd/SKILL.md)
- [`skills/tdd/tests.md`](../../skills/tdd/tests.md) — good vs bad test examples
- [`skills/tdd/mocking.md`](../../skills/tdd/mocking.md) — when/where to mock
- [`skills/tdd/deep-modules.md`](../../skills/tdd/deep-modules.md) — deep vs shallow
  modules
- [`skills/tdd/interface-design.md`](../../skills/tdd/interface-design.md) — interface
  design for testability
- [`skills/tdd/refactoring.md`](../../skills/tdd/refactoring.md) — refactor candidates

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Documentation index](../README.md)
