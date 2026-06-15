---
type: module
name: <module-name>
stack: <odoo | flutter | backend | infra | ai>
version: <version if relevant, e.g. Odoo 17>
owner: <team/role>
date: YYYY-MM-DD
tags: [module]
---

# Module — <module-name>

## Purpose (business)

What business process this module serves and who uses it. Link the business
context: [[business/<area>]].

## Technical Overview

- **Stack / version:** <…>
- **Entry points:** <controllers, routes, screens, jobs>
- **Key models / data:** <tables/entities, ownership, multi-tenant scoping>
- **Dependencies:** <what it relies on> → and dependents: <what relies on it>

## Architecture

How the pieces fit. Reference a diagram in [[architecture/<area>]] and the
relevant decisions [[decisions/ADR-NNNN]].

## Data Flow

Request → processing → storage → response (or job → effect). Note tenant
isolation and any cross-module assumptions.

## Configuration

| Key | Type | Default | Effect |
| --- | ---- | ------- | ------ |

## Operational Notes

- Migrations / upgrade hazards
- Performance hotspots
- Security: access control, secrets, tenant isolation

## Known Issues / TODO

- [ ] <item> — owner, date, context

> Related runbooks: [[runbooks/<name>]] · reviewed with the relevant specialist
> agent (e.g. `odoo-architect-agent`, `flutter-lead-agent`).
