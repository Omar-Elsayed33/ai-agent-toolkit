# Skill: test-guard

## Purpose

`test-guard` is a quality gate for test code. It reviews generated or changed tests against
a set of universal testing rules **before they ship** — that is, before the tests are
presented, committed, or merged. Its reason for existing is stated directly in the source:
coding agents over-generate tests, producing mock-heavy unit tests that assert
implementation details, near-duplicate test bodies that differ by one value, and tests that
re-verify the framework instead of the project's own logic. Each looks productive in a diff
and costs maintenance forever. `test-guard` flags what wastes maintenance effort or hides
real bugs — and ignores cosmetic preferences.

## What This Skill Does

The skill enforces **The Nine Rules** after the first test-writing pass. Each rule and its
intent, as written in the source:

1. **Test behavior, not implementation** — Assert return values and observable side effects
   from the caller's perspective. Never assert that an internal helper (one that is not a
   system boundary) was called with specific arguments.
2. **Every mock must be justified** — Mock only at system boundaries: network/HTTP, LLM
   APIs, databases, filesystem I/O on external files, clock and randomness, third-party
   SDKs. Never mock internal classes or helpers to isolate a "unit". Assert what the caller
   does with a mocked response, not that the mock received specific arguments.
3. **One scenario per test, data-driven for variants** — Merge tests that share identical
   setup and differ only by input/output into one data-driven test
   (`@pytest.mark.parametrize`, PHPUnit `#[DataProvider]`, Jest `test.each`). Keep them
   separate when setup, assertions, mock configuration, or the scenario genuinely differ.
4. **Every test must justify its existence** — Ask "What bug does this catch that no other
   test catches?" Delete tests that only catch typos, verify default values of data
   classes, or test trivial pass-through logic.
5. **Name tests for the scenario** — Use `test_<scenario>_<expected_outcome>`; the name
   should read like a requirement, not echo the function signature.
6. **Production regression tests are sacred** — Tests reproducing a real production bug are
   always justified. Reference the incident (date, issue ID, or short description) and never
   delete them. They are exempt from Rule 4.
7. **No tests for framework guarantees** — Don't test that the validation library
   validates, the ORM commits, or the router returns 404. Test *your* logic on top of the
   framework.
8. **State and value objects are real, never mocked** — Never mock a data model, DTO,
   entity, or state object; construct a real instance. If constructing it is painful, that
   is design feedback (add a builder/factory), not a reason to mock.
9. **Infrastructure under test gets real infrastructure** — When database queries, schema
   behavior, or persistence logic *is the subject*, run against a real test database with
   real migrations via fixtures. Mocking the database is fine only when persistence is a
   side effect of the behavior under test.

### Severity guide

The source classifies violations so you know what blocks and what merely notes:

- **Must fix — Rules 1, 2, 8.** These hide real bugs or make tests brittle.
- **Should fix — Rules 3, 4, 5, 7.** These cause bloat and maintenance drag.
- **Sacred — Rule 6.** Never delete a production regression test; always allow it.
- **Worth noting — Rule 9.** Test architecture; flag it, but don't block small changes on
  it.

Before applying the rules, the skill adapts to the project: it checks project agent
instructions (`CLAUDE.md`, `AGENTS.md`) and testing docs (project-specific rules win on
conflict), identifies the test stack and reads the matching reference, and maps the
project's system boundaries from existing fixtures and helpers.

## When To Use

- A coding agent has just written new test functions or test files, in any language.
- You are editing existing tests.
- You are reviewing a diff that contains test changes.
- The user asks you to write, add, or review tests (for example "write tests for X", "add
  tests", "test this", "review these tests", or a PR diff containing tests).
- It can also guide test writing when explicitly invoked **before** the work — in that case
  apply the rules as you write rather than writing violations and flagging them after.

Per the skill description, it applies to pytest (`test_*.py`, `*_test.py`), PHPUnit/Pest
(`*Test.php`), Jest/Vitest (`*.test.ts`, `*.spec.js`), Go (`*_test.go`), and files under
`tests/`, `__tests__/`, or `spec/`.

## When Not To Use

The source is explicit about what this skill does **not** do:

- It does **not run tests** — use the project's test runner for that.
- It does **not enforce code style** — that is the linter's job.
- It does **not decide *what* to test** — only *how* to test it.
- It does **not flag pre-existing violations** in files you are not touching, unless you are
  asked to audit.

## Inputs

- The test code under review: a diff, a new test file, or the section being modified.
- The project's own agent instructions and testing docs (`CLAUDE.md`, `AGENTS.md`), which
  take precedence on conflict.
- The detected test stack, which selects the matching reference file (pytest, phpunit,
  jest, or the LLM-application supplement).
- Knowledge of the project's system boundaries (network, databases, filesystem, clock and
  randomness, third-party SDKs, LLM APIs), inferred from existing fixtures and helpers.

## Outputs

A concise list of rule violations, grouped by file. Files with no violations are not
mentioned. Each violation uses the source's reporting format:

```
**Rule N violation** in `tests/path/file.ext::<test_name>`
- What: <one sentence describing the violation>
- Fix: <one sentence describing what to do instead>
```

When the skill is invoked before test writing, the output is the test code itself, written
to comply with the Nine Rules from the start.

## Related Agents

- [qa-lead-agent](../agents/qa-lead-agent.md) — the primary partner: the QA Lead owns
  test/regression planning and the release verdict, and applies `test-guard` to enforce
  test-code quality as part of that work.
- [code-reviewer-agent](../agents/code-reviewer-agent.md) — the general code-review
  counterpart; `test-guard` is the dedicated test-quality reviewer alongside it.
