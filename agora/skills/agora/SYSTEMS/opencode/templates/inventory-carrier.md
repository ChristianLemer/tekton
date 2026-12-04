## OpenCode — the persona is in the system prompt, at every request

A plugin, and under this system a plugin is code: `package.json` is generated — the unit's name, its number, the entry point; `opencode/plugin.mjs` is this system's code, copied as-is, the same in every unit.

| File | Source | What the code does with it |
|---|---|---|
| `opencode/persona.md` | the essence as `agents/{PERSONA}.md` carries it, a rule `---`, then `{SOURCE}ACTIVATION.md` from `{MARK}` | added to the system prompt of every request of the session — loop, compaction summary, generation; {GRAMMARS} |
| `opencode/unit.json` | generated: the unit's name, number and shape, its skills, the grammars to add | read at loading |
| `skills/<skill>/SKILL.md` | the skills above | each registered as `{UNIT}:<skill>` |

**The agent file `agents/{PERSONA}.md` is not used by this system**: the persona is not rendered as an agent, and the session keeps the system's own.

**Limits.** No validator: the code is loaded once at packaging, outside the system, and the trial in session is the gate. What is added to the system prompt is paid at every request. A delegated session receives nothing of the persona. A new version is served at the second launch after the head moves. An error thrown while the code registers may disable the unit; what the user then sees is not measured. A move to a new number is said once, to the model.

**Checkable.** `opencode/persona.md` equals the essence, a rule, then the conduct from `{MARK}` onward; `opencode/plugin.mjs` equals its source in the tooling.
