#!/usr/bin/env nu
# package — the Antigravity part of PACKAGE.
#
# Called by the common `package.nu`, one level up, for each unit the instance targets at
# this system. The common has already resolved the unit's composition and written what
# every system reads alike — its skills, and the agent file of a persona or of a guardian.
# This part adds only this system's files, as the system file `antigravity.md` declares
# them: the manifest (transformation 2); for a carrier, `hooks.json` and its handler
# (transformation 3) and the rule `rules/AGENTS.md` (transformation 4); and the lines an
# agent file carries for this system (transformation 5). It runs the system's validator and
# reports what passes its ceilings. It touches nothing another system wrote.
#
# What this system reads of a corpus is in the corpus's one readings file, which the common
# part names: the owner, each unit's description, a persona's glyph. It keeps no reading of
# its own.
#
# The calls, each taking the path of a JSON file the common writes, or a unit's folder:
#   inventory <unit.json>     its section of the unit's inventory
#   render <unit.json>        the manifest; a carrier's rule, hooks.json and handler; the agent lines
#   validate <unit folder>    `agy plugin validate --strict`
#   number <unit folder>      the version the manifest carries, or nothing
#   report <units.json>       a skill's description, a persona's rule and each injected
#                             element, against the system's ceilings
#   destination <dest.json>   nothing: this system reads no catalog of ours
#   head <head.json>          nothing, for the same reason
#   project-skills            where this system reads a project's skills

const MANIFEST = [".antigravity-plugin" "plugin.json"]
const PROJECT_SKILLS = ".agents/skills"
# a rule always loaded, with no frontmatter — the one file of rules/ that needs none (system file, "The unit")
const RULE_FILE = ["rules" "AGENTS.md"]
# the unit's folder for this system's start-up code, and the file in it
const HANDLER = ["antigravity" "session-start.js"]
const HOOKS = "hooks.json"
const TIMEOUT = 5
# a rule is cut past this many bytes (system file, "Limits")
const RULE_CEILING = 24000
# an injected element is cut past this many bytes (system file, "Limits")
const ELEMENT_CEILING = 48908
# a skill's description, in characters (system file, "Limits")
const DESCRIPTION_CEILING = 1024
const HERE = (path self | path dirname)
const SYSTEM = (path self | path dirname | path basename)

def info [text: string]: nothing -> nothing { print $"(ansi yellow)($text)(ansi reset)" }
def stop [text: string] { error make {msg: $text} }

def write [file: path, text: string]: nothing -> nothing {
    mkdir ($file | path dirname)
    $text | save --raw --force $file
}

def bytes-of [text: string]: nothing -> int { $text | into binary | bytes length }

# What the corpus has read, in the one file the common part names. This system reads there the
# owner and each unit's description and glyph; what is kept for a catalog is not its own.
def readings [u: record]: nothing -> record {
    let r = (open $u.readings)
    let about = ($r | get --optional units | default {} | get --optional $u.unit)
    if $about == null { stop $"($u.readings | path basename) holds no units.($u.unit) — PACKAGE reads it from the ABOUT.md and writes it there" }
    let owner = ($r | get --optional owner)
    if $owner == null { stop $"($u.readings | path basename) holds no owner — the author of every unit, at the head of the file" }
    {about: $about, owner: $owner, all: $r}
}

# What presents the unit to whoever discovers it, when the corpus keeps it in its readings:
# none is required, and an absent key leaves its field out.
def presentation [r: record, about: record]: nothing -> record {
    let repo = ($r | get --optional repository | default "")
    let license = ($r | get --optional license | default "")
    let keywords = ($about | get --optional keywords | default [])
    ({} | merge (if $repo == "" { {} } else { {homepage: $repo, repository: $repo} })
        | merge (if $license == "" { {} } else { {license: $license} })
        | merge (if ($keywords | is-empty) { {} } else { {keywords: $keywords} }))
}

def titled [about: record]: nothing -> record {
    let title = ($about | get --optional title | default "")
    if $title == "" { {} } else { {displayName: $title} }
}

