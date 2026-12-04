# Inventory — kairos

*What this unit carries, and where each piece comes from.*

> **A rendering, not a source.** PACKAGE writes this from the instance and the deliverable as they stand. Regenerate rather than edit.
>
> Rendered at corpus revision `bb644cd` · one method and its guardian · composition by list: Kairos

---

## What travels

| Piece | Source in `d. 🌱 Poiesis/Kairos/4. Forge/KAIROS/` | Transformation |
|---|---|---|
| `agents/kairos.md` | `GUARDIAN.md` | title block and source callout dropped; frontmatter added; the body from the first sentence equals the source |
| `skills/kairos/SKILL.md` | `KAIROS.md` | frontmatter added; the body equals the source |
| `skills/kairos/GESTURES/` | `GESTURES/` | copied as-is |
| `skills/kairos/SETUP.md` | `SETUP.md` | copied as-is |
| `skills/kairos/TASKS.md` | `TASKS.md` | copied as-is |
| `skills/kairos/lexicon.md` | `lexicon.md` | copied as-is |
| `skills/kairos/templates/` | `templates/` | copied as-is |

The `description:` of the agent and of the skill derive from `ABOUT.md`, compressed by reading. Nothing is authored here.

## Not carried

- `ABOUT.md` — consumed for the descriptions, never carried.
- `README.md` — the deliverable's own index; no system has a place for it.

## The guardian

The guardian is what the unit adds in its own right, by decision of the instance: its guardian, as a dispatched agent — the method is held by a guardian, and a unit without it would ship the state and drop what keeps it alive; it does not hold the main thread. It is meant to be dispatched, never to hold a session; whether a system executes that is said under its heading, below.

---

*What follows is said by each system this unit targets: what it adds to the unit, what it does with it, and what it cannot execute.*

## Claude Code — the guardian is the plugin's agent

Its manifest `.claude-plugin/plugin.json` is generated. No agent setting, no hook, no conduct payload: the system dispatches the guardian by its description.

**A limit.** No field withholds an agent from being chosen to hold a session: whoever sets `agent` to this guardian, or passes `--agent`, gets it on the main thread. That it is dispatched only is said here, not executed.

## Antigravity — the guardian is dispatched, and the system executes it

Its manifest `.antigravity-plugin/plugin.json` is generated. No rule, no hook.

**The agent file carries one line for this system** — `mainAgent: false`: the guardian is offered among the subagents and refused as the session's agent. The file minus this line is the one every system reads.

---

*Regenerated, never maintained.*
