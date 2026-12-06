# Grok Build plugins

*What a piece of the corpus becomes when the target system is a Grok Build plugin — and every fact of that system that constrains how a unit is composed, numbered, put into service and compared.*

> **Facts of the system only, each with its regime.** *Measured* means seen on an installation: the command `grok`, version 1.0.100, with the model the system served, conducted from another system. Four instruments: `grok inspect`, which says what the system discovers for a folder; turns outside the interface (`grok -p`), where the model reports what it received; a personal folder of the system moved to an empty place, without authentication, for everything that asks for no model — validation, installation, inventory, update — said *in an isolated folder*; and an interactive session conducted in a detached terminal, compaction included. Two interactive sessions of a user were reread in what the system keeps of them — said *seen in a user's session*. Units packaged for other systems, a carrier and a method, were installed by the system — said *on an installed unit*. A last pass was made on version 1.0.104, in an isolated folder, on units this tooling packaged with their own manifest — a carrier, a method, a method and its guardian: it is named where a fact was measured on it. *Read* means taken from the system's code or from the documentation it installs, and not yet seen: **the public code stops at version 1.0.45**, and what is read there was cross-checked with the documentation of 1.0.100, no more. On version 1.0.104, two turns of the model and an interactive session were also conducted at a user's, the assembled rule laid down and a method with its guardian installed. A fact that changes is corrected here; a new measure is added here. The script that renders and validates for this system lives beside this file in the Agora deliverable; it is described, never reproduced.

The nine sections answer the same nine questions as every file in `SYSTEMS/`, in the same order, so that PACKAGE and DEPLOY know where to read.

> **Nothing here rests on what this system reads of another.** It reads in place what Claude Code installed for the user (*The threshold*). That is a fact of the machine of whoever has both, not a rendering: whoever has this system alone would get nothing, only the skills would come up, and a disabling inherited from the other system falsifies the unit's state. The unit is installed by this system, with its own part.

---

## The unit

**The unit is a plugin: one directory, installed as a whole** by `grok plugin install`. Its manifest is `.grok-plugin/plugin.json`. The system looks for a manifest at `plugin.json`, then `.grok-plugin/plugin.json`, then `.claude-plugin/plugin.json`; an unknown key is ignored (read).

**The unit is the same directory the other systems read.** A unit that targets several systems carries them in one folder, its skills written once. This system writes only its own files there, and touches nothing else:

| Path in the unit | What the system does with it |
|---|---|
| `.grok-plugin/plugin.json` | the manifest — name, version, description, author, and what presents the unit |
| `skills/<name>/SKILL.md` | one skill per folder — the same file, at the same place, as for the other systems |
| `agents/<name>.md` | an agent of the unit: a subagent, which its name does not designate as the session's agent (see *Rendering of natures*) |
| `grok/rules/<unit>.md` | a carrier's rule. **The system does nothing with it in the unit**: installed, `grok inspect` does not count it among the instructions (measured on 1.0.104, in an isolated folder). It is there to be laid in the user's folder of rules — the unit's own copy, not another system's, which could be removed |

**The manifest of its own is not an option.** Without one, the system installs the unit by the manifest of Claude Code, and installs it well (measured): its validator accepts a unit packaged for Claude Code and Antigravity as it is, reads that manifest, and counts its components (measured on two packaged units). But removing Claude Code from the instance would then remove this system with it.

**The manifest of its own comes first.** Both present in the same unit, the validator, the inventory and the registry give the name, the number and the description of the manifest of this system's own (measured in an isolated folder).

**Under its own manifest, a unit loads no hook another system laid in it.** The hooks such a unit showed came from the manifest of Claude Code, which carries them inline; the manifest of its own declares none, and a `hooks.json` another system lays at the unit's root is not counted (measured in an isolated folder, in the validator and in `grok inspect`). The system looks for a unit's hooks only at `hooks/hooks.json` (read); laid there, under the manifest of its own, they are counted — the validator adds `hooks` to its line (measured on 1.0.104, in an isolated folder). This tooling writes no such file.

