---
name: plan-format
description: How plans in a repo's plans/ folder are shaped (frontmatter, checkbox contents, changelog, archive). Use before creating, editing, reviewing, finishing or archiving a plan.
---

# Plan format

How every file in a repo's `plans/` is shaped. `docs/` describes how things are;
`plans/` describes work to change them.

Start a new plan from [template.md](template.md), in this skill's folder.

## Frontmatter

It is the only place a plan's status lives: no "Status (date):" lines or status
blocks in the body.

| Key             | Value                                              |
| --------------- | -------------------------------------------------- |
| `title`         | short name; quote it if it contains `:`            |
| `status`        | one of the values below                            |
| `created`       | date the plan was written                          |
| `updated`       | date of the last meaningful edit                   |
| `branches`      | git branches doing the work                        |
| `issues`        | `owner/repo#N` or PR numbers                       |
| `supersedes`    | plans this one replaces (paths from the repo root) |
| `superseded_by` | the plan that replaced this one                    |
| `related`       | other plans or docs worth reading with it          |

Status values:

- `draft`: being written; the direction is not agreed yet.
- `active`: agreed and being worked on.
- `paused`: agreed, but nobody is working on it.
- `done`: finished, including plans whose leftover steps were skipped.
- `superseded`: replaced by another plan (`superseded_by` says which).
- `dropped`: abandoned.

## Body

- Contents is a checklist (`- [ ]` / `- [x]`) that links each phase or step.

- Each phase has its own checklist and a "Done when:" line.

- A status column in a table is empty or ✓, never words.

- Keep tables under 120 characters; a table whose cells are sentences becomes a
  list.

- Bugs and code follow-ups are GitHub issues, linked in `issues:`, not steps.

- A Changelog sits at the bottom, newest first. Every meaningful edit updates
  `updated:` and adds a line.

- Format with mdformat-free41 at its defaults.

## Lifecycle

`done`, `superseded` and `dropped` plans move to `plans/archive/` with `git mv`,
and links to them are fixed. Archived plans are history: add the frontmatter,
but don't rewrite their bodies to match this format.
