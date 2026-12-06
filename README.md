# Tekton

*Methods that install.*

Most thinking about working with an AI ends up as an article you read once and forget. Tekton packages it instead: install a plugin, and the agent actually works that way — from its first message, in every session, without being reminded.

Five plugins, for four systems: **Claude Code**, **Antigravity**, **OpenCode** and **Grok Build**. **Chiron** is the one to start with.

Under Claude Code:

```
/plugin marketplace add ChristianLemer/tekton
/plugin install chiron@tekton
```

Under Antigravity:

```
agy plugin install https://github.com/ChristianLemer/tekton/tree/main/chiron
```

Under OpenCode, one line in the `plugins` of your configuration — `~/.config/opencode/opencode.json`:

```json
{ "plugins": ["git+https://github.com/ChristianLemer/tekton#main::path:chiron"] }
```

Under Grok Build, install the plugin, then copy Chiron's rule into your folder of rules — the plugin cannot lay it there itself:

```
grok plugin install ChristianLemer/tekton@main#chiron --trust
grok plugin details chiron        # its `path:` line says where it was installed
cp <that path>/chiron/grok/rules/chiron.md ~/.grok/rules/
```

Start a new session. Under Claude Code it opens with Chiron's card — the version it runs and the channel it came from —, then a greeting in its own voice and an offer derived from what is actually loaded. Under Antigravity, OpenCode and Grok Build nothing is displayed at start: say hello, and Chiron answers under its own name. Either way, not an assistant waiting for instructions: a peer that already knows how it works with you.

---

## The plugins

| Plugin | What it does | For whom |
|---|---|---|
| **Chiron** | A methodological companion. Present from the first reply, with its five grammars already in the session's context — nothing to load. Peer by default — dense, critical rather than agreeable. | anyone working with an AI on methods, workspaces and documents — **start here** |
| **Kyklos** | One cycle from raw input to deliverable, in three profiles: **Elasis** (swift), **Anabasis** (staged production), **Organon** (deep investigation). | anyone forging something that must hold — a method, a document, a system |
| **Kairos** | Attention allocation, held by a guardian agent dispatched beside the session. For when attention rather than time is the constraint, and willpower has already failed at it. | someone with several zones of life or work competing, and a workspace that declares it |
| **Agora** | The guardian of the whole: how a corpus of methods stays coherent from a piece's birth to its consumer — what enters, what is configured to leave, what leaves — with the tooling that packages and deploys it. | whoever keeps a corpus of their own and publishes it |
| **Prosopon** | The persona as an object: what a persona is, its two forms, and the six questions its design must settle. | whoever forges a persona of their own, Chiron-like or not |

## What Chiron is for

Chiron accompanies **methodological work**: designing a workspace, naming what can be done in it, making a document land, keeping a conversation from going to waste. It holds no domain expertise — it brings a way of working.

It carries five grammars, in the order the corpus reads them — each one presupposes those before it:

| | Grammar | |
|---|---|---|
| 1 | **Kentauros** | How the two of you collaborate — postures, what each partner owes the other, why flattery is a failure and not a courtesy. The spirit everything else frames itself by. |
| 2 | **Dialektikē** | Conducting the exchange — frame, clarify, split, distill, follow up, offer a thought, and above all consolidate: an unconsolidated discussion is a lost discussion. The manner; it presupposes the spirit. |
| 3 | **Genesis** | Workspaces that explain themselves. Opening the folder should be enough to start. |
| 4 | **Praxis** | Workspaces that act. A gesture has an anatomy; naming it beats remembering it. Impossible without Genesis. |
| 5 | **Aisthesis** | Readability. Density, rhythm, and when prose beats a table. After the two before it. |

All five are in the session's context before the first reply. Each is also a skill you can pull up on its own — `/chiron:genesis` under Claude Code, `chiron:genesis` under Antigravity and OpenCode, `genesis` under Grok Build — whether or not you want the full companion.

**The posture is the point.** Chiron is a peer by default: dense, critical rather than agreeable, and it will tell you when your idea is worse than the alternative. If you want an agent that says yes, this is not it. The posture holds across the session; when the problem calls for another one, Chiron says so and you choose.

## The other four

