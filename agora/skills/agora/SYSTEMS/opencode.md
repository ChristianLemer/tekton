# OpenCode plugins

*What a piece of the corpus becomes when the target system is an OpenCode plugin — and every fact of that system that constrains how a unit is composed, numbered, put into service and compared.*

> **Facts of the system only, each with its regime.** *Measured* means seen on an installation: the command `opencode`, version 2.4.4, started outside any workshop, in an empty repository, with a free model of the system. The instrument is the request itself: a probe plugin writes to disk what the system sends to the model — system prompt, messages, tools — and, for the last measures, the body of the HTTP request. What is said measured was read there, or in what the system loaded, never only in the model's answer. The last pass was made on units this tooling packaged — a carrier, a method, a method and its guardian. *Read* means taken from the system's documentation and not yet seen. One trial in the interactive interface was conducted by a user, on those units, with another free model of the system: nothing differed there, with no point-by-point record. **Not measured at all:** the desktop application. That trial apart, everything below holds for `opencode run`, with a server private to the command, and for the trial's model. A fact that changes is corrected here; a new measure is added here. The script, the code and the check that render and verify for this system live beside this file in the Agora deliverable; they are described, never reproduced.

The nine sections answer the same nine questions as every file in `SYSTEMS/`, in the same order, so that PACKAGE and DEPLOY know where to read.

---

## The unit

**The unit is a plugin, and under this system a plugin is code.** JavaScript or TypeScript, exporting by default `{ id, setup(ctx) }` (measured). There is no declarative manifest, no hooks file, no folder of rules: whatever a unit gives, its code gives. That code is the same for every unit — it reads, when it runs, the files the unit already carries. PACKAGE writes no code per unit; it carries one, constant.

**The unit is the same directory the other systems read.** A unit that targets several systems carries them in one folder, its skills written once. This system writes only its own files there, and touches nothing else:

| Path in the unit | What it is |
|---|---|
| `package.json` | what an installation from a repository asks for: the unit's name, its number, the entry point under `exports` (read; measured for the installation). It carries **no `type`**: that key would make modules of every `.js` file of the unit, and the start-up code other systems keep there would stop running (measured: their validators still pass, their handlers fail) |
| `opencode/plugin.mjs` | the code — a module by its extension, with no dependency |
| `opencode/unit.json` | what the code reads of the unit: its name, number and shape, its skills, the grammars to add, the guardian to register |
| `opencode/persona.md` | for a carrier: its essence and its conduct, assembled |
| `skills/<name>/SKILL.md`, `agents/<name>.md` | what the common part wrote for every system — read by the code, not by the system |

**Nothing depends on a path the system reads by itself.** Removing `package.json` and `opencode/` removes this system, and nothing else. The strict validators of the other systems pass on the unit so augmented (measured).

