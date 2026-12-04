## Claude Code — the persona arrives by the hook

A plugin: its manifest `.claude-plugin/plugin.json` is generated, and names one `SessionStart` entry per payload.

| File | Source | Layer | What is dropped |
|---|---|---|---|
| `persona/activation.md` | `{SOURCE}ACTIVATION.md` | conduct | the opening sections, cut at `{MARK}`; the title and subtitle are kept |
| `hooks-handlers/session-start.js` | this system's handler | — | copied as-is |

**How the persona reaches the session.** Essence and conduct are injected at session start, one hook entry each, under the ceiling: the essence first — `hooks-handlers/session-start.js --essence` —, then the conduct — `--conduct`. The manifest names no agent: the system announces the withdrawal of `settings.agent` from plugins. Whoever sets `agent` to this persona in their own settings, or passes `--agent`, has the essence as system prompt already; the essence entry then stays silent.

{INJECTED}

**Not dispatched automatically — a limit, not a guarantee.** The system makes every agent of a unit a dispatchable subagent too, this one included, and no field withholds it. What holds the system back is the description: it keeps the boundary of the presentation — when the persona does not serve. An agent dispatched on request is not prevented.

**Checkable.** The conduct body from `{MARK}` onward equals its source.

**The handler reads this inventory when it starts**: the grammar table for the order, and the table below for its twin.

## Channels — the destination's catalogs, and whom each serves

The carrier reads this table to recognise its twin — this unit enabled from another catalog of the same destination. When it finds one, the copy whose catalog serves all stands down for the one that serves a few — none of its entries emits — and says so to the user. Written from the instance's channels; the same on every head.

| Catalog | Serves |
|---|---|
{CHANNELS}
