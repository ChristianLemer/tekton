## Claude Code — the guardian is the plugin's agent

Its manifest `.claude-plugin/plugin.json` is generated. No agent setting, no hook, no conduct payload: the system dispatches the guardian by its description.

**A limit.** No field withholds an agent from being chosen to hold a session: whoever sets `agent` to this guardian, or passes `--agent`, gets it on the main thread. That it is dispatched only is said here, not executed.
