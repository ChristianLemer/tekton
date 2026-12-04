# Antigravity plugins

*What a piece of the corpus becomes when the target system is an Antigravity plugin — and every fact of that system that constrains how a unit is composed, numbered, put into service and compared.*

> **Facts of the system only, each with its regime.** *Measured* means seen on an installation: the command `agy`, versions 1.5.19 then 1.5.22 — the second pass redid the measures of the first — in an isolated personal folder, with probe plugins; then 1.5.24, on units this tooling packaged. None was redone from another system, except the cohabitation of the two manifests. A later version is named where a fact was measured on it. *Read* means taken from the system's documentation and not yet seen. **Not measured at all:** the application and the IDE. Everything below holds for the command; that hooks work on every surface is *read*. A fact that changes is corrected here; a new measure is added here. The script and the handler that render and validate for this system live beside this file in the Agora deliverable; they are described, never reproduced.

The nine sections answer the same nine questions as every file in `SYSTEMS/`, in the same order, so that PACKAGE and DEPLOY know where to read.

---

## The unit

**The unit is a plugin: one directory, installed as a whole.** Its manifest is `.antigravity-plugin/plugin.json`. The system also accepts `plugin.json` at the unit's root; the hidden one comes first (measured).

**The unit is the same directory another system reads.** A unit that targets several systems carries them in one folder, its skills written once. This system writes only its own files there, and touches nothing else:

| Path in the unit | What the system does with it |
|---|---|
| `.antigravity-plugin/plugin.json` | the manifest — name, version, description, author; its schema is strict: an unknown key is refused, and `extensions` takes whatever is free (measured) |
| `hooks.json` | the hooks the unit registers — each top-level key names a group; under it, `SessionStart` takes a flat list of commands, each an object `type` · `command` · `timeout`; a bare string is refused and the whole file skipped (measured, the last on 1.5.24) |
| `rules/AGENTS.md` | a rule always loaded, with no frontmatter. Any other file of `rules/` needs a frontmatter saying when it loads; without one the validator refuses it and the session ignores it (measured) |
| `skills/<name>/SKILL.md` | one skill per folder — the same file, at the same place, as for the other system |
| `agents/<name>.md` | an agent; two keys of its frontmatter say what it may be (see *Rendering of natures*) |
| `antigravity/` | the carrier's start-up code, invoked by the command of `hooks.json` — a folder of this system's own, which the system ignores and its strict validator lets pass (measured on 1.5.24); not the folder where another system keeps its handler, so that either is removed without the other |

**The manifest of its own is not an option.** Facing two manifests, the system installs by its own, without its converter (measured). Without one, a unit made for Claude Code is installed through the converter, which renders skills and agents and only part of the hooks: hooks declared *inside the other system's manifest* are dropped without a word; hooks in `hooks/hooks.json` are converted, and the installation says so (measured). A carrier installed that way arrives amputated, and nothing signals it.

**Installation is one folder per name** — `~/.gemini/config/plugins/<unit>/`. No catalog and no version in the path: two copies of the same unit cannot coexist. The registry keeps the name, the source, the date and the components — neither the version, nor the address, nor the head (measured).

**No catalog of ours.** A unit is installed from a directory, or from an address of the form `<repository>/tree/<head>/<unit>`: the system takes that subfolder on that head (measured). The command knows the form `<unit>@<catalog>` and its validator accepts a catalog file, but only the catalogs the system hosts are documented; one held by a third party was not tried (read). **A channel is a head of the destination**; here it is reached through the unit's address, and no file names it.

**Installed, a unit is active in every project of the user.** Its activation is a user setting, common to all projects (read and measured). A persona carried by a rule is therefore present everywhere, not only where it is wanted. What a project can and cannot do about it is in *The threshold*.

**The shapes of a unit** — method, method and its guardian, carrier — are read in its composition, the same for every system. What each becomes here is the next section.

---

## Rendering of natures

| Nature | Becomes | Composed of |
|---|---|---|
| **grammar**, **method** | one skill `skills/<name>/` | the skill the unit already carries — same folder, same `SKILL.md`, same files beside it. Nothing more to produce |
| **persona that holds the main thread** | a rule always loaded, `rules/AGENTS.md`, and a `SessionStart` hook | the rule carries its essence and its conduct — what must hold for the whole session; the hook injects the grammars it carries — what may be present at start only |
| **guardian of a method** | an agent, dispatchable only | the agent file the unit already carries, with one line more in its frontmatter: `mainAgent: false` |