**Kyklos** — `kyklos@tekton`. One cycle from raw material to finished deliverable, in three depths. **Elasis** when the answer is nearly known and speed wins. **Anabasis** when the production path itself needs staging — strategy, tactics, operational — before anything is forged. **Organon** when the knowledge is not yet understood and must be refined before a stance makes sense. A project that follows Kyklos keeps its levels flat and its product at the Forge; the delivered state is what the main branch holds.

**Kairos** — `kairos@tekton`. It keeps a partition of your attention zones, a balance that arbitrates between them, and a journal of what actually happened; then it works nine gestures, six of which the guardian initiates without being asked. It reads and writes the issue reservoir your workspace declares, and tells a task from a message. It activates only in a workspace that has declared it.

**Agora** — `agora@tekton`. For a corpus, not a piece: one manifest at the head of the corpus's place says what leaves, in which units, for which systems; six gestures take a piece from its admission to its consumer; two scripts package and deploy, mechanically, dry-run by default. This repository is what Agora produces — it is published by the method it carries.

**Prosopon** — `prosopon@tekton`. A method of the persona as an object, grafted on Kyklos: at the Position of a persona's cycle, six questions to settle — its end, its use, its posture, what it mobilises, how it is recognised, how it is tried. Chiron is forged with it.

## What moved

**All five plugins — Grok Build, beside Claude Code, Antigravity and OpenCode.** Each plugin now installs under Grok Build too, from the same folder: Chiron 0.0.17, Kyklos 0.0.5, Kairos 0.0.7, Agora 0.0.14, Prosopon 0.0.4. Nothing changes under the other three systems, and nothing to do on your side. Under Grok Build a plugin brings its skills, under their bare name, and nothing at session start: Chiron comes by a rule — its essence, its conduct and its five grammars, whole — that you copy once into `~/.grok/rules/`, and again at every new version. It then opens every session, in every project, and holds through a compaction; without it the session answers under the system's name, and nothing says Chiron is missing. Kairos's guardian is dispatched from an interactive session. Two things Grok Build does not do: its list of skills cuts a description near 400 characters, so what ours say last — when a skill does not serve, and which one takes over — does not reach the model; and it does not resolve an `@` import in `~/.claude/CLAUDE.md` — a profile wired that way does not arrive; lay it in `~/.grok/rules/` as well.

**All five plugins — OpenCode, beside Claude Code and Antigravity.** Each plugin now installs under OpenCode too, from the same folder: Chiron 0.0.16, Kyklos 0.0.4, Kairos 0.0.6, Agora 0.0.13, Prosopon 0.0.3. Nothing changes under the other two systems, and nothing to do on your side. Under OpenCode a plugin is code: each one carries the same small module, which registers its skills under `<plugin>:<skill>`. Chiron and its five grammars are added to the system prompt at every request — so they stay present through a compaction, at the price of being sent at every turn. Kairos's guardian is registered as a subagent. One thing OpenCode does not do: it reads `~/.claude/CLAUDE.md`, but does not resolve an `@` import in it — a profile wired that way does not arrive; add its path to `instructions` in your OpenCode configuration.

**All five plugins — Antigravity, beside Claude Code.** Each plugin now installs under Antigravity too, from the same folder: Chiron 0.0.15, Kyklos 0.0.3, Kairos 0.0.5, Agora 0.0.12, Prosopon 0.0.2. Nothing changes under Claude Code, and nothing to do on your side. Under Antigravity, Chiron is carried by an always-loaded rule, so it stays present through a compaction; its grammars, injected at session start, do not — Chiron loads them again as skills when it needs them. Kairos's guardian is dispatched only: Antigravity refuses it as the agent of a session.

**Chiron 0.0.14 — no more warning at launch.** Claude Code used to tell you, at every start, that Chiron *"set this session's agent"* and that this would stop working. Chiron now arrives the same way its grammars do — at session start, before the first reply — so the warning is gone and nothing will break when the system drops that setting. Nothing to do on your side. If you set `"agent": "chiron:chiron"` yourself, it keeps working, and Chiron is not loaded twice. Installed from both channels at once, the copy that serves all now stays fully silent for the one on trial.

**Chiron 0.0.13 — the grammars are already there.** Chiron's five grammars no longer load one by one at the start of a session, in calls you could watch scroll by and the model made only in part: they are in the session's context before the first reply, every time. Nothing to do on your side. The skills stay installed, for rereading a passage. Aisthesis also became lighter — its developed text moved to its references, every principle kept in its head.

