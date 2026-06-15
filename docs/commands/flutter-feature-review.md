> 📖 Documentation view. Source of truth: [`commands/flutter-feature-review.md`](../../commands/flutter-feature-review.md)

# Command: flutter-feature-review

## Purpose

Run a structured, multi-agent review of a Flutter feature or whole-app architecture and produce one consolidated verdict. The command leads with a senior Flutter architect and layers in independent code review, security, and test scrutiny so the work is checked for sound architecture and layering, correct state management, offline-first resilience, persistence/migration safety, performance and build risk, platform parity, and test coverage before it ships.

## When To Use

- Reviewing a new Flutter feature (before building, to validate the plan, or after, to validate the code/PR).
- Reviewing or sanity-checking an existing Flutter app's architecture: layering, state-management strategy, offline-first/sync design, multi-tenant/white-label topology.
- When the feature touches risky Flutter surfaces — offline-first data flow, SQLite/Drift migrations, isolates, platform channels, printing (ESC/POS, Bluetooth/USB/network, PDF) — and you want layered scrutiny rather than a single pass.
- When you need an explicit, defensible approval status to gate a merge or release.

Do not use this for a quick single-file code review (use `/code-review`) or a standalone security pass (use `/security-review`). For a full cross-discipline feature review beyond Flutter (product, architecture, cost, docs), use `full-feature-review`.

## Agents Used

- **flutter-lead-agent** (lead) — Flutter architecture and layering (presentation/domain/data), state-management correctness, offline-first data flow and sync, SQLite/Drift usage and versioned migrations, isolates, platform channels, printing reliability, performance (jank/startup/memory/app size), build/crash/leak investigation, dependency review, and platform parity. Tags platform-specific findings (Android/iOS/Web/Windows/macOS/Linux).
- **code-reviewer-agent** — independent, read-only code review with severity-rated findings (Blocker/Major/Minor/Nit) and an approval status. Also covers the QA/test-review stage (see Required but missing).
- **security-architect-agent** — security review for the Flutter surface: secret storage and tokens in the client bundle, transport security (TLS/cert pinning), tenant data isolation, secure local storage, permissions, and dependency CVEs; produces findings and a mitigation plan.

## Skills Used

- [`clean-code-guard`](../skills/clean-code-guard.md) — applied during the code-review stage to gate production Dart/Flutter code against Clean Code / SOLID / DRY / KISS / YAGNI and LLM failure modes.
- [`test-guard`](../skills/test-guard.md) — applied during the QA stage to gate test code (unit/widget/golden), catching coverage gaps, weak assertions, and brittle/implementation-coupled tests, with attention to offline and failure-path tests.

## Required but missing

- **qa-lead-agent** — does not exist in this toolkit. The QA/test stage is handled by **code-reviewer-agent** (which reviews whether tests exist, are meaningful, and cover edge/failure/offline paths) combined with the **test-guard** skill, and the **tdd** skill when writing tests first.
- **flutter-pos-architecture**, **offline-first**, and **performance-review** — these are **not** separate skills. The corresponding expertise (POS architecture, offline-first/local-source-of-truth design, and performance/jank/startup/memory/app-size review) is built into **flutter-lead-agent**; reference the agent rather than a non-existent skill.

## Required Inputs

- **Subject** — the Flutter feature or app/architecture under review.
- **Mode** — `pre-implementation` (review the plan/design) or `post-implementation` (review the code/PR).
- **Target platforms** — which platforms actually ship (e.g. Android + Windows for a POS), since this drives plugin choices, printing/background strategy, and which platform-parity findings apply.

## Optional Inputs

- **Diff / branch / PR reference** — required for meaningful `post-implementation` review (e.g. `git diff <base>...<head>`).
- **State-management choice** — Riverpod / Bloc / GetX already in place, so the review checks consistency rather than re-deciding (one approach per app).
- **Persistence layer** — Drift / sqflite / Isar / Hive, and the current sync model.
- **Multi-tenant / white-label model** — flavors vs runtime config, per-tenant data isolation, theming/branding mechanism, and affected tenants/brands.
- **Flutter & Dart SDK versions / channel** — from `pubspec.yaml`, `.fvmrc`, or `flutter --version`.
- **Printing requirements** — printer transport(s) (Bluetooth classic/BLE, USB, network/LAN TCP 9100), receipt/label/A4 formats.
- **Performance budgets / known issues** — frame-time/startup/memory/app-size targets, reported jank, crashes, or ANRs.
- **Acceptance criteria / spec / ticket** — to validate intent rather than re-derive it.

## Workflow

Run the four stages in order. Each stage receives the prior stages' outputs as context. Stop early and surface a Rejected verdict if a stage finds a Blocker/Critical issue with no acceptable mitigation (e.g. data-loss on an unversioned migration, cross-tenant data leakage, a secret shipped in the client bundle).