**Why the rule.** A rule is the one place that survives compaction and is read again from disk at every turn (measured — see *Limits*); what a hook injects is summarised away, and the hook does not run again. Essence and conduct in the rule make the persona present from installation, with no gesture of the user, added to the system's identity rather than replacing it — measured on 1.5.24, on a packaged unit: the persona presents itself under its name and signs from the first message, and still does after a compaction, conducted in interactive mode.

**Why not an agent to choose.** An agent is never taken by default: without the user's choice, the session keeps the system's identity, and `mainAgent` only offers the agent. Chosen, its body replaces the default prompt, the rules staying loaded beside it (measured). And nothing tells a hook which agent holds the session — neither its input nor its environment (measured). An essence cannot be both in an agent and in a rule: whoever chose the agent would receive it twice.

**What an agent file says of itself.** Two keys of its frontmatter, both true by default (measured):

| Key | Set to `false` |
|---|---|
| `mainAgent` | the agent can no longer be chosen to hold the session |
| `subagent` | the agent can no longer be dispatched |

With both false the agent is neither — refused as the session's agent and refused at dispatch (measured on 1.5.24); unknown tool names in its frontmatter then stop making anything fail; the system still counts it as an installed agent in its lists (measured).

**The agent file of a main-thread persona stays in the unit, for the other system, and this one must do nothing with it.** It receives two lines: `mainAgent: false`, so that the essence does not arrive twice, and `subagent: false`, because a persona that holds the main thread is not dispatched — whoever wants it in a thread apart opens a session, where it arrives whole. This is the one case of a file both systems read carrying keys of one: Claude Code ignores both lines — its strict validator passes and it still lists the agent (measured on its side).

**The guardian is dispatched, and here the system executes it.** `mainAgent: false` withholds it from the session's choice — a guarantee this system gives and the other does not. Measured on 1.5.24, on a packaged unit: offered among the subagents, a real dispatch completes in a conversation of its own, and it is refused as the session's agent.

**The marks a persona and a guardian carry** are those of `claude-code.md`, beside this file: the same title, the same first `## `, the same `ACTIVATION.md` and `GUARDIAN.md`. This system asks for none of its own.

**What has no place in this system:**

- everything that has none in the other — the workshop, the presentation, the deliverable's README;
- a persona rendered as the session's agent;
- a line shown to the user at start — a hook can show nothing (*Limits*);
- any hook event other than `SessionStart` — none is used;
- anything of `.claude/` — the system reads none of it (*The threshold*).

---

## Metadata

| Key | File | Derives from | Regime |
|---|---|---|---|
| `name` | `.antigravity-plugin/plugin.json` | the unit's name, as the instance declares it | from the instance |
| `version` | `.antigravity-plugin/plugin.json` | nothing upstream — decided at the gate; the same number as in the unit's other manifest (*The number*) | decided |
| `description` | `.antigravity-plugin/plugin.json` | the same reading as for the other system | from the readings file |
| `author` | `.antigravity-plugin/plugin.json` | the owner of the destination, constant across its units | from the readings file |
| `extensions` | `.antigravity-plugin/plugin.json` | what the system does not know and the unit still says — a persona's glyph | from the readings file |
| `name:`, `description:` | `SKILL.md` | already written with the skill: the system takes a name within 64 characters and a description within 1 024 (read) | nothing derived here |
| `mainAgent:`, `subagent:` | `agents/<name>.md` | the shape of the unit — a main-thread persona gets both false, a guardian the first | generated |