def fill [template: string, values: record]: nothing -> string {
    $values | transpose key value | reduce --fold $template {|it, acc| $acc | str replace --all $"{($it.key)}" $it.value }
}

# Transformation 2. The schema is strict: what the system does not know and the unit still
# says — a persona's glyph — goes under `extensions`.
def manifest [u: record]: nothing -> nothing {
    let r = (readings $u)
    let glyph = ($r.about | get --optional glyph | default "")
    let m = ({name: $u.unit} | merge (titled $r.about) | merge {version: $u.version, description: $r.about.description, author: $r.owner}
        | merge (presentation $r.all $r.about)
        | merge (if $glyph == "" { {} } else { {extensions: {glyph: $glyph}} }))
    write ($u.dir | path join ...$MANIFEST) (($m | to json --indent 2) + "\n")
}

# Transformation 5. The lines an agent file carries for this system, added at the end of its
# frontmatter; the file minus those lines is the one every system reads.
def agent-lines [file: path, lines: list<string>]: nothing -> nothing {
    if not ($file | path exists) { stop $"no agent file at ($file) — the common part writes it" }
    let ls = (open --raw $file | lines)
    let ends = ($ls | enumerate | where {|l| $l.item == "---" } | get index)
    if ($ls | first) != "---" or ($ends | length) < 2 { stop $"($file): no frontmatter to carry ($lines | str join ', ')" }
    let at = ($ends | get 1)
    write $file ((($ls | take $at) | append $lines | append ($ls | skip $at) | str join "\n") + "\n")
}

# Transformation 4. The rule of a persona that holds the main thread: its essence, then its
# conduct, each as the persona's documents say it, cut at the marks. Past the ceiling the
# system would cut it: the passage stops.
def rule [u: record]: nothing -> nothing {
    let text = (($u.persona.essence | str trim --right) + "\n\n---\n\n" + ($u.persona.conduct.body | str trim --right) + "\n")
    if (bytes-of $text) > $RULE_CEILING { stop $"($u.persona.piece): the rule — essence and conduct — is (bytes-of $text) bytes, over the ($RULE_CEILING) the system keeps; the persona's cycle shortens it" }
    write ($u.dir | path join ...$RULE_FILE) $text
}

# Transformation 3. One group named after the unit, one SessionStart command, run from the
# unit's folder: it names the grammars to inject, in the reading order.
def hooks [u: record]: nothing -> nothing {
    let handler = ($u.dir | path join ...$HANDLER)
    mkdir ($handler | path dirname)
    cp ($HERE | path join hooks-handlers ($HANDLER | last)) $handler
    let command = (["node" ($HANDLER | str join "/")] | append ($u.skills | get name) | str join " ")
    let h = ({} | insert $u.unit {SessionStart: [{type: command, command: $command, timeout: $TIMEOUT}]})
    write ($u.dir | path join $HOOKS) (($h | to json --indent 2) + "\n")
}

def main [] { stop "a part of PACKAGE — called by the common package.nu, beside this folder" }

# This system's section of the unit's inventory: what it adds, what it does with the unit,
# what it cannot execute.
def "main inventory" [file: path] {
    let u = (open $file)
    let template = (open --raw ($HERE | path join templates $"inventory-($u.shape).md"))
    print (match $u.shape {
        carrier => {
            let hook = (if $u.injects {
                $"| `($HOOKS)`, `($HANDLER | str join '/')` | generated; this system's handler, copied as-is | one `SessionStart` command naming the grammars in the order above: a first element that says what follows, then one per grammar, each to the model. **Lost at compaction** — the hook does not run again |"
            } else {
                "| — | no hook | the grammars stay skills; a move to a new number, which goes through the hook, is not said |"
            })
            fill $template {PERSONA: $u.persona.name, SOURCE: $u.persona.source, MARK: $u.persona.conduct.mark, HOOK: $hook}
        }
        _ => { $template }
    } | str trim --right)
}