- [flutter-lead-agent](../agents/flutter-lead-agent.md) — pairs with this skill when
  reviewing Dart/Flutter test changes alongside Flutter feature work.

## Related Commands

- [full-feature-review](../commands/full-feature-review.md)
- [flutter-feature-review](../commands/flutter-feature-review.md)
- [release-readiness](../commands/release-readiness.md)

## Example Usage

After an agent writes tests, ask for a review against the Nine Rules:

- **Claude Code:** `Use the test-guard skill to review the tests in this diff before I commit.`
- **Codex:** `Apply test-guard: check the new tests against the Nine Rules and report violations by file.`
- **Cursor:** `@test-guard review tests/ for the changes I just made and flag must-fix violations.`

To guide writing rather than review after the fact:

- `Invoke test-guard before writing tests for the order service, then write tests that comply with the rules.`

## Best Practices

- Run the skill **reactively**, after the first test-writing pass and before presenting,
  committing, or merging.
- Be a sharp reviewer, not a pedantic one: flag what wastes maintenance effort or hides
  real bugs; ignore cosmetic preferences.
- For every test, ask: "What specific bug does this catch that no other test in this suite
  catches?" If you can't answer clearly, don't write it.
- Read the matching reference for concrete patterns before reviewing; add
  [references/llm-app-testing.md](../../skills/test-guard/references/llm-app-testing.md) when
  the project calls LLM APIs, uses agent frameworks, or wires up observability/telemetry.
- Let project-specific testing rules override this skill where they conflict.
- Treat painful object construction as design feedback (Rule 8) — add a builder or factory,
  don't mock state.

## Limitations

- Reviews test quality only; it does not execute tests, lint code, or choose test coverage.
- Does not audit files outside the change set unless explicitly asked.
- Rule application depends on correctly identifying the test stack and system boundaries;
  ambiguous boundaries require judgment from the existing fixtures.
- The LLM-application rules apply only when the project actually uses LLM APIs, agent
  frameworks, or telemetry.

## Arabic Explanation (شرح عربي دقيق)

`test-guard` هو بوابة جودة لمراجعة كود الاختبارات الذي يُولَّد أو يُعدَّل، **قبل اعتماده** —
أي قبل عرضه أو الالتزام به (commit) أو دمجه (merge). سبب وجوده أن وكلاء توليد الأكواد يُفرطون
في إنشاء الاختبارات، فينتجون اختبارات تعتمد على mocks كثيرة وتفحص تفاصيل التنفيذ، أو اختبارات
شبه مكررة تختلف بقيمة واحدة، أو اختبارات تعيد التحقق من إطار العمل بدل منطق المشروع نفسه.

تُطبَّق "القواعد التسع":
1. اختبر السلوك لا التنفيذ.
2. كل mock يجب أن يكون مبرَّرًا (فقط عند حدود النظام: الشبكة، قواعد البيانات، الملفات، LLM،
   الوقت والعشوائية، حِزم الطرف الثالث).
3. سيناريو واحد لكل اختبار، واستخدم اختبارات مدفوعة بالبيانات للمتغيرات.
4. كل اختبار يجب أن يبرّر وجوده.
5. سمِّ الاختبار حسب السيناريو والنتيجة المتوقعة.
6. اختبارات تكرار أخطاء الإنتاج **مقدّسة** ولا تُحذف أبدًا.
7. لا تختبر ضمانات إطار العمل.
8. كائنات الحالة والقيمة حقيقية ولا تُزيَّف أبدًا (mock).
9. البنية التحتية محل الاختبار تستخدم بنية تحتية حقيقية.

**دليل الخطورة:** القواعد 1 و2 و8 يجب إصلاحها (تخفي أخطاء حقيقية أو تجعل الاختبارات هشّة)؛
القواعد 3 و4 و5 و7 يُفضَّل إصلاحها (تسبّب تضخمًا وعبء صيانة)؛ القاعدة 6 مقدّسة لا تُحذف؛
القاعدة 9 جديرة بالملاحظة دون تعطيل التغييرات الصغيرة. هذه المهارة لا تُشغِّل الاختبارات، ولا
تفرض نمط الكود، ولا تقرر **ماذا** تختبر — بل **كيف** تختبر.

## English Explanation

`test-guard` is the test-quality gate that runs after an agent writes or changes tests and
before those tests are shown, committed, or merged. It enforces nine universal rules whose
shared goal is to stop AI-generated test bloat: tests that assert implementation details,
duplicate each other, or re-verify the framework. The reviewer flags only what hides real
bugs or adds maintenance cost. Severity is tiered — Rules 1, 2, and 8 are must-fix; Rules 3,
4, 5, and 7 are should-fix; Rule 6 (production regression tests) is sacred and never
deleted; Rule 9 is worth noting without blocking small changes. The skill adapts to the
project first (project testing rules win), reads the matching stack reference, and reports
violations concisely, grouped by file. It does not run tests, lint code, decide what to
test, or audit untouched files unless asked.

## Source Files Reviewed

- [skills/test-guard/SKILL.md](../../skills/test-guard/SKILL.md)
- [skills/test-guard/references/pytest.md](../../skills/test-guard/references/pytest.md)
- [skills/test-guard/references/phpunit.md](../../skills/test-guard/references/phpunit.md)
- [skills/test-guard/references/jest.md](../../skills/test-guard/references/jest.md)
- [skills/test-guard/references/llm-app-testing.md](../../skills/test-guard/references/llm-app-testing.md)

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Documentation index](../README.md)