**What this system reads in the readings file.** The corpus keeps one, `readings.json`, beside its instance; its form is in [the method's detail](../references/method.md). This system reads there `owner`, each unit's `description` and `glyph`, and what presents a unit when the corpus keeps it — a unit's `title`, rendered as `displayName`, and its `keywords`; `repository`, rendered as `homepage` and `repository`; `license` (accepted by the strict validator, measured on 1.5.24). The validator also accepts `logo` and `suggestedPrompts`; they ask for content no piece carries yet, and are not rendered. It has no key of its own, and ignores what is kept there for a catalog.

---

## Declared transformations

What the rendering adds to the unit, and nothing else. Each one is replayable by a rule and verifiable by a comparison.

| # | Transformation | Replay | Verify |
|---|---|---|---|
| 1 | **Nothing for a skill** — the rendering is the other system's, byte for byte | — | the skill is the one file both read |
| 2 | **Manifest generated** from what the common script resolved of the unit, and the readings | regenerate | regenerate and diff: zero lines |
| 3 | **`hooks.json` generated** for a carrier whose composition injects its grammars — one group named after the unit, one `SessionStart` command, run from the unit's folder, with its timeout; the command names the grammars to inject, in the reading order, so that the handler reads no file another system wrote. A carrier that injects nothing registers no hook: its grammars stay skills, and it does not say a move to a new number either, which goes through the hook | regenerate | regenerate and diff: zero lines |
| 4 | **Rule assembled** from the persona — its essence, a rule `---`, then its conduct, cut at the same marks as for the other system | assemble | each half equals its source from its first body heading onward |
| 5 | **Two lines added to a persona's agent file, one to a guardian's** — `mainAgent: false`, `subagent: false` | add | the file minus those lines equals the one rendered for the other system |

**One command is enough.** The ceiling of an injection holds per element, not per hook: one handler emits a first element that says what follows — and that it will not survive compaction —, then one element per grammar, in the reading order, each whole (*Limits*).

**And nothing else.** No body is rewritten: the rule says what the persona's documents say, under the persona's title and the address derived from its subtitle — as for the other system —, and the skills are not touched.

---

## Limits

**A rule is cut at 24 000 bytes**, at a line end, with a truncation note — measured on a project's `AGENTS.md`; read for a unit's rule. PACKAGE measures the assembled rule and stops when it passes.

**Rules always loaded share a budget.** When it is exceeded, the largest are no longer loaded: each becomes one line pointing to its file, to read at need; the smallest stay whole (measured). A rule whose frontmatter carries a description leaves its path and that description; `rules/AGENTS.md`, which has no frontmatter, leaves its path alone (measured). The budget is 20 000 tokens, and the rules of units count in it with the user's and the project's (read). A unit's rule must therefore stay small: too large, it is replaced by a pointer, and it is the persona that disappears — without a word saying what the pointer held.

**A rule survives compaction, and is read from disk at every turn.** Modified between two turns, the new version is what the model sees, even in a resumed conversation (measured).

**What a hook injects is lost at compaction.** The system summarises it like an ordinary turn (measured). The summary may keep an instruction the injection carried: a model whose first element told it to load its grammars again after compaction did so by itself at the next turn — measured once, on 1.5.24; it is the model's summary, not a rule of the system. **Compaction is commanded in interactive mode only**: outside it, `/compact` goes to the model as ordinary text (measured on 1.5.24). A grammar injected is there at start, not for the whole session. Accepted: the skill stays in the unit to reread it, and the grammars do not go into the rule, which would grow until it is evicted — and the persona with it.

**The hook runs once.** At the birth of a conversation, never when one is resumed (measured).

**An injected element is cut at 48 908 bytes**; past it, the system truncates and adds a note the model sees. The ceiling holds per element, not per hook: three elements of 35 000 characters emitted by one hook arrive whole (measured). Each grammar goes whole in its own element; none is split.

**The output of a hook** is one JSON object carrying a list `injectSteps`; each element is a `systemMessage` for the model, on two levels — `{"injectSteps":[{"systemMessage":{"systemMessage":"…"}}]}` — and each reaches the model as a step of its own, byte for byte (measured; the exact form on 1.5.24).

**Nothing is shown to the user from a hook.** The documentation describes `metadata.user_markdown`. On 1.5.22, any value in `metadata` makes the hook fail from inside, and **everything it injected is lost** — nothing on screen, nothing to the model. Only an empty `metadata` passes (measured). The handler leaves `metadata` empty, always; the activation line the other system shows has no equivalent here.

**A hook that fails is ignored, and nobody sees it.** The session goes on, the following hooks run, the user gets no sign; the error is written only in the command's log — measured outside interactive mode. Nothing that must be guaranteed rests on the hook alone.

**What a hook receives.** Standard input carries nine keys — `artifactDirectoryPath`, `conversationId`, `cwd`, `hookEventName`, `lastUserInput`, `modelName`, `rootConversationId`, `transcriptPath`, `workspacePaths`; version 1.5.19 carried eight, without `rootConversationId` (measured). The list moves from one version to the next: the handler reads only the keys it needs and ignores the others. The hook runs in the unit's folder and receives `PLUGIN_ROOT` and `PLUGIN_DATA` (measured).

**A unit keeps data from one session to the next.** `PLUGIN_DATA` is one folder per installed unit, common to all conversations; it survives reinstallation, a change of number and uninstallation. A unit placed by hand in a project's `.agents/plugins/` receives none (measured).

**A skill's description: 1 024 characters; its name: 64** (read, on the system's page for building a plugin). PACKAGE measures the description for this system.

