# Inventory — kyklos

*What this unit carries, and where each piece comes from.*

> **A rendering, not a source.** PACKAGE writes this from the instance and the deliverable as they stand. Regenerate rather than edit.
>
> Rendered at corpus revision `bb644cd` · one method, 3 profiles — one skill each · composition by list: the three profiles of Kyklos — Organon, Anabasis, Elasis

---

## What travels

Each skill's body is its main document, byte for byte after the frontmatter; everything else the deliverable carries sits beside `SKILL.md`, at its place. When the deliverable is partitioned into profiles, each with its own presentation, each profile is one skill.

| Skill | Deliverable | Carried beside `SKILL.md` |
|---|---|---|
| `organon` | `a. 🧠 Logos/Kyklos/4. Forge/KYKLOS/ORGANON/` | `GESTURES/`, `PLAYBOOK.md`, `POSITIONS.md`, `lexicon.md` |
| `anabasis` | `a. 🧠 Logos/Kyklos/4. Forge/KYKLOS/ANABASIS/` | `GESTURES/`, `PLAYBOOK.md`, `lexicon.md` |
| `elasis` | `a. 🧠 Logos/Kyklos/4. Forge/KYKLOS/ELASIS/` | `GESTURES/`, `PLAYBOOK.md`, `lexicon.md` |

The `description:` of each skill derives from its own `ABOUT.md`, compressed by reading — *when it serves*, and its boundary. Nothing is authored here.

## Not carried

- `ABOUT.md` — consumed for the description, never carried.
- `README.md` — the deliverable's own hub; no system has a place for it.

## No persona

Bare skills: the composition adds nothing.

---

*What follows is said by each system this unit targets: what it adds to the unit, what it does with it, and what it cannot execute.*

## Claude Code — a plugin of bare skills

Its manifest `.claude-plugin/plugin.json` is generated. Nothing else is added: no agent, no hook. The system reads the descriptions at every turn and opens a skill when one triggers.

## Antigravity — a plugin of bare skills

Its manifest `.antigravity-plugin/plugin.json` is generated. Nothing else is added: no rule, no hook, no agent. Installed for a user, each skill is named `<unit>:<skill>`; copied into a project, it loses the prefix.

---

*Regenerated, never maintained.*
