# Skill: graphify

> This page documents the **graphify skill** — the `/graphify` pipeline and how to use it.
> For installation and integration details (how graphify is wired into a project), see
> [Integration: Graphify](../plugins/graphify.md). This page does not duplicate that.

## Purpose

`graphify` turns any folder of files — code, docs, papers, images, or video — into a
navigable, persistent knowledge graph. The graph survives across sessions, carries an
honest audit trail (every fact is tagged `EXTRACTED`, `INFERRED`, or `AMBIGUOUS`), and is
queryable in plain language. Community detection surfaces cross-document connections you
would not have thought to ask about.

When `graphify-out/` already exists in a project, the skill is also the default lens for
answering questions about that codebase: a natural-language question is treated as a
graphify query first, answered from the existing graph rather than rebuilding it.

## What This Skill Does

Drop a folder into graphify and it builds a queryable knowledge graph. The pipeline runs
in stages:

1. **Detect** — scan the path and classify files into `code`, `docs`, `papers`, `images`,
   and `video`. Sensitive files are skipped; the corpus size is summarised (files and
   approximate words).
2. **Extract** — pull out entities and relationships in two parallel passes:
   - **Structural / AST extraction** — deterministic and free, for code files.
   - **Semantic extraction** — LLM-driven, for docs, papers, and images (costs tokens).
   A pure-code corpus skips the semantic pass entirely.
3. **Cluster & analyze** — build the graph, run community detection, score community
   cohesion, and surface **god nodes** (highly connected hubs), **surprising connections**
   (edges that bridge distant communities), and suggested questions.
4. **Outputs** — write everything to `graphify-out/`:
   - `graph.html` — interactive graph, opens in a browser.
   - `graph.json` — raw, GraphRAG-ready graph data.
   - `GRAPH_REPORT.md` — plain-language audit report (god nodes, surprising connections,
     suggested questions, cohesion scores, token cost).

Additional behavior:

- **Honest audit trail.** Every node and edge is tagged `EXTRACTED` (read directly from
  the source), `INFERRED` (reasoned, not stated), or `AMBIGUOUS` (uncertain). The skill
  never invents an edge — when unsure it uses `AMBIGUOUS`.
- **Incremental updates.** `--update` re-extracts only new or changed files instead of
  rebuilding the whole graph.
- **Query the graph.** Once a graph exists, `query`, `path`, and `explain` answer questions
  using only what the graph contains, citing source locations.

## When To Use

- You need to understand an unfamiliar codebase, its architecture, or how files relate.
- A `graphify-out/` already exists and you have a natural-language question about the
  project ("How does X work?", "What calls Y?", "Trace the data flow through Z").
- You want to find cross-document or cross-module connections that are not obvious from
  reading files one at a time.
- You have a mixed corpus (code plus docs, papers, images, or video) and want a single
  unified map of it.
- You want a persistent, queryable artifact that survives across sessions and can be
  refreshed incrementally as files change.

## When Not To Use

