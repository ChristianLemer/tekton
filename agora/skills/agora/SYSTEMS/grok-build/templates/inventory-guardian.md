## Grok Build — the guardian is a subagent of the unit

Its manifest `.grok-plugin/plugin.json` is generated, and comes before another system's in the same unit; it declares no hook and leaves the unit's agents in place. The skill is listed under its bare name, `{NAME}`. The agent file `agents/{NAME}.md` is the one the common part wrote, untouched; it is offered among the subagents as `{UNIT}:{NAME}`, dispatchable in an interactive session. A unit cannot set the session's agent.

**Limits.** Outside the interface the dispatch is refused: a turn there cannot ask for approval. No rule, and nothing injected. In the model's list a skill's description is cut near 400 characters. A move to a new number is not said.
