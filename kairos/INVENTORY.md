# Inventory — kairos

*What this unit carries, and where each piece comes from.*

> **A rendering, not a source.** PACKAGE writes this from the instance and the deliverable as they stand. Regenerate rather than edit.
>
> Rendered at corpus revision `c84ea5e` · one method and its guardian · composition by list: Kairos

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

## OpenCode — the guardian is registered as a subagent

Under this system a plugin is code: `package.json` is generated; `opencode/plugin.mjs` is this system's code, copied as-is; `opencode/unit.json` tells it what the unit carries. The skill is registered as `kairos:kairos`. The agent file `agents/kairos.md` is read as every system reads it — its description, and its body as the agent's prompt — and registered as the agent `kairos`, in mode `subagent`: dispatchable, not offered to hold the session. Nothing is added to the system prompt.

**Limits.** No validator: the code is loaded once at packaging, outside the system. The tools an agent file names for another system are not read. A new version is served at the second launch after the head moves. An error thrown while the code registers may disable the unit; what the user then sees is not measured. A move to a new number is not said.

## Grok Build — the guardian is a subagent of the unit

Its manifest `.grok-plugin/plugin.json` is generated, and comes before another system's in the same unit; it declares no hook and leaves the unit's agents in place. The skill is listed under its bare name, `kairos`. The agent file `agents/kairos.md` is the one the common part wrote, untouched; it is offered among the subagents as `kairos:kairos`, dispatchable in an interactive session. A unit cannot set the session's agent.

**Limits.** Outside the interface the dispatch is refused: a turn there cannot ask for approval. No rule, and nothing injected. In the model's list a skill's description is cut near 400 characters. A move to a new number is not said.

---

*Regenerated, never maintained.*