**The validator resolves nothing.** In an agent file, a skill that cannot be found or an unknown key makes it say nothing, and the agent starts. And it lets through what launch refuses: an agent file naming, under `tools:`, a tool the system does not know is validated, then the agent fails at start (measured). A validated unit is not a unit that starts.

**What PACKAGE reports for this system:** the description of each skill, the rule of a persona, and each injected element, against the ceilings above.

---

## The number

**One place for this system: `version` in `.antigravity-plugin/plugin.json` — and the same number as in the unit's other manifest.** The unit has one number, whatever the system; PACKAGE stops when the two differ.

**The number is not a cache key here.** Reinstalling overwrites, even at an unchanged number (measured). The number is still what tells two contents apart: the list of plugins shows it, read from the manifest (measured).

**Nobody is told of a new version.** Automatic update holds only for the catalog the system hosts itself; the command has no update action (read).

**The last number seen is kept in `PLUGIN_DATA`.** It is what lets the handler say a move once, at the first session on a new number — to the model, in what the hook injects: nothing can be shown to the user (*Limits*).

---

## The gate

**The destination is the same.** One head per channel; the unit is the same folder for both systems, and the transport does not change — the common `deploy.nu`, beside this file's folder.

**How a consumer reads it.** By the unit's address on a head — `<repository>/tree/<head>/<unit>`. Whoever installs chooses the head in the address, and the system forgets it: neither the install path nor the registry says which head a unit came from (measured). The channel cannot be read after installation.

**"Served to all" says what the head offers, not what each one has** — nobody is told of a version. The home page says how to reinstall.

**A unit that serves the corpus itself** is installed as project skills: each skill in `.agents/skills/<skill>/`, at the root of the repository that holds the corpus — every `.agents/` between where a session starts and that root is read (*The threshold*). The skill carries its bare name there. As under the other system, that place takes skills and nothing else.

**The home page says how to install**, for oneself — the unit active everywhere — or for one project only — the unit's folder copied into that project's `.agents/plugins/`; and how to hide a unit in a project. What the user does next is theirs.

**What precedes putting into service, in order:**

| Step | Gesture | Check |
|---|---|---|
| 1 | PACKAGE | `agy plugin validate --strict <unit>` exits clean, with no warning — beside the other system's validator, on the same folder. Both strict validators pass on a unit carrying two manifests, `hooks.json` and `rules/` (measured on both sides). The validator also prints notes — a unit without a logo shows a generic icon; a note is neither an error nor a warning, and is not this gate (measured on 1.5.24) |
| 2 | PACKAGE | the two manifests carry the same number; the rule is under its ceiling |
| 3 | a session, in an isolated personal folder | the persona is there at the first message, presents itself under its name rather than the system's, and still does after compaction; it is offered neither as the session's agent nor as a subagent; the guardian of a method lets itself be dispatched |
| 4 | DEPLOY | as for every system — the working copy, the comparison, the number, the transport |

Step 3 is part of the gate because of what the validator does not see. It is run from this system: an agent running under it conducts the trial and reports.

**One script and one handler, beside this file.** `antigravity/package.nu` is this system's part of PACKAGE: called by the common `package.nu` for each unit that targets this system — once the unit, its skills and its agent files are written —, it adds the manifest, `hooks.json`, a persona's rule and the lines of the agent files, gives its section of the unit's inventory — what this system does with the unit, and its limits: what is lost at compaction, nothing shown to the user, a project's copy hiding the user's —, runs the validator, and reports the ceilings. It writes only its own files. It answers the common `deploy.nu` too: no catalog for a head, and where project skills go. `antigravity/hooks-handlers/` holds the start-up code of a carrier, copied into the unit's `antigravity/`.

