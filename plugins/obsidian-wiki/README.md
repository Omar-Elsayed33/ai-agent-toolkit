# Obsidian Wiki integration

A project knowledge base, scaffolded as plain Markdown, that can be opened with
[Obsidian](https://obsidian.md) and read by AI tools as project memory.

- **Install flag:** `--with-obsidian-wiki`
- **Scaffold lives in:** [`../../wiki/`](../../wiki/)
- **Full docs:** [../../docs/plugins/obsidian-wiki.md](../../docs/plugins/obsidian-wiki.md)

## What the installer does (`--with-obsidian-wiki`)

1. Copies the toolkit's reference [`wiki/`](../../wiki/) scaffold into the target
   project (or creates the folder structure if the scaffold is absent).
2. Detects whether the Obsidian app is installed. **The app is optional** — the
   folder is created either way. If Obsidian is not found, the installer prints a
   note with manual guidance (the wiki is just Markdown).
3. Never fails the overall install (non-critical).

## Structure created

```
wiki/
  README.md  index.md
  architecture/  decisions/  runbooks/  modules/  agents/
  skills/  business/  glossary/  troubleshooting/
  templates/   (adr, runbook, module-doc, incident, business-note)
```

## Notes

- The installer only creates the structure; it does **not** install the Obsidian
  app.
- Keep private/sensitive notes out of public repos — see the privacy section in
  the wiki [`README.md`](../../wiki/README.md) and the full docs.
