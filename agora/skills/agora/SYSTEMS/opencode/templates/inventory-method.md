## OpenCode — a plugin that registers its skills

Under this system a plugin is code: `package.json` is generated — the unit's name, its number, the entry point; `opencode/plugin.mjs` is this system's code, copied as-is, the same in every unit; `opencode/unit.json` tells it what the unit carries. Each skill is registered as `{UNIT}:<skill>`. Nothing is added to the system prompt, and no agent is registered.

**Limits.** No validator: the code is loaded once at packaging, outside the system. A new version is served at the second launch after the head moves. An error thrown while the code registers may disable the unit; what the user then sees is not measured. A move to a new number is not said.