# Write this system's files into one unit.
def "main render" [file: path] {
    let u = (open $file)
    manifest $u
    match $u.shape {
        carrier => {
            rule $u
            # the grammars are injected at start only when the composition says so; otherwise
            # they stay skills, and the unit registers no hook
            if $u.injects { hooks $u }
            # neither chosen to hold the session — the essence would arrive twice — nor dispatched
            agent-lines ([$u.dir agents $"($u.persona.name).md"] | path join) ["mainAgent: false" "subagent: false"]
        }
        # dispatchable only
        guardian => { agent-lines ([$u.dir agents $"($u.guardian.name).md"] | path join) ["mainAgent: false"] }
        method => { }
        _ => { stop $"($u.unit): a ($u.shape) — no shape the system file describes" }
    }
}

# The system's validator, strict: it must pass without a warning (system file, "The gate").
# It resolves nothing — the trial in session is the rest of the gate.
def "main validate" [dir: path] {
    let r = (^agy plugin validate --strict $dir | complete)
    if $r.exit_code != 0 {
        print ($r.stdout + $r.stderr)
        stop $"($dir | path basename): the validator does not pass clean"
    }
}

# The one place of the number for this system.
def "main number" [dir: path] {
    let m = ($dir | path join ...$MANIFEST)
    if ($m | path exists) { print (open $m | get version) }
}

# Report what passes this system's ceilings, without stopping: the description of each skill,
# each element a carrier's hook injects — and, for a carrier, the size of its rule, which
# shares the budget of the rules always loaded with the user's and the project's.
def "main report" [file: path] {
    for u in (open $file) {
        for f in (glob ([$u.dir skills * SKILL.md] | path join)) {
            let fm = (open --raw $f | lines | skip 1 | take while {|l| $l != "---" })
            let d = ($fm | where {|l| $l | str starts-with "description: " } | first | str replace "description: " "" | str trim --char "'")
            if ($d | str length --grapheme-clusters) > $DESCRIPTION_CEILING { info $"($u.unit): skill ($f | path dirname | path basename) description is ($d | str length --grapheme-clusters) characters — over the ($DESCRIPTION_CEILING) ($SYSTEM) takes" }
        }
        if $u.shape != carrier { continue }
        let size = (bytes-of (open --raw ($u.dir | path join ...$RULE_FILE)))
        info $"($u.unit): carrier — its rule is ($size) bytes of the ($RULE_CEILING) ($SYSTEM) keeps; it counts in the budget of the rules always loaded, with the user's and the project's — too large, it is replaced by a pointer"
        if not ($u.dir | path join $HOOKS | path exists) { continue }
        let command = (open ($u.dir | path join $HOOKS) | get $u.unit | get SessionStart.0.command | split row " ")
        let r = (do { cd $u.dir; with-env {PLUGIN_ROOT: $u.dir, PLUGIN_DATA: ""} { ^($command | first) ...($command | skip 1) } } | complete)
        if $r.exit_code != 0 { info $"($u.unit): its handler does not run — ($r.stderr | str trim); injected elements not measured"; continue }
        let out = ($r.stdout | from json)
        if ($out | columns) != [injectSteps] { info $"($u.unit): its handler emits ($out | columns | str join ', ') — only injectSteps is expected, and nothing in metadata" }
        for e in ($out.injectSteps | enumerate) {
            let n = (bytes-of $e.item.systemMessage.systemMessage)
            if $n > $ELEMENT_CEILING { info $"($u.unit): injected element ($e.index + 1) is ($n) bytes — over the ($ELEMENT_CEILING) ($SYSTEM) keeps of one element; where a grammar's head ends is its piece's cycle's" }
        }
    }
}

# This system reads no catalog of ours: a unit is reached by its address on a head.
def "main destination" [file: path] { }
def "main head" [file: path] { print "[]" }

# Where this system reads a project's skills: each skill in its own folder there, at the root
# of the repository — every such folder between where a session starts and that root is read.
def "main project-skills" [] { print $PROJECT_SKILLS }
