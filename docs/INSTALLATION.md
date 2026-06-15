# Installation Guide

[← Documentation index](README.md) · [Agents](AGENTS.md) · [Commands](COMMANDS.md) · [Plugins](PLUGINS.md)

This guide covers installing the AI Agent Toolkit (11 agents, 10 commands,
templates) and its optional integrations into **Claude Code, Codex, Cursor, and
generic AI environments**, at **global** or **project** scope.

> 🇸🇦 العربية: انتقل إلى [القسم العربي](#الدليل-بالعربية) في نهاية الصفحة.

---

## Entry points

There are two installers at the repo root:

| Platform | Script | Shell |
| -------- | ------ | ----- |
| macOS / Linux / Git-Bash / WSL | [`install.sh`](../install.sh) | bash |
| Windows | [`install.ps1`](../install.ps1) | PowerShell 5.1+ / 7+ |

The conceptual CLI shown in examples — `ai-agent-toolkit install <target> …` —
maps directly to these scripts. The literal `install` verb is **optional and
accepted** by both, so all of these are equivalent:

```bash
./install.sh claude --project
./install.sh install claude --project      # 'install' verb optional
```

## Syntax

```bash
# bash
./install.sh <target> [--project|--global] [integration flags] [behaviour flags]

# PowerShell
.\install.ps1 <target> [-Project|-Global] [integration switches] [behaviour switches]
```

- **`<target>`** — `claude` · `codex` · `cursor` · `generic`
- **Scope** — `--project` (default) or `--global` (bash); `-Project` / `-Global` (PS)

### Integration flags

| bash | PowerShell | Effect |
| ---- | ---------- | ------ |
| `--with-graphify` | `-WithGraphify` | Install/verify [Graphify](plugins/graphify.md) |
| `--with-obsidian-wiki` | `-WithObsidianWiki` | Scaffold the [Obsidian wiki](plugins/obsidian-wiki.md) |
| `--with-compound-eng` | `-WithCompoundEng` | Set up [Compound Engineering](plugins/compound-engineering.md) (Claude Code) |
| `--with-all-integrations` | `-WithAllIntegrations` | All three |

### Behaviour flags

| bash | PowerShell | Effect |
| ---- | ---------- | ------ |
| `--force` | `-Force` | Overwrite existing files without creating a backup |
| `--dry-run` | `-DryRun` | Print what would happen; change nothing |
| `--no-color` | — | Disable ANSI colour |
| `-h` / `--help` | `-Help` | Show help |

## Quick start

```bash
# Claude Code, into the current project
./install.sh claude --project

# Claude Code, global, with all integrations
./install.sh claude --global --with-all-integrations

# Cursor project, with the wiki scaffold
./install.sh cursor --project --with-obsidian-wiki

# Codex, global
./install.sh codex --global
```

```powershell
# Windows equivalents
.\install.ps1 claude -Project
.\install.ps1 claude -Global -WithAllIntegrations
.\install.ps1 cursor -Project -WithObsidianWiki
.\install.ps1 codex  -Global
```

## What gets installed

The installer installs each **component type** it finds in the repo — `agents/`
(core), `skills/`, `commands/`, `templates/` — plus a reference copy of
`docs/commands/`. `agents/` is the only **critical** component; the rest are
optional and skipped with a note if absent.

### Install locations by target & scope

| Target | Global root | Project root |
| ------ | ----------- | ------------ |
| **Claude Code** | `~/.claude/` | `<project>/.claude/` |
| **Cursor** | `~/.cursor/ai-agent-toolkit/` | `<project>/.cursor/ai-agent-toolkit/` |
| **Codex** | `~/.codex/` | `<project>/.codex/` |
| **Generic** | `~/.ai-agent-toolkit/` | `<project>/.ai/` |

Under each root the layout is:

```
<root>/
├── agents/             # the 11 agent definitions (core)
├── commands/           # the 10 command files (Claude Code: slash commands)
├── templates/          # command-template, agent-template
├── skills/             # only if a skills/ dir is bundled (optional)
└── reference/
    └── commands/       # human-readable docs/commands/*.md copies
```

> **Claude Code** reads `.claude/agents/*.md` as sub-agents and
> `.claude/commands/*.md` as `/slash` commands natively. **Codex / Cursor /
> Generic** do not have a native sub-agent or slash-command system — the files
> are installed as **reference**; paste a command body as a prompt and let each
> agent act as a role persona. The installer prints this note for non-Claude
> targets.

## Global vs project install

- **Project** (`--project`, default) — installs into the current project only.
  Best when the agents/commands are tuned for one codebase, or to keep things
  out of your global config. Commit `.claude/` (or `.cursor/`, etc.) if you want
  the team to share them.
- **Global** (`--global`) — installs into your home config so every project can
  use the toolkit. Best for your personal default set of agents/commands.

## Installing with integrations

```bash
# one integration
./install.sh claude --project --with-graphify

# everything
./install.sh claude --global --with-all-integrations
```

- **Graphify** — detected first; if missing, the installer attempts
  `uv tool install graphifyy` → `pipx` → `pip`, and prints manual steps on
  failure. No API key needed. → [details](plugins/graphify.md)
- **Obsidian Wiki** — copies/creates the [`wiki/`](../wiki/) scaffold. The
  Obsidian app is optional; the installer notes if it's absent. → [details](plugins/obsidian-wiki.md)
- **Compound Engineering** — a Claude Code plugin; the installer detects it and
  otherwise prints the in-app `/plugin` commands (it cannot safely automate a
  Claude plugin install from a shell). → [details](plugins/compound-engineering.md)

## Install all integrations

```bash
./install.sh claude --global --with-all-integrations
.\install.ps1 claude -Global -WithAllIntegrations
```

## Idempotency, backups & safety

- **Idempotent** — re-running skips files that are byte-for-byte unchanged.
- **Backups** — when a file would be overwritten with different content, the old
  version is copied to `~/.ai-agent-toolkit/backups/<timestamp>/` first (unless
  `--force`). Backups live under your home directory — never in the repo or the
  install target — so installer runs never litter your project.
- **Dry run** — use `--dry-run` to preview every action without changing anything.
- **Secrets** — the installer never reads or writes secrets. Copy
  [`.env.example`](../.env.example) to `.env` (git-ignored) and set keys in your
  local environment only.

## The install summary

Every run ends with a summary so nothing fails silently:

```
Installation Summary
====================
Installed successfully (N):   ✓ agents/cto-agent.md …
Skipped (N):                  • skills (none bundled), • agents/devops-agent.md (unchanged)
Failed with notes (N):        ✗ <component> (reason)
Manual actions required (N):  → Compound Engineering: run /plugin marketplace add …
```

## Error policy

| Type | Examples | Behaviour |
| ---- | -------- | --------- |
| **Critical** | Target dir can't be created / no permission for core files; **no** core agent installs | **Stop** with exit code 1 (after printing the summary) |
| **Non-critical** | One agent/skill/doc file fails; an optional integration fails; a source dir is absent | **Warn and continue**; record under Skipped / Failed / Manual |

A single failing agent file, or a failed Graphify/Obsidian/Compound step, never
aborts the install.

## Troubleshooting failed optional integrations

| Symptom | Cause | Fix |
| ------- | ----- | --- |
| "Could not install Graphify automatically" | No `uv`/`pipx`/`pip`, or no network | Install one of them, then `uv tool install graphifyy` (see [graphify.md](plugins/graphify.md)). Re-run with `--with-graphify`. |
| Graphify asks for `ANTHROPIC_API_KEY` | A host tool misread Graphify | Ignore — Graphify uses the host session as the LLM. It only reads `GEMINI_API_KEY`/`GOOGLE_API_KEY`, and only for the Gemini backend. |
| "Could not scaffold the wiki directory" | No write permission at the target | Check the path's permissions, or create `wiki/` manually from [`wiki/templates/`](../wiki/templates/). |
| "Obsidian app not detected" | App not installed | Optional — the folder is still created. Install from https://obsidian.md to use the vault UI. |
| Compound Engineering "manual action required" | Plugins install inside Claude Code, not from a shell | In Claude Code: `/plugin marketplace add EveryInc/compound-engineering-plugin` then `/plugin install compound-engineering@compound-engineering-plugin`. |
| "dest not writable" for a component | Permission on the install root | Re-run with appropriate permissions, or choose `--project` into a writable dir. |
| Core agents "CRITICAL — aborting" | Can't create/write the install root | Fix permissions on `~/.claude` (or project dir) and re-run. |

## Uninstalling

Delete the installed component dirs under the target root (e.g.
`~/.claude/agents`, `~/.claude/commands`). Restore any overwritten files from the
`~/.ai-agent-toolkit/backups/<timestamp>/` directory if needed.

---

<a id="الدليل-بالعربية"></a>
## الدليل بالعربية

تثبّت هذه الأدوات **١٠ وكلاء** و**١٠ أوامر** وقوالب وتكاملات اختيارية داخل
بيئتك: **Claude Code وCodex وCursor والبيئات العامة**، على المستوى **العام
(global)** أو **مستوى المشروع (project)**.

### نقطتا الدخول
- ماك/لينكس/Git-Bash/WSL: السكربت [`install.sh`](../install.sh)
- ويندوز: السكربت [`install.ps1`](../install.ps1)

كلمة `install` اختيارية، فالأمران التاليان متكافئان:
```bash
./install.sh claude --project
./install.sh install claude --project
```

### الصيغة
```bash
./install.sh <الهدف> [--project|--global] [أعلام التكاملات] [أعلام السلوك]
.\install.ps1 <الهدف> [-Project|-Global] [مفاتيح التكاملات] [مفاتيح السلوك]
```
- **الهدف**: `claude` · `codex` · `cursor` · `generic`
- **النطاق**: `--project` (افتراضي) أو `--global`

### أعلام التكاملات
- `--with-graphify` / `-WithGraphify` — تثبيت/التحقق من [Graphify](plugins/graphify.md).
- `--with-obsidian-wiki` / `-WithObsidianWiki` — إنشاء هيكل [ويكي Obsidian](plugins/obsidian-wiki.md).
- `--with-compound-eng` / `-WithCompoundEng` — إعداد [Compound Engineering](plugins/compound-engineering.md) (داخل Claude Code).
- `--with-all-integrations` / `-WithAllIntegrations` — الكل.

### أمثلة سريعة
```bash
./install.sh claude --project
./install.sh claude --global --with-all-integrations
./install.sh cursor --project --with-obsidian-wiki
./install.sh codex  --global
```

### أماكن التثبيت
| الهدف | عام (global) | مشروع (project) |
| ---- | ------------ | --------------- |
| Claude Code | `~/.claude/` | `<المشروع>/.claude/` |
| Cursor | `~/.cursor/ai-agent-toolkit/` | `<المشروع>/.cursor/ai-agent-toolkit/` |
| Codex | `~/.codex/` | `<المشروع>/.codex/` |
| Generic | `~/.ai-agent-toolkit/` | `<المشروع>/.ai/` |

> Claude Code يقرأ `.claude/agents` كوكلاء و`.claude/commands` كأوامر `/` تلقائيًا.
> أمّا Codex/Cursor/Generic فلا تملك نظام وكلاء/أوامر أصلي — تُنسخ الملفات
> كـ«مرجع»، وتُلصق محتويات الأمر كموجّه (prompt) ويعمل كل وكيل كشخصية دور.

### السياسة عند الفشل
- **حرِج (Critical)**: تعذّر إنشاء مجلد الهدف أو عدم وجود صلاحية لملفات الوكلاء
  الأساسية، أو عدم تثبيت أي وكيل أساسي → **يتوقّف** برمز خروج 1 بعد طباعة الملخّص.
- **غير حرِج**: فشل ملف وكيل/مهارة/وثيقة واحد، أو فشل تكامل اختياري، أو غياب مجلد
  مصدر → **تحذير ومتابعة**، ويُسجَّل ضمن «تم التخطّي / فشل / إجراء يدوي».

### الأمان والنسخ الاحتياطي
- **عديم الأثر عند التكرار (Idempotent)**: يتخطّى الملفات غير المتغيّرة.
- **نسخ احتياطي**: تُحفظ النسخة القديمة في `~/.ai-agent-toolkit/backups/<الطابع-الزمني>/`
  قبل أي استبدال (إلا مع `--force`).
- **تجربة بلا تغيير**: استخدم `--dry-run`.
- **الأسرار**: لا يقرأ المثبّت ولا يكتب أي سر. انسخ
  [`.env.example`](../.env.example) إلى `.env` (مُستثنى من Git) واضبط المفاتيح في
  بيئتك المحلية فقط.

### حلّ مشكلات التكاملات الاختيارية
- تعذّر تثبيت Graphify تلقائيًا → ثبّت `uv`/`pipx`/`pip` ثم
  `uv tool install graphifyy` وأعد التشغيل بـ `--with-graphify`.
- طلب Graphify مفتاح `ANTHROPIC_API_KEY` → تجاهله؛ Graphify يستخدم جلسة المضيف
  كنموذج لغوي ولا يقرأ سوى `GEMINI_API_KEY`/`GOOGLE_API_KEY` (وللخلفية Gemini فقط).
- تعذّر إنشاء الويكي → تحقّق من الصلاحيات أو أنشئ `wiki/` يدويًا من
  [`wiki/templates/`](../wiki/templates/).
- Compound Engineering يتطلّب إجراءً يدويًا → داخل Claude Code:
  `/plugin marketplace add EveryInc/compound-engineering-plugin` ثم
  `/plugin install compound-engineering@compound-engineering-plugin`.

---

[← Documentation index](README.md) · [Agents](AGENTS.md) · [Commands](COMMANDS.md) · [Workflows](WORKFLOWS.md) · [Plugins](PLUGINS.md)