- You only need a single file read or a quick grep — building a graph is overkill.
- The corpus is very large and undirected exploration is not the goal; narrow the path
  first (see [Limitations](#limitations)).
- You need to change production code or behavior — graphify only reads and maps; it does
  not modify source.
- There are no supported files in the path (the pipeline stops with "No supported files
  found").

## Inputs

- **A path** (default: current directory) — a local folder or file to map.
- **One or more GitHub URLs** — `https://github.com/<owner>/<repo>`; graphify clones first,
  optionally on a specific `--branch`. Multiple URLs are merged into one cross-repo graph.
- **A question** (for `query`/`explain`) or **two concept names** (for `path`), run against
  an existing `graphify-out/graph.json`.
- **A URL to add** — `/graphify add <url>` fetches a URL into the corpus.
- **Optional environment** — `GEMINI_API_KEY` or `GOOGLE_API_KEY` for the optional Gemini
  semantic-extraction backend. No API key is required inside Claude Code (the host session
  is the LLM). See [Limitations](#limitations).

## Outputs

All written to `graphify-out/` in the processed directory:

- `graph.html` — interactive visualization (auto-aggregates to a community view above
  5,000 nodes).
- `graph.json` — raw graph data, GraphRAG-ready.
- `GRAPH_REPORT.md` — audit report: god nodes, surprising connections, suggested questions,
  community labels, cohesion scores, and token cost for the run.
- `cost.json` — cumulative token-cost tracker across runs.
- Optional exports on their flags: `obsidian/` vault (`--obsidian`), an agent-crawlable
  wiki (`--wiki`), `graph.svg` (`--svg`), `graph.graphml` (`--graphml`), and
  `cypher.txt` for Neo4j/FalkorDB.

## Related Agents

- [technical-writer-agent](../agents/technical-writer-agent.md) — uses the graph to ground
  documentation in verified source relationships.

More broadly, a graphify-built graph helps **all** agents understand a codebase: it is a
shared, queryable map of structure and relationships that any agent can consult before
acting, rather than re-reading files from scratch.

## Related Commands

- [project-html-report](../commands/project-html-report.md) — produces a project-level HTML
  report; complements graphify's interactive `graph.html`.
- [devops-investigation](../commands/devops-investigation.md) — operational investigation
  that can lean on a graph of the codebase for context.

## Example Usage

```text
/graphify                              # full pipeline on the current directory
/graphify <path>                       # full pipeline on a specific path
/graphify https://github.com/<owner>/<repo>   # clone a repo, then build its graph
/graphify <path> --update              # incremental: re-extract only new/changed files

/graphify query "How does authentication work?"   # BFS traversal — broad context
/graphify query "How does X reach Y?" --dfs        # DFS — trace a specific path
/graphify query "<question>" --budget 1500         # cap the answer at N tokens

/graphify path "AuthModule" "Database"             # shortest path between two concepts
/graphify explain "SwinTransformer"                # plain-language explanation of a node
```

- **`/graphify` / `/graphify <path>`** — run the full detect → extract → cluster → outputs
  pipeline.
- **`query`** — answer a question from the existing graph. BFS (default) gives broad
  context; `--dfs` traces a single chain; `--budget N` caps the answer size. When a graph
  already exists, a plain question is treated as a query automatically.
- **`path`** — find and explain the shortest path between two named concepts.
- **`explain`** — describe a single node and everything it connects to, with source
  citations.

For the full flag list (deep mode, directed graphs, exports, MCP server, watch mode, the
`add` subcommand, and `--help`), run `/graphify --help` or see the
[Integration: Graphify](../plugins/graphify.md) page.

## Best Practices

- **Query before you rebuild.** If `graphify-out/graph.json` exists and you just have a
  question, ask it — the skill answers from the graph instead of re-extracting.
- **Keep it fresh incrementally.** Use `--update` after code changes rather than a full
  rebuild; it only re-processes new or changed files.
- **Read `GRAPH_REPORT.md` first.** The god nodes and surprising connections point you at
  the most informative parts of the corpus.
- **Trust the audit tags.** Treat `INFERRED` and `AMBIGUOUS` edges as leads to verify, not
  established facts; `EXTRACTED` edges are read directly from source.
- **Cite source locations.** Query answers quote `source_location` — use those to confirm a
  claim against the real file.
- **Narrow large corpora.** For very large repos, point graphify at the subfolder you care
  about to keep extraction focused and cheap.

## Limitations

- **Large-corpus narrowing.** When a corpus exceeds **500 files** or **2,000,000 words**,
  the skill warns and asks you to narrow to a subfolder before proceeding. This is a
  guardrail, not a hard cap.
- **Semantic extraction costs tokens.** Extracting from docs, papers, and images uses an
  LLM and consumes tokens. **Code-only extraction is free** (deterministic AST). A
  pure-code corpus skips the semantic pass entirely.
- **HTML aggregation.** The interactive `graph.html` auto-aggregates to a community-level
  view when the graph exceeds **5,000 nodes**; the skill warns before rendering very large
  graphs.
- **API keys.** No API key is required inside Claude Code — the host session is the LLM.
  graphify reads **only** `GEMINI_API_KEY` / `GOOGLE_API_KEY`, and only for the optional
  Gemini semantic-extraction backend. It does not read `ANTHROPIC_API_KEY`,
  `OPENAI_API_KEY`, or any other provider key; if a host prompts for `ANTHROPIC_API_KEY` to
  run extraction, that prompt is a misread of the skill.
- **Skill name.** The `SKILL.md` frontmatter `name` is **`graphify-windows`** (the steps
  are written for PowerShell on Windows), while the slash command and product are
  `/graphify` / `graphify`.

## Arabic Explanation

شرح عربي دقيق:

`graphify` يحوّل أي مجلد من الملفات — كود، مستندات، أوراق بحثية، صور، أو فيديو — إلى
**رسم بياني معرفي** (knowledge graph) دائم وقابل للاستعلام. المسار (pipeline) يمر بأربع
مراحل: **الكشف** (detect) لتصنيف الملفات، ثم **الاستخراج** (extract) على مرحلتين متوازيتين —
استخراج بنيوي (AST) للكود وهو مجاني وحتمي، واستخراج دلالي (semantic) للمستندات والأوراق
والصور وهو يستهلك «توكنات» (tokens)، ثم **التجميع والتحليل** (cluster) لاكتشاف المجتمعات
داخل الرسم، وأخيرًا إنتاج المخرجات في مجلد `graphify-out/`: ملف `graph.html` تفاعلي،
وملف `graph.json` خام جاهز لـ GraphRAG، وتقرير `GRAPH_REPORT.md` بلغة بسيطة.

يميّز الرسمَ سجلُّ تدقيق أمين: كل عقدة وكل حافة موسومة بـ `EXTRACTED` (مأخوذة مباشرة من
المصدر)، أو `INFERRED` (مُستنتجة)، أو `AMBIGUOUS` (غير مؤكدة). لا يخترع المهارة أي علاقة؛
وعند الشك تُستخدم `AMBIGUOUS`. يبرز التقرير «العقد المركزية» (god nodes) و«الروابط
المفاجئة» (surprising connections) و«المجتمعات» (communities).

عند وجود رسم مسبق، يُعامَل أي سؤال بلغة طبيعية كاستعلام أولًا فيُجاب من الرسم لا بإعادة
بنائه. الأوامر الفرعية: `query` للاستعلام (BFS افتراضيًا، و`--dfs` لتتبّع مسار محدد،
و`--budget` لتحديد حجم الإجابة)، و`path` لإيجاد أقصر مسار بين مفهومين، و`explain` لشرح عقدة
واحدة. كما يدعم `--update` للتحديث التدريجي للملفات الجديدة أو المتغيّرة فقط.

ملاحظات: للمجموعات الكبيرة (أكثر من 500 ملف أو مليوني كلمة) يطلب تضييق النطاق إلى مجلد
فرعي. لا يلزم مفتاح API داخل Claude Code؛ ويُقرأ فقط `GEMINI_API_KEY` أو `GOOGLE_API_KEY`
للواجهة الاختيارية مع Gemini. اسم المهارة في الواجهة الأمامية (frontmatter) هو
`graphify-windows`.

## English Explanation

`graphify` converts any folder of files into a persistent, queryable knowledge graph. The
pipeline is **detect → extract → cluster → outputs**. Detection classifies files; extraction
runs two parallel passes (free deterministic AST for code, token-costing semantic
extraction for docs/papers/images); clustering finds communities and surfaces god nodes and
surprising connections; and the outputs (`graph.html`, `graph.json`, `GRAPH_REPORT.md`)
land in `graphify-out/`.

Every node and edge carries an honest audit tag — `EXTRACTED`, `INFERRED`, or `AMBIGUOUS` —
and the skill never fabricates an edge. Once a graph exists, natural-language questions are
answered from it: `query` (BFS by default, `--dfs` to trace a path, `--budget` to cap the
answer), `path` for the shortest route between two concepts, and `explain` for a single
node. `--update` keeps the graph current by re-extracting only changed files.

Constraints: corpora above 500 files or 2,000,000 words prompt you to narrow to a
subfolder; the HTML view aggregates above 5,000 nodes; and inside Claude Code no API key is
needed — only the optional `GEMINI_API_KEY` / `GOOGLE_API_KEY` for the Gemini backend. The
`SKILL.md` frontmatter name is `graphify-windows`.

## Source Files Reviewed

- `skills/graphify/SKILL.md` — the pipeline definition, usage block, steps, subcommands,
  honesty rules, and troubleshooting.
- `skills/graphify/references/` — supporting flows referenced by the skill, including
  `query.md` (query/path/explain), `update.md`, `github-and-merge.md`, `exports.md`,
  `transcribe.md`, `extraction-spec.md`, `add-watch.md`, and `hooks.md`.

---

[← Skills reference](../SKILLS.md) · [Agents](../AGENTS.md) · [Commands](../COMMANDS.md) · [Integration: Graphify](../plugins/graphify.md) · [Documentation index](../README.md)