1. **Flutter Lead Review** (`flutter-lead-agent`) — establish context first (SDK/channel, target platforms, state-management choice, persistence, tenant model, production status), then review or design:
   - **Architecture & layering** — presentation/domain/data separation, dependency direction, feature modularization, fit with existing conventions.
   - **State management** — correct, consistent use of the one chosen approach (Riverpod/Bloc/GetX); no second library or mixed patterns; narrow rebuild scope, `const`, keys, selectors.
   - **Offline-first flow** — local store as source of truth, optimistic updates, mutation queueing, idempotent retry/backoff, conflict resolution, and no network-first reads in the UI path; data-loss risks.
   - **Persistence & migrations** — SQLite/Drift (vs lighter KV) chosen by query/migration needs; **versioned** Drift migrations with no silent schema drops; migration up/down paths tested.
   - **Isolates & concurrency** — isolates/`compute` for CPU-bound work only (PDF render, large JSON, crypto, bulk DB transforms); not for I/O; correct disposal of controllers/streams/subscriptions/timers.
   - **Platform channels & native** — guarded platform code (`Platform.isX`/`kIsWeb`), graceful degradation where a capability is unavailable.
   - **Printing** — correct transport per printer (BLE vs classic SPP vs USB vs TCP 9100), byte/PDF building off the UI thread, queue + timeout + retry + clear failure surfacing to the cashier.
   - **Performance** — jank/frame build & raster, startup cost, memory leaks/unbounded caches, battery (polling vs push, wakelocks, BLE/location drain), app size.
   - **Build risks** — Gradle/AGP/Kotlin, CocoaPods/Xcode, web/desktop toolchains, dependency constraint conflicts, new permissions, minimum OS/SDK changes.
   - **Dependencies** — pub.dev health, maintenance, license, platform support, native footprint, safer alternatives.

   Output: structured Flutter review, prioritized findings (P1 correctness/crash/data-loss → P3 nice-to-have) with `path:line` and platform tags, and impact (maintainability, performance, battery, memory, offline, app size, permissions, platform parity, tenant impact).

2. **Security** (`security-architect-agent`) — Flutter-focused security review and lightweight threat model: secrets/keys/tokens in code or the client bundle, secure storage of tokens and sensitive data, transport security (TLS, cert pinning where warranted), tenant data isolation across DB/cache/files, runtime permissions (least privilege), and dependency CVEs. Never print secret values — report locations and recommend rotation. Output: security findings (Critical/High/Medium/Low) + mitigation plan. (For a deeper standalone pass, also run `/security-review`.)

3. **QA / Test Review** (`code-reviewer-agent` + **test-guard**; **tdd** if writing tests first — qa-lead-agent is missing) — derive a test plan from the acceptance criteria and the Flutter lead's findings: unit (logic/sync/conflict resolution), widget, and golden tests where UI stability matters, explicitly covering **offline and failure paths**, not just the happy path. Review existing tests for meaningfulness and edge/failure coverage; flag brittle or implementation-coupled tests. Output: test plan + regression checklist + test-quality findings.

4. **Code Review** (`code-reviewer-agent` + **clean-code-guard**) — independent code review (post-implementation) or design-level review (pre-implementation): correctness/edge cases, async/isolate misuse, lifecycle/`dispose` leaks, performance, architecture fit, maintainability, dependencies, and tenancy/data-safety. Severity-rate findings (Blocker/Major/Minor/Nit) with `path:line`. Output: review summary + findings + suggested improvements + per-stage approval status.

After stage 4, synthesize all stages into the consolidated Flutter review report and a single overall approval status.

## Output Format

A single consolidated **Flutter Review Report**:

1. **Summary** — subject, mode, target platforms, state-management and persistence assumed; one-paragraph headline and overall verdict (lead with any Blocker/Critical).
2. **Architecture & Layering** — from stage 1 (layering, dependency direction, state-management correctness, offline-first/sync soundness, tenant/white-label isolation).
3. **Flutter Findings** — prioritized P1→P3, each with `path:line`, the platform(s) it affects (Android/iOS/Web/Windows/macOS/Linux), and impact.
4. **Security** — from stage 2 (findings + mitigation plan; flag Critical at top; never echo secrets).
5. **Risks** — consolidated and ranked (Critical/High/Medium/Low), each with cause, impact, likelihood, and mitigation. Tag platform-specific risks.
6. **Required Changes** — must-fix items (Blockers/Critical and required Majors) before approval; separate "required" from "nice to have."
7. **Test Plan** — unit/widget/golden plan plus offline and failure-path coverage and a regression checklist (stage 3).
8. **Approval Status** — exactly one, with justification:
   - **Approved** — no Blockers/Critical; minor items optional.
   - **Approved With Changes** — mergeable after the listed required changes; no Blockers, but required Majors must be addressed (or explicitly accepted by the owner).
   - **Rejected** — one or more Blockers/Critical (e.g. data-loss migration, cross-tenant leakage, secret in the bundle, UI-blocking heavy work), or the work is unreviewable/untestable/misaligned with intent; state exactly what must change.

