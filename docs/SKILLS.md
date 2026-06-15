# Skills

[← Documentation index](README.md) · [Agents](AGENTS.md) · [Commands](COMMANDS.md) · [Plugins](PLUGINS.md)

**Skills** are focused, reusable capabilities that the toolkit's [agents](AGENTS.md)
and [commands](COMMANDS.md) lean on. Unlike agents (role personas that own a
domain) and commands (orchestration templates), a skill is a single sharp
capability — usually a review guard or a workflow procedure.

This toolkit **bundles** the engineering skills below under [`skills/`](../skills/)
so they install alongside the agents. Each is portable Markdown (most are Claude
Code skills); the installer copies the whole skill folder. Every skill has a full
documentation page under [`docs/skills/`](skills/).

> 🇸🇦 العربية: كل صفحة مهارة تحتوي على قسم «Arabic Explanation». ملخص عربي في
> نهاية هذه الصفحة.

## Bundled skills

| Skill | Purpose | Related agents | Related commands | Docs |
| ----- | ------- | -------------- | ---------------- | ---- |
| **clean-code-guard** ⭐ | Review changed **production code** (Clean Code / SOLID / DRY / KISS / YAGNI + LLM failure modes) | [code-reviewer-agent](agents/code-reviewer-agent.md) + all dev agents | [code-review](commands/code-review.md), [full-feature-review](commands/full-feature-review.md), [odoo-module-review](commands/odoo-module-review.md), [flutter-feature-review](commands/flutter-feature-review.md), [release-readiness](commands/release-readiness.md) | [skills/clean-code-guard.md](skills/clean-code-guard.md) |
| **test-guard** | Review changed **test code**; prevent AI test bloat (9 rules) | [qa-lead-agent](agents/qa-lead-agent.md), [code-reviewer-agent](agents/code-reviewer-agent.md), [flutter-lead-agent](agents/flutter-lead-agent.md) | [full-feature-review](commands/full-feature-review.md), [flutter-feature-review](commands/flutter-feature-review.md), [release-readiness](commands/release-readiness.md) | [skills/test-guard.md](skills/test-guard.md) |
| **docs-guard** | Review changed **documentation** for accuracy and docs-vs-code drift (10 rules) | [technical-writer-agent](agents/technical-writer-agent.md) | [documentation-generation](commands/documentation-generation.md), [project-html-report](commands/project-html-report.md), [full-feature-review](commands/full-feature-review.md) | [skills/docs-guard.md](skills/docs-guard.md) |
| **tdd** | Test-driven development — red-green-refactor, vertical tracer-bullet slices | [qa-lead-agent](agents/qa-lead-agent.md), [code-reviewer-agent](agents/code-reviewer-agent.md), [flutter-lead-agent](agents/flutter-lead-agent.md) | [full-feature-review](commands/full-feature-review.md), [flutter-feature-review](commands/flutter-feature-review.md) | [skills/tdd.md](skills/tdd.md) |
| **triage** | Move issues through a state machine of triage roles | [product-manager-agent](agents/product-manager-agent.md) | pairs with `to-prd`, `to-issues` | [skills/triage.md](skills/triage.md) |
| **to-prd** | Synthesize conversation/codebase context into a PRD on the issue tracker | [product-manager-agent](agents/product-manager-agent.md) | [full-feature-review](commands/full-feature-review.md) | [skills/to-prd.md](skills/to-prd.md) |
| **to-issues** | Break a plan/PRD into independently-grabbable vertical-slice issues | [product-manager-agent](agents/product-manager-agent.md), [cto-agent](agents/cto-agent.md) | [full-feature-review](commands/full-feature-review.md) | [skills/to-issues.md](skills/to-issues.md) |
| **prototype** | Build a throwaway prototype (terminal logic app or UI variations) to flesh out a design | [flutter-lead-agent](agents/flutter-lead-agent.md), [ai-architect-agent](agents/ai-architect-agent.md), [product-manager-agent](agents/product-manager-agent.md) | [full-feature-review](commands/full-feature-review.md), [architecture-review](commands/architecture-review.md) | [skills/prototype.md](skills/prototype.md) |
| **graphify** | Turn a codebase/folder into a queryable knowledge graph (also an [integration](plugins/graphify.md)) | all agents (codebase understanding); [technical-writer-agent](agents/technical-writer-agent.md) | [project-html-report](commands/project-html-report.md), [devops-investigation](commands/devops-investigation.md) | [skills/graphify.md](skills/graphify.md) |

## Built-in host commands the toolkit relies on

These are **not bundled** — they ship with Claude Code — but the commands use them:

| Built-in | What it does |
| -------- | ------------ |
| `/code-review` | Review the current diff for correctness bugs and cleanups |
| `/security-review` | Complete a security review of the pending changes |

## Skills vs Agents vs Commands

| | Skill | Agent | Command |
| --- | --- | --- | --- |
| **Is a** | focused capability / guardrail | role persona that owns a domain | orchestration template |
| **Example** | `clean-code-guard` | `code-reviewer-agent` | `code-review` |
| **Scope** | one job, done well | judgement + decisions in a domain | a multi-step workflow wiring agents + skills together |
| **Lives in** | [`skills/`](../skills/) | [`agents/`](../agents/) | [`commands/`](../commands/) |

A typical flow: a **command** invokes an **agent**, which applies a **skill**.

## Skills not bundled here

The host AI environment may provide additional skills (e.g. Anthropic's `docx`,
`pptx`, `xlsx`, `mcp-builder`, `skill-creator`). They are **outside this toolkit's
engineering scope** and are not bundled or documented here — use them directly from
your host tool. Some bundled skills (`triage`, `to-prd`, `to-issues`) expect an
issue-tracker + label-vocabulary mapping configured by a separate
`setup-matt-pocock-skills` skill, which this toolkit does **not** ship; see those
skills' pages for the honest prerequisite note.

## Per-skill documentation

Full pages (Purpose · What it does · When (not) to use · Inputs · Outputs · Related
agents/commands · Examples · Best practices · Limitations · EN + AR · Source files):

- [clean-code-guard](skills/clean-code-guard.md) ⭐ — detailed
- [test-guard](skills/test-guard.md)
- [docs-guard](skills/docs-guard.md)
- [tdd](skills/tdd.md)
- [triage](skills/triage.md)
- [to-prd](skills/to-prd.md)
- [to-issues](skills/to-issues.md)
- [prototype](skills/prototype.md)
- [graphify](skills/graphify.md)

## ملخّص بالعربية

**المهارات (Skills)** قدرات مركّزة وقابلة لإعادة الاستخدام يعتمد عليها
[الوكلاء](AGENTS.md) و[الأوامر](COMMANDS.md). الفرق: المهارة قدرة واحدة دقيقة،
والوكيل شخصية دور تملك مجالًا، والأمر قالب تنسيق يربط بينهما. تُجمّع هذه الأدوات
تسع مهارات هندسية تحت [`skills/`](../skills/) ويُثبّتها المثبّت كمجلدات كاملة،
وأهمّها **clean-code-guard** لمراجعة كود الإنتاج. مهارات `triage` و`to-prd`
و`to-issues` تتطلّب إعداد تعيين متعقّب القضايا (issue tracker) وهو غير مضمّن في
هذه الأدوات. لكل مهارة صفحة كاملة في [`docs/skills/`](skills/) تحتوي على شرح عربي.

---

[← Documentation index](README.md) · [Agents](AGENTS.md) · [Commands](COMMANDS.md) · [Workflows](WORKFLOWS.md) · [Plugins](PLUGINS.md)