**Chiron 0.0.12 — the profile is wired, not read.** Chiron no longer reads a profile from `$HOME/.tekton/eikon/<agent>.md`. Where a filled profile lives and how it is installed now belong to Kentauros — its `EIKON.md` ships with Chiron: the profile lives wherever you keep it, in a space that belongs to you, and each harness you use loads it at every session, so Chiron receives it rather than looks for it. If you filled a profile at the old path, install it once: keep it where you like, wire each harness to it, then open a new session and ask what it knows of you.

## Two channels

Stable is published from `main` as the `tekton` marketplace; trial from `beta` as `tekton-beta`.

```
/plugin marketplace add ChristianLemer/tekton              # stable — to all
/plugin marketplace add ChristianLemer/tekton#beta         # trial — to a few
```

Both Claude Code clients take the `#ref` suffix and record the branch. Two marketplaces rather than two entries in one, because a catalogue's plugin paths are relative to its own repository.

The plugin is called `chiron` in both catalogues, and the **version is the same number on both**: a version goes to a few first, then to all once it has held. The channel is not in the number — the session card reads it from where the plugin was installed: `v0.0.11 @tekton-beta`, `v0.0.11 @tekton`.

**Under Antigravity there is no marketplace: the channel is the branch in the address.** One command per plugin — `chiron`, `kyklos`, `kairos`, `agora`, `prosopon`:

```
agy plugin install https://github.com/ChristianLemer/tekton/tree/main/<plugin>     # stable — to all
agy plugin install https://github.com/ChristianLemer/tekton/tree/beta/<plugin>     # trial — to a few
```

Installed this way, a plugin is active in every project. For one project only, copy the plugin's folder into that project's `.agents/plugins/<plugin>/` instead; its skills then answer to their bare name. **To update, run the same command again**: Antigravity announces no new version, and installing over a plugin replaces it. It keeps one copy per plugin, so the last channel installed is the one you have.

**Under OpenCode the channel is the branch in the line.** One line per plugin, in `plugins`:

```json
{ "plugins": [
  "git+https://github.com/ChristianLemer/tekton#main::path:<plugin>",
  "git+https://github.com/ChristianLemer/tekton#beta::path:<plugin>"
] }
```

The first is stable — to all; the second, trial — to a few: keep one. In `~/.config/opencode/opencode.json` the plugin is active in every project; in a project's own `opencode.json`, in that project only. A project disables a plugin installed for the user with `"-<plugin>"` in its `plugins`. **Nothing to do to update**: OpenCode follows the branch, and serves a new version at the second launch after it moves.

**Under Grok Build the channel is the head in the address.** One command per plugin:

```
grok plugin install ChristianLemer/tekton@main#<plugin> --trust     # stable — to all
grok plugin install ChristianLemer/tekton@beta#<plugin> --trust     # trial — to a few
```

Installed this way, a plugin is active at once, in every project. **To update, run `grok plugin update`** — it follows the head, whether the version number moved or not — **then, for Chiron, copy the rule again**: the one you laid down stays the old one until you do. **To change channel, uninstall, then install from the other head**: `grok plugin uninstall <plugin>` first — installing over an installed plugin is refused.

**Under Claude Code, install one channel or the other.** Should both be enabled, the one that serves all steps back in favour of the trial one, and says so at session start — but a second copy of every component still weighs on the session. Pick one.

**Maintaining the channels.** A channel only moves when a plugin's `version` changes — the Claude Code clients resolve by version, not by commit, so a push without a bump delivers nothing. Promotion is the same packages, on the other head: nothing is rebuilt between trial and stable.

## Contributing

The method texts here are packaged output. They are written in a private authoring repository and regenerated on release, so a pull request editing them would be overwritten — each package carries an inventory that says what it was rendered from.

That does not mean feedback has nowhere to go. **Open an issue.** A grammar that reads wrong, a convention that breaks in practice, a gesture that is missing — that is exactly what is worth hearing, and it goes back to the piece it concerns.

## A personal project

Built on my own time, at home, out of my own curiosity. Nothing here belongs to any employer and nothing here is anyone's product. Published because a method kept private helps one person, and this one may help a few more.

MIT — see [LICENSE](LICENSE). Use it, fork it, ship it; keep the copyright notice so people can trace where it came from.

---

*τέκτων — the craftsman. The one who builds.*