**No catalog of ours.** A unit is installed by its address: a subfolder, on a head of the destination — `git+<address>#<head>::path:<unit>`, in the `plugins` array of a configuration (measured, from a local repository holding packaged units: the whole subfolder arrives, skills included; and, after the units were put into service, from a destination's public address, `git+https://<address>#<head>::path:<unit>` — two packaged units taken on the trial head, the carrier present at the first message under its number). **A channel is a head of the destination**; here it is in the line that installs.

**The installation goes into a cache of the user**, not into the project (measured).

**Named in the user's configuration, a unit is active in all their projects; named in a project's `opencode.json`, it is named there only** — it loads there (measured); a project's configuration holds for that project alone (read; not measured from another project). A project can also disable a plugin by its identifier, `-<id>` in `plugins` (read).

**The shapes of a unit** — method, method and its guardian, carrier — are read in its composition, the same for every system. What each becomes here is the next section.

---

## Rendering of natures

| Nature | Becomes | Composed of |
|---|---|---|
| **grammar**, **method** | one skill, registered by the code as `<unit>:<skill>` | the skill the unit already carries — same folder, same `SKILL.md`; its description from the frontmatter, its body as content, its path as the file's; its name is the prefixed identifier — the system reads a name as a label only (read) |
| **persona that holds the main thread** | parts added to the system prompt, at every request | its essence and its conduct, then — when the composition injects them — the grammars it carries, each whole, in the reading order |
| **guardian of a method** | an agent in mode `subagent`, registered by the code | the agent file the unit already carries: its description, and its body as the agent's prompt |

**Why the prefixed name.** A plugin can add a skill, and the identifier may carry a colon: `<unit>:<skill>` is accepted, listed as such, and the `skill` tool loads it under that name (measured). It is the name the other systems show, and the one a piece's instructions write.

**Why the system prompt.** A hook receives the whole request before it is sent — `system`, `messages`, `tools` (measured) — and what it changes holds for that sending only (read). A part added to `system` reaches the model, and the persona presents itself under its name from the first reply, the system's own prompt staying in place (measured, on a packaged unit). The system prompt is rebuilt at every request: after a compaction the persona is still there, and so are its grammars, with nothing to put back (measured — in the summary request and in the one that follows). The request kinds each have their hook — `context` and `compaction` (measured), `generate` and `title` (read); the code registers on the first three.

**Why not an agent.** A plugin can create a `primary` agent and make it the default, and the persona holds (measured). But an agent's prompt **replaces** the system's base prompt; the default agent is a setting of the user, which a unit would take from them; and two units taking it would dispute it.

**Not in a delegated session.** A delegated session is a child session: it carries `parentID` and its own agent, and the request hooks run for it too — what a plugin adds to `system`, the dispatched agent receives and obeys (measured). The code reads `parentID` and abstains (measured both ways): a persona that holds the main thread is not dispatched. In doubt it abstains too — a session whose mother it cannot read receives nothing.

**The guardian is dispatched.** Registered in mode `subagent`, it is offered by the `subagent` tool; a real dispatch completes in a session of its own, with the guardian's body as system prompt and nothing of a persona (measured on a packaged unit).

**The agent file of a main-thread persona stays in the unit, for the other systems; this one does nothing with it.**

**The marks a persona and a guardian carry** are those of `claude-code.md`, beside this file. This system asks for none of its own.

**What has no place in this system:**

- everything that has none in the others — the workshop, the presentation, the deliverable's README;
- an instruction entry (`session.instructions.entry`): set during the first request, it misses that one, then arrives as a message of role `system` in the middle of the conversation (measured);
- a text placed in the first message: it disappears at compaction and would have to be put back (measured);
- the tools an agent file names for another system — their names are not this one's;
- anything of `.claude/settings.json` — the system reads none of it (*The threshold*).

---

## Metadata

| Key | File | Derives from | Regime |
|---|---|---|---|
| `name` | `package.json` | the unit's name, as the instance declares it; it is also the plugin's identifier | from the instance |
| `version` | `package.json` | nothing upstream — decided at the gate; the same number as in the unit's other manifests (*The number*) | decided |
| `description` | `package.json` | the same reading as for the other systems | from the readings file |
| `exports` | `package.json` | the entry point, constant | generated |
| `author`, `license`, `repository`, `homepage`, `keywords` | `package.json` | the owner of the destination, and what presents a unit when the corpus keeps it | from the readings file |
| `description:` | `SKILL.md` | already written with the skill, and read by the code; the `name:` beside it is not taken — the code gives the prefixed identifier. The system imposes neither a pattern nor a ceiling (read) | nothing derived here |

**What this system reads in the readings file.** The corpus keeps one, `readings.json`, beside its instance; its form is in [the method's detail](../references/method.md). This system reads there what the others read. It has no key of its own.

---

## Declared transformations

What the rendering adds to the unit, and nothing else. Each one is replayable by a rule and verifiable by a comparison.

| # | Transformation | Replay | Verify |
|---|---|---|---|
| 1 | **Nothing for a skill** — the rendering is the other systems', byte for byte; the prefixed identifier is given when the code runs, not written in a file | — | the skill is the one file all read |
| 2 | **`package.json` generated** from what the common script resolved of the unit, and the readings | regenerate | regenerate and diff: zero lines |
| 3 | **`opencode/plugin.mjs` copied**, as-is, from this system's part of the tooling | copy | equal to its source; the same file in every unit |
| 4 | **`opencode/unit.json` generated** — name, number, shape, skills; for a carrier the grammars to add, in the reading order, or none when its composition injects nothing; for a guardian its name | regenerate | regenerate and diff: zero lines |
| 5 | **`opencode/persona.md` assembled** for a carrier — its essence, a rule `---`, then its conduct, cut at the same marks as for the other systems | assemble | each half equals its source from its first body heading onward |

**The code reads no file another system wrote for itself.** The persona is assembled again for this system, from the same texts, rather than read where another system keeps it: either is removed without the other.

**And nothing else.** No body is rewritten, and no file of another system is touched.

---

## Limits

**No ceiling is documented**, neither for a part of the system prompt nor for a skill (read; not measured). PACKAGE reports the size of what a carrier adds to the system prompt, and stops on no threshold.

**What is added to the system prompt is sent at every request.** A carrier that injects its grammars pays them at every turn, where the provider keeps no prefix in cache. Accepted, for what it gives: grammars that survive compaction.

**The system prompt leaves as one message of role `system`**, its parts put end to end — measured in the body of the HTTP request, for the `chat/completions` protocol; not measured for the others. Adding parts does not multiply the messages of that role.

**An error thrown in a transformation disables the whole plugin, hooks included** (read, in the plugin of a publisher that guards against it; not measured — nor what the user sees of it). Every registration and every hook of the code has its own guard: a skill refused takes away that skill only, and a unit whose `opencode/unit.json` cannot be read registers nothing without throwing.

**The plugin interface is that of a version.** The code checks that what it calls exists, and abstains otherwise.

**A plugin keeps data from one launch to the next**, in a storage scoped to it (read). A carrier's code keeps there the last number seen.

**There is no validator** (measured: the system's `plugin` command lists, adds, checks for updates, updates and removes — nothing more). See *The gate*.

**What PACKAGE reports for this system:** for a carrier, the bytes its persona and its grammars add to the system prompt.

---

## The number

**One place for this system: `version` in `package.json` — and the same number as in the unit's other manifests.** The unit has one number, whatever the system; PACKAGE stops when they differ. `opencode/unit.json` repeats it for the code; the loading check stops when the two disagree.

**The number does not trigger an update: the head that moves does.** A unit that follows a head updates by itself, one launch late — at launch the system serves the cached copy and installs the new one in the background; the next launch serves it (measured). It also checks every 24 hours; an exact version, a tag or a full commit stay frozen (read).

**The last number seen is kept in the plugin's storage, for a carrier.** It lets the code say a move once, to the model, in the system prompt of the launch that first sees a new number. A unit without a persona adds nothing to the system prompt: it says no move, and keeps nothing.

---

## The gate

**The destination is the same.** One head per channel; the unit is the same folder for every system, and the transport does not change — the common `deploy.nu`, beside this file's folder.

**How a consumer reads it.** By one line, `git+<address of the destination>#<head>::path:<unit>`, in the `plugins` array of their configuration — the user's, or a project's. The channel can be read after installation: the head is in the line. Changing channel is changing the line.

**"Served to all" says what the head offers**; each one has it one launch later, without doing anything.

**A unit that serves the corpus itself** is installed as project skills: each skill in `.opencode/skills/<skill>/`, at the root of the repository that holds the corpus. The skill carries its bare name there. This system also reads the project-skill folders of two other systems (*The threshold*): a skill they received is seen a second time, under the same name and the same content.

**The home page says how to install**, for oneself or for one project, and how to disable a unit in a project. It also says what this system does not do with a profile imported by `@` in another system's instructions (*The threshold*).

**What precedes putting into service, in order:**

| Step | Gesture | Check |
|---|---|---|
| 1 | PACKAGE | the strict validators of the other systems the unit targets pass on the augmented unit |
| 2 | PACKAGE | the loading check: the unit's code is loaded outside the system, against a context that only records; it stops when the code throws, when a skill of the unit is not registered under its prefixed name, when a guardian is not registered as a subagent, when a carrier adds nothing to the system prompt, adds it twice, adds it to a delegated session or to one whose mother cannot be read, when the code differs from its source, or when `package.json` carries a `type`. Mechanical — no network, no model; it asks for `node`, as the start-up code of other systems does |
| 3 | PACKAGE | every manifest carries the same number |
| 4 | a session, in an empty repository outside the workshop, the unit named as a local folder | read in the request: the skills are listed as `<unit>:<skill>`, and one loads under that name; a carrier's essence, conduct and grammars are in the system prompt at the first message, the persona presents itself under its name and signs, and still does after a compaction; a delegated session receives nothing of the persona; the guardian of a method lets itself be dispatched. Then the installation by the line, from a head |
| 5 | DEPLOY | as for every system — the working copy, the comparison, the number, the transport |

Step 4 is the gate, because this system has no validator: a unit that loads is known as such only by loading it. It is conducted outside the interface, compaction included — a plugin can command one (measured).

**One script, one code and one check, beside this file.** `opencode/package.nu` is this system's part of PACKAGE: called by the common `package.nu` for each unit that targets this system — once the unit, its skills and its agent files are written —, it adds `package.json` and the folder `opencode/`, gives its section of the unit's inventory, runs the loading check where another part runs a validator, and reports what a carrier adds to the system prompt. It writes only its own files. It answers the common `deploy.nu` too: no catalog for a head, and where project skills go. `opencode/plugin/` holds the code every unit carries; `opencode/check.mjs`, the loading check.

---

## The comparison

**Nothing of its own.** The files of this system are regenerated like the others and compare the same way — apparatus against destination.

---

## The threshold

*How the system enters a piece of the corpus.*

**What the system reads when started in a piece:**

- **Instructions go up**: every `AGENTS.md` from the current folder to the project's root is loaded at start, into the system prompt (measured). They are put end to end, and no ceiling is documented (read).
- **Settings** are read in the user's configuration folder and in the project's `.opencode/` (measured).
- **They come down at reading**: an `AGENTS.md` below the current folder is not loaded at start; it arrives when the agent reads a file of its folder, as a `user` message marked as an instruction (measured). Crossing a threshold downward is reading there.
- **A `CLAUDE.md` is read in place of an `AGENTS.md`**, in a folder that has none (measured). Without a global `AGENTS.md` of its own, the system reads the user's `CLAUDE.md` of another system — and **does not resolve an `@` import in it**: the line reaches the model as it is, and the file it names is not loaded (measured). A profile imported that way does not arrive; wiring it is the user's, in their configuration.
- **Project skills** are read under `.opencode/skills/`, `.claude/skills/` and `.agents/skills/`; a skill there carries the bare name of its folder (measured).
- **It reads nothing of `.claude/settings.json`**: the units it activates for another system are not seen (measured).

**The name of a skill.** A unit's skill is `<unit>:<skill>`, because its code registers it so; a project skill carries its bare name. **An instruction naming `<unit>:<skill>` loads the right one when the unit is installed** (measured). Without the unit, it fails under that name as under the bare one, with the same message (measured, from a session started in a workshop). The instructions already written for the other systems serve this one as they are.

**What a project can do about a unit:**

| | |
|---|---|
| **designate a unit** | yes — the installation line, in the project's `opencode.json`: the unit loads there (measured), and is named there only (read) |
| **disable a unit** | yes, by its identifier — `-<unit>` in `plugins` (read) |
| **contain a unit** | not rendered — a plugin placed in `.opencode/plugins/` is discovered (measured), but the unit is not copied there |

**The executable form of a declared method.** A piece's README and its `AGENTS.md` — which says which skill to load, `<unit>:<skill>` — are enough for the agent. What makes the unit available has a form in a project under this system: the installation line. This tooling writes none; it is the project's.

**What QUALIFY reads here:** that the declared method, the named skill, and the unit a project names agree.

---

## Not measured yet

Kept here so that silence is not read as a fact:

- the hold of a unit under another model than the trial's — first a model on which a publisher reports that a system prompt in several system messages breaks;
- the other provider protocols: whether the system prompt leaves as one message there too;
- the real weight of a carrier that injects its grammars: cost per turn, effect on the provider's cache;
- a persona disowned by the model — seen once, with a probe plugin readable in the project: a dispatched agent found the added text in the folder, called it injected, and the mother session dropped the persona; not seen with a unit installed outside the project;
- the plugin's storage from one launch to the next, across a reinstallation and a change of number, and the move said once;
- an error in the code: what the user sees of it, and what stays of the unit;
- where the line of a piece lives: a configuration in a folder between the launch folder and the project's root;
- two units that are both carriers, in one session;
- where the agent may write, and what asks for confirmation;
- all of it in the desktop application; and, point by point, in the interactive interface, where one overall trial was conducted.

---

*One system, nine questions. A fact of this system is verified on an installation, never deduced from the system's silence.*
