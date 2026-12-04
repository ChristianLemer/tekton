# Inventory — {UNIT}

*What this unit carries, in what order, and what it leaves out.*

> **A rendering, not a source.** PACKAGE writes this by applying the composition rule of the instance to the corpus as it stands, minus what the instance pauses. Nobody maintains it. Regenerate rather than edit.
>
> Rendered at corpus revision `{REV}` · {N} grammars · rule `{RULE}`

---

## The grammars — carried as skills

The order is the corpus's **reading order**, restricted to what the rule selects: the instance writes it once, REVIEW proposes it and the user confirms it. Neither this unit nor its persona chooses it — the persona declares what it mobilises, not in what order. The agent file lists the grammars under `skills:`, in this order.

| # | Grammar | Family |
|---|---------|--------|
{ROWS}

## Excluded

What the instance pauses, and nothing else: every other grammar the rule yields is carried in this rendering.

## The persona — it holds the main thread

Substance orients, conduct applies. Both derive from one deliverable, the same way a grammar does, cut at the marks the persona declares in its workshop. Every system this unit targets reads the same agent file; what each does with the conduct is said under its own heading, below.

| File | Source | Layer | What is dropped |
|---|---|---|---|
| `agents/{PERSONA}.md` | `{SOURCE}` main document | essence | what precedes the first section heading — the layering callout; the opening sentence addresses the agent, derived from the persona's title and subtitle: *You are <title> — <subtitle>* |
| the `description:` | `{SOURCE}ABOUT.md` | presentation | compressed by reading from *When it serves*, its boundary kept, never authored here |

**Checkable.** The essence body from its first section heading onward equals its source; the address equals the rule applied to the title and subtitle.

## Provenance

Each grammar comes from a single deliverable. The body is the main document, byte for byte after the frontmatter; the presentation is derived from that deliverable's own `ABOUT.md`.

| Grammar | Deliverable | Carried beside `SKILL.md` |
|---------|-------------|--------------------------|
{PROV}

**Name mapping.** Directory and `name:` keys are the deliverable's name in lowercase ASCII (`<DELIVERABLE>` → `<deliverable>`, diacritics dropped).

**What travels besides the body.** Everything else each deliverable carries, beside `SKILL.md`, as-is, each at its place in the deliverable. Never carried: `ABOUT.md`, consumed for the description; a deliverable's `README.md`.

---

*What follows is said by each system this unit targets: what it adds to the unit, what it does with it, and what it cannot execute.*

{SYSTEMS}

---

*Regenerated, never maintained.*
