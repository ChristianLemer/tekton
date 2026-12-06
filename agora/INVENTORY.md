# Inventory — agora

*What this unit carries, and where each piece comes from.*

> **A rendering, not a source.** PACKAGE writes this from the instance and the deliverable as they stand. Regenerate rather than edit.
>
> Rendered at corpus revision `c84ea5e` · one method, one skill · composition by list: Agora

---

## What travels

Each skill's body is its main document, byte for byte after the frontmatter; everything else the deliverable carries sits beside `SKILL.md`, at its place. When the deliverable is partitioned into profiles, each with its own presentation, each profile is one skill.

| Skill | Deliverable | Carried beside `SKILL.md` |
|---|---|---|
| `agora` | `f. 🏛️ Architektonikē/Agora/4. Forge/AGORA/` | `GESTURES/`, `SYSTEMS/`, `lexicon.md`, `references/`, `templates/` |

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

## OpenCode — a plugin that registers its skills

Under this system a plugin is code: `package.json` is generated — the unit's name, its number, the entry point; `opencode/plugin.mjs` is this system's code, copied as-is, the same in every unit; `opencode/unit.json` tells it what the unit carries. Each skill is registered as `agora:<skill>`. Nothing is added to the system prompt, and no agent is registered.

**Limits.** No validator: the code is loaded once at packaging, outside the system. A new version is served at the second launch after the head moves. An error thrown while the code registers may disable the unit; what the user then sees is not measured. A move to a new number is not said.

## Grok Build — a plugin of bare skills

Its manifest `.grok-plugin/plugin.json` is generated, and comes before another system's in the same unit; it declares no hook. Nothing else is added: no rule, no agent. Each skill is listed under its bare name — the unit's name shows only in its path, and as a prefix when two skills collide.

**Limits.** In the model's list a skill's description is cut near 400 characters. A move to a new number is not said.

---

*Regenerated, never maintained.*
