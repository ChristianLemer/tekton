## OpenCode — the guardian is registered as a subagent

Under this system a plugin is code: `package.json` is generated; `opencode/plugin.mjs` is this system's code, copied as-is; `opencode/unit.json` tells it what the unit carries. The skill is registered as `{UNIT}:{NAME}`. The agent file `agents/{NAME}.md` is read as every system reads it — its description, and its body as the agent's prompt — and registered as the agent `{NAME}`, in mode `subagent`: dispatchable, not offered to hold the session. Nothing is added to the system prompt.

**Limits.** No validator: the code is loaded once at packaging, outside the system. The tools an agent file names for another system are not read. A new version is served at the second launch after the head moves. An error thrown while the code registers may disable the unit; what the user then sees is not measured. A move to a new number is not said.