**Installation copies the whole unit** into a folder of the user named `<unit>-<fingerprint>`, and writes it in a registry with its source, its date and its number. Everything is copied, the files of the other systems included (measured). **It asks for explicit trust**: outside interactive mode, `grok plugin install` installs nothing without `--trust`, from a directory as from an address — it says a unit can run hooks, servers and skills, and to run the command again with the flag (measured on 1.0.104, in an isolated folder).

**No catalog of ours.** A unit is installed from a directory, or from the address of the destination on a head — `<owner>/<repository>@<head>#<unit>`. The system clones the whole destination into a folder `<repository>-<unit>-<fingerprint>` and registers only the unit named: the registry keeps the address, the head, the commit and the subfolder. Two units of one destination are two clones (measured in an isolated folder, on a trial head of a public destination: a carrier and a method, whole, at their number). The system has catalogs and an installation of its own, and a catalog is described by `.grok-plugin/marketplace.json` or `.claude-plugin/marketplace.json` (read; no catalog was tried). **A channel is a head of the destination**; here it is reached through the unit's address.

**Installed, a unit is active at once, in every project of the user** (measured). Its activation is a user setting, common to all projects (measured); what a project can and cannot do about it is in *The threshold*.

**A unit this system installed comes before one of the same name that Claude Code installed**, and a disabling inherited from Claude Code no longer touches it (measured).

**The shapes of a unit** — method, method and its guardian, carrier — are read in its composition, the same for every system. What each becomes here is the next section.

---

## Rendering of natures

| Nature | Becomes | Composed of |
|---|---|---|
| **grammar**, **method** | one skill `skills/<name>/` | the skill the unit already carries — same folder, same `SKILL.md`, same files beside it. Nothing more to produce |
| **persona that holds the main thread** | a rule, `grok/rules/<unit>.md`, to lay in the user's folder of rules | everything a hook injects elsewhere: its essence, its conduct, a note naming the grammars by family, then — when the composition injects them — the whole text of each grammar, in the reading order |
| **guardian of a method** | an agent of the unit, dispatchable under `<unit>:<agent>` | the agent file the unit already carries, untouched |

**Why a rule, and why laid by hand.** Nothing a unit carries makes a persona come by itself. A start-up hook does not reach the model: with an approved folder, a unit whose start-up hook injects a text under Claude Code is loaded with its hook, and the model receives nothing of that text (measured once, outside interactive mode; whether the hook ran was not checked) — the start-up event is observation only, its output goes to the screen, and only tool hooks and end-of-turn hooks add to the context, within 10 000 characters (read). The start-up hook of an installed unit does not reach the model either (measured once on an installed unit, outside interactive mode). A unit's agent is a subagent only (measured on an installed unit), and a unit cannot set the default agent (read). The rule a unit carries in `rules/` is not loaded (measured on an installed unit). An installed carrier therefore brings nothing of itself — neither essence, nor conduct, nor persona: the model presents itself under the system's name, and only its skills are there (measured on an installed unit).

**A rule laid in the user's folder of rules makes the persona come.** That folder is `rules/` in the system's personal folder: a `.md` file laid there is listed by `grok inspect` among the instructions, marked `global`, in a folder not approved (measured on 1.0.104, in an isolated folder). A carrier's rule — essence and conduct, with no frontmatter —, copied there as it is, is loaded in every folder, approved or not; at the first message the persona presents itself under its name, signs and shows its card (measured once, outside interactive mode, on an installed unit). It holds in interactive mode and through compaction: after `/compact` the persona still names itself, signs, and cites its rule among what it has before it (measured once).

**Laying the rule is a gesture of whoever installs** — a file copy, to do again at every number. The unit cannot do it: installation does not lay the rule, and without it an interactive session opened after installation answers under the system's name (measured). The home page says the gesture.