---

## The comparison

**Nothing of its own.** The files of this system are regenerated like the others and compare the same way — apparatus against destination.

---

## The threshold

*How the system enters a piece of the corpus.*

**What the system reads when started in a piece:**

- **Instructions go up, and only up.** Started in a subfolder, the system loads the `AGENTS.md` of the current folder and of the folders above it, up to the repository root, without duplicates. It loads neither a sibling folder's nor a subfolder's below — even when the agent reads a file there (measured). Crossing a threshold downward is reading it.
- **An `AGENTS.md` is cut at 24 000 bytes**, at a line end, with a truncation note (measured).
- **It reads nothing of `.claude/`** — neither project skills in `.claude/skills/`, nor the shared settings `.claude/settings.json`, hooks included (measured).
- **Project skills sit under `.agents/`** — in `.agents/skills/<skill>/SKILL.md`, or through a file `.agents/skills.json` listing folders to scan one level deep. Every `.agents/` between the current folder and the repository root is read (measured).
- **`.agents/` carries more than skills**: agents (`.agents/agents/`), hooks (`.agents/hooks.json`), rules (`.agents/rules/`) and whole units (`.agents/plugins/<unit>/`) are read there too (measured).

**The name of a skill depends on where it comes from.** A project skill carries its bare name and is called by it. A unit's skill carries `<unit>:<skill>` in the list shown to the user, and only that full name calls it; the bare name, typed as a command, goes to the model as ordinary text. The model sees the skill under its bare name in its own list, with the path of its file, which carries the unit's name. **An instruction naming `<unit>:<skill>` makes it open the right one**, even when two units carry a skill of the same name — measured once, on 1.5.24; it is the model reading the path, not a rule of the system. The instructions already written for the other system serve both as they are.

**What a project can do about a unit:**

| | |
|---|---|
| **designate an installed unit** | no — `.agents/plugins.json` names a unit only by a path: a name loads nothing, a path leaving the repository is refused, a repository address is ignored. Nothing in a project re-enables a unit disabled elsewhere (measured on 1.5.24) |
| **hide an installed unit** | yes, by its name — `{"exclude": ["<unit>"]}` in `.agents/plugins.json` takes away its skills and its hooks (measured on 1.5.24) |
| **contain a unit** | yes — copied into `.agents/plugins/<unit>/`, it is active there only; it then has no `PLUGIN_DATA`, and its skills lose their prefix (measured) |
| **contain a unit the user also installed** | the project's copy hides the user's: its rule, its hook and its skills load once, from it — nothing arrives twice, and nothing says so (measured on 1.5.24). No guard is needed in the handler; the project's copy, having no `PLUGIN_DATA`, does not say a move to a new number |

**The executable form of a declared method.** A piece carries nothing more for this system: its README and its `AGENTS.md` — which says which skill to load, `<unit>:<skill>` — are enough. What makes the unit available has no form in a piece: a project cannot designate an installed unit, only hide one. The unit is installed by whoever works, for themselves, and serves in all their pieces.

**What QUALIFY reads here:** that the declared method and the named skill agree. There is no third place.

---

## Not measured yet

Kept here so that silence is not read as a fact:

- a real dispatch, under the other system, of an agent whose frontmatter carries `mainAgent` and `subagent` — its validator and its list of agents tolerate them;
- what the other system does, in session, with a `hooks.json` and a `rules/` at the unit's root — its validator ignores them;
- the ceiling of an installed unit's rule, and its share of the budget: measured only on a unit placed in a project;
- what becomes of an opened skill after a compaction;
- where the agent may write, and what asks for confirmation;
- the place of an orchestration in the unit: where the model finds it without being told;
- what the interface shows of `displayName`, `keywords`, `logo`, `suggestedPrompts` — only the validator was asked;
- hooks in interactive mode — only compaction was conducted there;
- the hold of the rule over a long real session, with a real project's rules beside it;
- all of it in the application and the IDE.

---

*One system, nine questions. A fact of this system is verified on an installation, never deduced from the system's silence.*