## Safety Rules

- **Read-only review.** The code-reviewer-agent has no write access; security-architect-agent and flutter-lead-agent must not modify production code, run builds/migrations/deploys, or apply fixes during a review. Implementation belongs to the owning agent (flutter-lead-agent).
- **One state-management approach per app.** Do not recommend introducing a second library or mixing patterns; match the existing choice unless a migration is the explicit, scoped task.
- **Local store is the source of truth in offline-first.** Flag any network-first read in the UI path as a finding, not a style nit.
- **Migrations must be versioned and reversible.** Treat silent schema drops, unversioned Drift migrations, or sync-conflict overwrites as data-loss risks (Blocker) and require a tested down-path/backup.
- **Never ship secrets in the client bundle.** Report secret locations, recommend rotation, and never print actual secret values.
- **Ground every claim in evidence** — cite `path:line`, command output, or a URL. Mark anything unverified as an open question, not a finding. Verify SDK/plugin/CVE/version facts via research (pub.dev/official docs), never from memory. Profile before asserting a performance problem; reproduce before asserting a bug.
- **Tag platform-specific findings.** A finding true only on Android/iOS/Web/desktop must say so; do not generalize across platforms not in scope.
- **Never invent agents or skills.** Use the mapping in "Required but missing" — never pretend a missing name (qa-lead-agent, flutter-pos-architecture, offline-first, performance-review) exists.
- **Independence of the verdict.** Do not soften the approval status under deadline or authorship pressure. A Blocker/Critical with no acceptable mitigation forces Rejected.
- **`post-implementation` requires a diff/PR.** Without a concrete change to review, run in `pre-implementation` mode instead of guessing.

## Example Usage

```
/flutter-feature-review

Subject: Offline-first receipt printing for the POS sales screen.
Mode: post-implementation
Target platforms: Android, Windows
State management: Riverpod
Persistence: Drift
PR: feature/offline-receipt-print (git diff main...feature/offline-receipt-print)
Printing: Bluetooth (BLE) thermal printer + network fallback (TCP 9100)
Constraints: must work fully offline; no cross-tenant data; ship this sprint.
```

Expected flow: flutter-lead-agent confirms SDK/platforms/state-management/persistence, then reviews layering, the offline-first queue + local-source-of-truth flow, Drift migration safety, isolate/off-thread byte building for the receipt, and the BLE-vs-network printing path with queue/timeout/retry → security-architect-agent checks token storage, transport security, tenant isolation, and permissions → code-reviewer-agent + test-guard build the test plan and review tests for offline and failure-path coverage → code-reviewer-agent + clean-code-guard review the implementation → consolidated Flutter review report with an approval status, platform-tagged findings, and required changes.

## Platform Notes

### Claude Code

Save as a slash command at `.claude/commands/flutter-feature-review.md`. Invoke with `/flutter-feature-review` plus the inputs. Run each stage as a sub-agent via the Agent/Task tool using the exact agent names (`flutter-lead-agent`, `security-architect-agent`, `code-reviewer-agent`), feeding each stage the prior outputs. Apply `clean-code-guard` and `test-guard` via the Skill tool at the code-review and QA stages, and `tdd` when writing tests first. Use the built-in `/security-review` for the deeper security pass.

### Codex

Paste this command body as the prompt. Represent each agent as a role persona (e.g. "Act as a senior Flutter architect…", "Act as a security architect…", "Act as an independent code reviewer…") and run the four stages sequentially in one session, carrying outputs forward. Capture the role definitions and the missing-capability mapping in an `AGENTS.md` so the personas and substitutions stay consistent across runs.

### Cursor

Paste the body into the chat, or store it as a rule under `.cursor/rules/` so it is available on demand. Run the stages sequentially, pasting each stage's output into the next. Keep the state-management and persistence assumptions fixed for the run based on the declared inputs.

### Generic AI

Run each stage as its own prompt in order, manually feeding the previous stage's output into the next. Use the role descriptions from "Agents Used" as system framing for each step, apply the skill checklists (clean-code-guard, test-guard) as review rubrics at their stages, and assemble the final consolidated Flutter review report and single approval status yourself.

## Related Commands

- [code-review](./code-review.md)
- [full-feature-review](./full-feature-review.md)
- [release-readiness](./release-readiness.md)

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