**The grammars of a carrier come by its rule, not by reading**, when its composition says to inject them — the same line of the instance as for the other systems; otherwise the rule stops at the note, which says they are to be loaded. Nothing pushes them at start. Left to the skills, the model reads each `SKILL.md` before it answers — it has no skill tool: loading a grammar is reading its file, at the path its list gives (seen in two sessions of a user) — and then looks in the unit for what a conduct written for a system that injects supposes present: it listed the unit's folder, read its inventory, read the essence again in the agent file, made up the families of its card, and opened the user's profile at the path of an import (seen in a user's session, by the model's account cross-checked with its tool calls). Carried by the rule — five grammars, 890 lines and 64 000 characters in all — the persona presents itself, signs and shows its card with its families at the first message, without one tool call, in one turn (measured once, outside interactive mode, in a folder not approved). The rule this tooling assembles gives the same: at the first message of a turn outside the interface, the persona presents itself, signs and shows its card with its families, no grammar read, nothing of the unit opened, and a profile named by an import left closed and said absent, in a folder not approved; of two turns, one made no tool call, the other a single one — it listed the current folder, looking for a threshold (measured twice on 1.0.104). The skills stay in the unit, to read a passage again or open a reference.

**Why not an agent to choose.** Designated by its path, a packaged unit's agent file holds the session with no retouch: `--agent <path>`, and the persona presents itself under its name from the first reply; the frontmatter keys of the other systems do no harm. It does not sign: the conduct is not in that file (measured once, outside interactive mode). But that is a second gesture, at every launch or in the user's settings (read), and the essence would arrive twice for whoever also laid the rule. The rule alone is enough.

**The persona of a carrier is not a subagent.** The manifest of its unit carries `"agents": []`. Without that key, the folder `agents/` is read and the persona stands among the subagents as `<unit>:<agent>`; with it, the unit brings none. A key naming a file rather than the folder brings none either, whatever the validator counts (measured in an isolated folder). Antigravity gets this by lines of the agent file; here it is the manifest.

**The guardian is an agent of the unit**, dispatchable under `<unit>:<agent>`; its unit's manifest does not carry the key `agents`. Installed, `grok inspect` lists it under that name among the agents, and gives a carrier its skills and nothing else — neither agent nor hook (measured on 1.0.104, in an isolated folder, on packaged units). **It is dispatched in an interactive session**: asked for under that name, it leaves without an approval being asked, completes, and answers as the guardian, under its name (measured once on 1.0.104). Its answer bore the persona's signature before its own: a rule laid at the user's reaches a subagent too — deduced from the signature, not read in what it received. **Outside the interface the dispatch is refused**: a turn there cannot ask for approval, the call is cancelled and the model says so; an `--allow` rule naming the tool, or `Agent`, does not lift it (measured three times on 1.0.104). Given to `--agent`, the name of a unit's agent — whole or bare — designates nothing: the session starts without it, with no error and no warning (measured on an installed unit, for a persona's agent). Whether a guardian's file, designated by its path, would hold a session was not tried.

**No rendering for a unit that would carry both** a persona that holds the main thread and a guardian: the key `agents` holds for the whole unit — it does not withdraw one agent and keep another (measured in an isolated folder).

**The marks a persona and a guardian carry** are those of `claude-code.md`, beside this file. This system asks for none of its own.

**What has no place in this system:**

- everything that has none in the other systems — the workshop, the presentation, the deliverable's README;
- a hook, at start or otherwise — the one at start does not reach the model, and the manifest of its own declares none;
- a move to a new number said once at the first session — it goes through the hook elsewhere, and has no channel here;
- an activation line shown to the user;
- a persona rendered as the session's agent;
- anything this system would read from another system's installation.

---

## Metadata

| Key | File | Derives from | Regime |
|---|---|---|---|
| `name` | `.grok-plugin/plugin.json` | the unit's name, as the instance declares it | from the instance |
| `version` | `.grok-plugin/plugin.json` | nothing upstream — decided at the gate; the same number as in the unit's other manifests (*The number*) | decided |
| `description` | `.grok-plugin/plugin.json` | the same reading as for the other systems | from the readings file |
| `author` | `.grok-plugin/plugin.json` | the owner of the destination, constant across its units | from the readings file |
| `homepage`, `repository`, `license`, `keywords` | `.grok-plugin/plugin.json` | what presents the unit, when the corpus keeps it | from the readings file |
| `agents` | `.grok-plugin/plugin.json` | the shape of the unit — an empty list for a carrier, the key absent otherwise | generated |
| `name:`, `description:` | `SKILL.md` | already written with the skill: the system takes a name within 64 characters and a description within 1 024 (read) | nothing derived here |

**No key `hooks`, ever.** And no key designates a persona or a default agent (read).

**What this system reads in the readings file.** The corpus keeps one, `readings.json`, beside its instance; its form is in [the method's detail](../references/method.md). This system reads there `owner`, each unit's `description` and `keywords`, `repository` — rendered as `homepage` and `repository` — and `license`. It has no key of its own, and ignores what is kept there for a catalog.

---

## Declared transformations

What the rendering adds to the unit, and nothing else. Each one is replayable by a rule and verifiable by a comparison.

| # | Transformation | Replay | Verify |
|---|---|---|---|
| 1 | **Nothing for a skill, nothing for an agent file** — the rendering is the other systems', byte for byte | — | the files are the ones every system reads |
| 2 | **Manifest generated** from what the common script resolved of the unit, and the readings | regenerate | regenerate and diff: zero lines |
| 3 | **Rule assembled** for a carrier, under `grok/rules/<unit>.md`: the persona's essence, a separator `---`, its conduct, cut at the same marks as for the other systems; a note naming the grammars by family, under their bare names, from what the common script resolved; then, when the composition injects them, each grammar from its skill, without its frontmatter, framed, in the reading order. A carrier that injects nothing gets a rule that stops at the note, which says the grammars are to be loaded | assemble | its beginning — essence, separator, conduct — equals the rule assembled for Antigravity when the unit targets it too; each grammar's body equals its `SKILL.md` after the frontmatter |

**Its section of the inventory** says what this system does with the unit — the skills, the rule to lay down, the guardian to dispatch — and its limits: the gesture that is not the unit's, the rule that ages, nothing injected.

**And nothing else.** No word of what the rule assembles is changed, no code is carried, and the skills and the agent files are not touched.

---

## Limits

**In the model's list, a description is cut near 400 characters**, by an ellipsis (measured on an installed unit). What a description says last — when the skill does not serve, who takes over — does not arrive. PACKAGE reports each description past it; shortening one is the piece's presentation, not PACKAGE's.

**A skill reaches the model under its bare name**, with its description and the path of its file — a unit's skill included, installed by this system or read from another's installation: only the path carries the unit's name (measured, and on an installed unit). To the user the bare name is enough, and a prefix comes only on a collision — `user:`, `bundled:`, `<unit>:` (measured in `grok inspect`).

**A rule has no ceiling** (read). **It holds through compaction** (measured once, for the persona): instructions are injected again as they are after compaction, and the list of skills computed again; what a hook added is not (read). That the grammars a rule carries come back with it is read, not measured. No hook can add to the context around compaction (read).

**The rule of a carrier weighs.** A rule carrying five grammars opens a session at about 36 000 input tokens (measured once, outside interactive mode, in a folder not approved); `grok inspect` estimates the rule alone at 16 000 (measured on 1.0.104, in an isolated folder); an interactive session shows 38 000 tokens of context after the first message (measured once on 1.0.104). PACKAGE reports the weight of each rule.

**The rule laid down ages.** Nothing ties it to the installed unit: a unit updated keeps the old rule until it is copied again.

**The rule laid down holds everywhere**, in a folder approved or not (measured once, outside interactive mode, on an installed unit; in a folder not approved, again on 1.0.104). A persona laid down is present in every session of the user.

**Without the rule, nothing says the persona is missing**: the session answers under the system's name (measured).

**The validator says nothing of the rule**, nor of another system's folder (measured on two packaged units). Its components line counts folders — of skills, of commands, of agents — and adds `hooks` when the unit loads some; `grok plugin details <unit>` gives the same line for an installed unit, with its path, its source, its date and its number (measured on 1.0.104, in an isolated folder). A validated unit is not a persona present: the trial in session is part of the gate.

**What PACKAGE reports for this system:** each skill's description past what the model's list keeps, and the weight of each carrier's rule.

---

## The number

**One place for this system: `version` in `.grok-plugin/plugin.json` — and the same number as in the unit's other manifests.** The unit has one number, whatever the system; PACKAGE stops when they differ.

**The number is read in the system's registry**, with the address, the head and the commit of the installation (measured in an isolated folder).

**Update does not look at the number.** `grok plugin update` moves the unit to the commit of its head, whether the number moved or not, and says so by the two commits; at an equal head it says the unit is up to date (measured in an isolated folder, on a rehearsal destination: a content changed at an equal number, then a new number). A number that did not move holds nothing back: what the head carries arrives. The system also checks for updates when a session starts, unless set otherwise (read).

**Nothing says a move to a new number**: the hook that says it elsewhere has no channel here.

---

## The gate

**The destination is the same.** One head per channel; the unit is the same folder for every system, and the transport does not change — the common `deploy.nu`, beside this file's folder.

**How a consumer reads it.** By the unit's address on a head — `grok plugin install <owner>/<repository>@<head>#<unit> --trust`. The channel can be read after installation: the registry keeps the head (measured in an isolated folder).

**Changing channel is uninstalling, then installing.** The installation folder does not depend on the head: installing the same unit from the other head is refused — already installed — as is installing it again from the same (measured in an isolated folder).

**"Served to all" says what the head offers, not what each one has**: an installed unit moves when it is updated (*The number*).

**A unit that serves the corpus itself** is installed as project skills: each skill in `.grok/skills/<skill>/`, at the root of the repository that holds the corpus. A skill there, at the root of a worktree whose repository is approved, is read, and `grok inspect` marks it `project` (measured). That place takes skills and nothing else.

**The home page says how to install** — the unit by its address, with `--trust`, then, for a carrier, the copy of its rule — `grok/rules/<unit>.md`, in the installed unit — into the user's folder of rules; how to update — `grok plugin update`, then copy the rule again —; and how to change channel.

**What precedes putting into service, in order:**

| Step | Gesture | Check |
|---|---|---|
| 1 | PACKAGE | the strict validators and the loading check of the other systems the unit targets pass on the augmented unit |
| 2 | PACKAGE | `grok plugin validate <unit>` passes, in a personal folder moved to an empty place; it gives the name and the number of the manifest of this system's own, counts the folder of skills and no hook, no folder of agents for a carrier, the one of a guardian |
| 3 | PACKAGE | every manifest carries the same number |
| 4 | a session, the unit installed and, for a carrier, its rule laid down | the persona presents itself under its name at the first message, signs, shows its card with its families, and reads nothing of the unit to do so when its rule carries its grammars; the guardian of a method lets itself be dispatched, in an interactive session |
| 5 | DEPLOY | as for every system — the working copy, the comparison, the number, the transport |

Step 4 is part of the gate because of what the validator does not see. The persona's trial is conducted outside interactive mode, by `grok -p`, and the state is read by `grok inspect`; the dispatch, in an interactive session conducted in a detached terminal. The personal folder of the system is moved by an environment variable, `GROK_HOME`: in an empty one, without authentication, `grok inspect` and the whole `grok plugin` command run — validate, install, inventory, update, uninstall —, the user's installation is not touched, and what the system reads of Claude Code stays read; only a turn of the model asks for authentication (measured).

**One script, beside this file.** `grok-build/package.nu` is this system's part of PACKAGE: called by the common `package.nu` for each unit that targets this system — once the unit, its skills and its agent files are written —, it adds the manifest and a carrier's rule, gives its section of the unit's inventory — what this system does with the unit, and its limits: the gesture that is not the unit's, the rule that ages, nothing injected —, runs the validator and reads its components line, and reports the descriptions the model's list cuts and the weight of each rule. It writes only its own files, and carries no code into the unit. It answers the common `deploy.nu` too: no catalog for a head, and where project skills go.

---

## The comparison

**Nothing of its own.** The files of this system are regenerated like the others and compare the same way — apparatus against destination. **The rule laid in a user's folder is not of the destination**: it is not compared.

---

## The threshold

*How the system enters a piece of the corpus.*

**What the system reads when started in a piece:**

- **Nothing of a project is read until its folder is approved.** Neither `AGENTS.md`, nor `CLAUDE.md`, nor any project skill, under any of `.grok/`, `.agents/`, `.claude/`, `.cursor/`. What comes from the user is read all the same (measured).
- **The approval is the user's, asked at the first interactive session**, and kept per folder in the system's personal folder. A turn outside the interface does not ask: it runs without the project, and says nothing of it (measured).
- **In a worktree, the question bears on the main repository.** One answer holds for all its worktrees (measured).
- **Instructions come down from the repository root to the current folder.** Started in a piece, the system loaded the `AGENTS.md` of the root, of one folder between and of the piece, in that order, whole (measured). Those of a folder met during the session are only signalled to the model by their path (read).
- **The names read**: `AGENTS.md`, `AGENT.md`, `CLAUDE.md`, `CLAUDE.local.md`, and every `.md` file of `.grok/rules/`. No ceiling of size (read). A rule under `.grok/rules/`, at the root of a worktree whose repository is approved, is read and marked `project` (measured).
- **Project skills sit in `skills/` under `.grok/`, `.agents/`, `.claude/`, `.cursor/`**, from the current folder up to the repository root, then at the user's (read).
- **An import `@path` is not resolved.** The line reaches the model as written, without the file (measured, twice).
- **It reads what Claude Code laid at the user's**, by default: their personal instruction, their permissions, their hooks, their installed plugins — `grok inspect` marks each `[claude]`. A setting per family — skills, rules, agents, hooks — cuts that reading (measured for the reading; read for the setting). A unit Claude Code installed is read in place, by its manifest of Claude Code, skills, agents and hooks counted; its activation follows Claude Code's setting, matched by the name alone — a unit enabled from one catalog and disabled under the same name from another is held disabled (measured).
- **The hooks of Claude Code are loaded**, the user's as a unit's; a key the system does not know is signalled and ignored. They wait for the folder's approval (measured in `grok inspect`).

**An instruction naming `<unit>:<skill>` works.** The model sees the bare name and finds the right skill by its path, which carries the unit's name — measured once; it is the model reading the path, not a rule of the system. The instructions already written for the other systems serve this one as they are.

**What a project can do about a unit:**

| | |
|---|---|
| **enable a unit by its shared settings** | no — a unit enabled by a repository's `.claude/settings.json`, installed for that project alone, appears neither among the plugins nor among the skills (measured, folder approved) |
| **contain a unit** | yes, and it stays off — copied into `.grok/plugins/<unit>/`, at the repository root or in a piece, it is seen from that folder and those below, not from above. The project's setting, `.grok/config.toml`, naming it is read and does not turn it on (measured; approving a project's unit in an interactive session was not tried) |
| **turn on an installed unit the user turned off** | no (measured) |

**The executable form of a declared method.** A piece carries nothing more for this system: its README and its `AGENTS.md` — which says which skill to load, `<unit>:<skill>` — are enough. What makes the unit available has no form in a piece: activation is a user setting, common to all their projects. The unit is installed by whoever works, for themselves, and serves in all their pieces.

**The profile of the person does not come by an import.** A profile imported by `@` from the personal instruction of Claude Code does not arrive (measured). It is laid, like a persona's rule, in the user's folder of rules; that is the installation of the profile, not of the unit.

**What QUALIFY reads here:** that the declared method and the named skill agree. There is no third place.

---

## Not measured yet

Kept here so that silence is not read as a fact:

- a start-up hook in interactive mode: whether it runs, and what the user sees;
- what stays, after a compaction, of grammars read from their skills, and of those a rule carries;
- an agent that holds the thread by the user's setting rather than by `--agent`, and its hold after compaction;
- the update at the start of a session, and on a real destination rather than a rehearsal;
- the approval, in an interactive session, of a unit a project contains;
- what a subagent receives of the user's rules, read in what is sent to it;
- the permission that lets a turn outside the interface dispatch;
- where the agent may write, and what asks for confirmation;
- a link, rather than a copy, in the user's folder of rules — for a rule, and for a profile;
- a catalog;
- everything said *read*: the public code stops at 1.0.45.

---

*One system, nine questions. A fact of this system is verified on an installation, never deduced from the system's silence.*
