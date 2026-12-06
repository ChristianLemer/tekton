#!/usr/bin/env nu
# package — the Grok Build part of PACKAGE.
#
# Called by the common `package.nu`, one level up, for each unit the instance targets at
# this system. The common has already resolved the unit's composition and written what
# every system reads alike — its skills, and the agent file of a persona or of a guardian.
# This part adds only this system's files, as the system file `grok-build.md` declares
# them: the manifest (transformation 2) and, for a carrier, its rule (transformation 3).
# No code and no hook: a start-up hook would not reach the model. It runs
# the system's validator and reports what the model's list cuts and what a rule weighs. It
# touches nothing another system wrote.
#
# What this system reads of a corpus is in the corpus's one readings file, which the common
# part names. It keeps no reading of its own.
#
# The calls, each taking the path of a JSON file the common writes, or a unit's folder:
#   inventory <unit.json>     its section of the unit's inventory
#   render <unit.json>        the manifest; a carrier's rule
#   validate <unit folder>    `grok plugin validate`, and what its components line counts
#   number <unit folder>      the version the manifest carries, or nothing
#   report <units.json>       a skill's description past what the model's list keeps, and
#                             the weight of a carrier's rule
#   destination <dest.json>   nothing: this system reads no catalog of ours
#   head <head.json>          nothing, for the same reason
#   project-skills            where this system reads a project's skills

const MANIFEST = [".grok-plugin" "plugin.json"]
const PROJECT_SKILLS = ".grok/skills"
# the unit's folder for this system, and where a carrier's rule sits in it — named after the
# unit, as it is named once laid in the user's folder of rules
const FOLDER = "grok"
const RULES = "rules"
# what the model's list keeps of a skill's description, in characters (system file, "Limits")
const DESCRIPTION_KEPT = 400
const HERE = (path self | path dirname)
const SYSTEM = (path self | path dirname | path basename)

def info [text: string]: nothing -> nothing { print $"(ansi yellow)($text)(ansi reset)" }
def stop [text: string] { error make {msg: $text} }

def write [file: path, text: string]: nothing -> nothing {
    mkdir ($file | path dirname)
    $text | save --raw --force $file
}

def bytes-of [text: string]: nothing -> int { $text | into binary | bytes length }

# What the corpus has read, in the one file the common part names: the owner, each unit's
# description, and what presents a unit when the corpus keeps it.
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

def fill [template: string, values: record]: nothing -> string {
    $values | transpose key value | reduce --fold $template {|it, acc| $acc | str replace --all $"{($it.key)}" $it.value }
}

def rule-file [u: record]: nothing -> path { [$u.dir $FOLDER $RULES $"($u.unit).md"] | path join }

# Transformation 2. The manifest of this system's own: it comes before another system's in
# the same unit, and declares no hook — the system then loads none. For a carrier, an empty
# `agents` withdraws the persona from the subagents: it holds the main thread, it is not
# dispatched. The key holds for the whole unit, so it is written for a carrier only.
def manifest [u: record]: nothing -> nothing {
    let r = (readings $u)
    let m = ({name: $u.unit, version: $u.version, description: $r.about.description, author: $r.owner}
        | merge (presentation $r.all $r.about)
        | merge (if $u.shape == carrier { {agents: []} } else { {} }))
    write ($u.dir | path join ...$MANIFEST) (($m | to json --indent 2) + "\n")
}

def strip-frontmatter [text: string]: nothing -> string {
    let ls = ($text | lines)
    if ($ls | first) != "---" { return $text }
    let end = ($ls | skip 1 | enumerate | where {|l| $l.item == "---" } | get --optional index.0)
    if $end == null { $text } else { $ls | skip ($end + 2) | str join "\n" }
}

# The grammars by family, in the reading order: neighbours of one family share a line, and a
# family the order comes back to gets a line again — the note never reorders what follows it.
def families [skills: list<record>]: nothing -> list<record> {
    $skills | reduce --fold [] {|s, acc|
        if ($acc | is-not-empty) and ($acc | last | get family) == $s.family {
            ($acc | drop 1) | append {family: $s.family, names: (($acc | last | get names) | append $s.name)}
        } else { $acc | append {family: $s.family, names: [$s.name]} }
    }
}

# Transformation 3. The rule of a persona that holds the main thread — everything a hook
# injects elsewhere, since a start-up hook does not reach the model here: its essence, a
# separator, its conduct, each as the persona's documents say it, cut at the marks; then a note naming the grammars
# by family, under the bare names this system lists them by; then, when the composition
# injects them, the body of each skill, whole, in the reading order. No word of what it
# assembles is changed.
def rule [u: record]: nothing -> nothing {
    let persona = (($u.persona.essence | str trim --right) + "\n\n---\n\n" + ($u.persona.conduct.body | str trim --right) + "\n")
    let n = ($u.skills | length)
    if $n == 0 { stop $"($u.unit): a carrier with no grammar — its rule would name none" }
    let upper = ($u.unit | str uppercase)
    let list = (families $u.skills | each {|f| $"- ($f.family) — ($f.names | str join ', ')" } | str join "\n")
    let said = (if $u.injects {
        (if $n == 1 { "Its body follows in this rule, whole: it is in context from the first reply — do not load it again. The skill stays within reach, under this bare name, to read what the grammar carries beside its body." } else { "Their bodies follow in this rule, each whole: they are in context from the first reply — do not load them again. The skills stay within reach, under these bare names, to read what a grammar carries beside its body." })
    } else {
        (if $n == 1 { "Its body is not in this rule. Before you proceed, load it in full: read the `SKILL.md` your list of skills gives for its name." } else { "Their bodies are not in this rule. Before you proceed, load each one in full: read the `SKILL.md` your list of skills gives for its name." })
    })
    let note = $"\n---\n\n--- The grammars you operate by ---\n\nThe unit `($u.unit)` carries ($n) (if $n == 1 { 'grammar' } else { 'grammars' }) as skills. By family, in the reading order:\n\n($list)\n\n($said)\n"
    let bar = (1..70 | each { "=" } | str join)
    let bodies = (if $u.injects {
        $u.skills | enumerate | each {|s|
            let file = ([$u.dir skills $s.item.name SKILL.md] | path join)
            if not ($file | path exists) { stop $"($u.unit): no skill at ($file) — the common part writes it" }
            $"\n($bar)\n($upper) GRAMMAR — ($s.item.name | str uppercase) \(($s.index + 1) of ($n), in full\)\n($bar)\n\n(strip-frontmatter (open --raw $file) | str trim)\n"
        } | str join ""
    } else { "" })
    write (rule-file $u) ($persona + $note + $bodies)
}

def main [] { stop "a part of PACKAGE — called by the common package.nu, beside this folder" }

# This system's section of the unit's inventory: what it adds, what it does with the unit,
# what it cannot do from the unit.
def "main inventory" [file: path] {
    let u = (open $file)
    let template = (open --raw ($HERE | path join templates $"inventory-($u.shape).md"))
    print (match $u.shape {
        carrier => {
            let grammars = (if $u.injects {
                "then the body of each grammar, whole, in the order above — in context from the first reply, with nothing to read"
            } else {
                "the grammars are named and not carried: the note tells the model to read each skill before it proceeds"
            })
            let check = (if $u.injects { "; each grammar's body in it equals its `SKILL.md` after the frontmatter" } else { "" })
            fill $template {UNIT: $u.unit, PERSONA: $u.persona.name, SOURCE: $u.persona.source, MARK: $u.persona.conduct.mark, GRAMMARS: $grammars, CHECK: $check}
        }
        guardian => { fill $template {UNIT: $u.unit, NAME: $u.guardian.name} }
        _ => { fill $template {UNIT: $u.unit} }
    } | str trim --right)
}

# Write this system's files into one unit. A rule is written for a carrier and for nothing
# else: a unit of another shape gets none rather than a persona it does not carry.
def "main render" [file: path] {
    let u = (open $file)
    match $u.shape {
        carrier => { manifest $u; rule $u }
        guardian | method => { manifest $u }
        _ => { stop $"($u.unit): a ($u.shape) — no shape the system file describes" }
    }
}

# The system's validator, in a personal folder of the system moved to an empty place: it
# needs no authentication there and leaves the user's installation untouched. Its
# components line counts folders, not what they hold; it is read for what the manifest of
# this system's own must give — no hook, no agent for a carrier, the agents of a guardian.
# It says nothing of the rule: the trial in session is the rest of the gate.
def "main validate" [dir: path] {
    let unit = ($dir | path basename)
    if not ($dir | path join ...$MANIFEST | path exists) { stop $"($unit): no ($MANIFEST | path join) — this part writes it at render" }
    let m = (open ($dir | path join ...$MANIFEST))
    if (which grok | is-empty) { stop $"($unit): the command `grok` is not on this machine — its validator cannot run" }
    let home = (mktemp --directory)
    let r = (try { do { with-env {GROK_HOME: $home} { ^grok plugin validate $dir } } | complete } catch {|e| {exit_code: 1, stdout: "", stderr: $e.msg} })
    rm -rf $home
    if $r.exit_code != 0 {
        print ($r.stdout + $r.stderr)
        stop $"($unit): the validator does not pass"
    }
    let field = {|key| $r.stdout | lines | each {|l| $l | str trim } | where {|l| $l | str starts-with $"($key): " } | get --optional 0 | default "" | str replace $"($key): " "" }
    let components = (do $field components)
    if $components == "" { print $r.stdout; stop $"($unit): the validator gives no components line to read" }
    if (do $field name) != $m.name or (do $field version) != $m.version { stop $"($unit): the validator reads « (do $field name) (do $field version) » — not the manifest of this system's own, ($m.name) ($m.version)" }
    # the line is read whole, in the one form this part knows: anything else stops the passage
    let read = ($components | parse --regex '^(?<skills>\d+) skill dir\(s\), (?<commands>\d+) command dir\(s\), (?<agents>\d+) agent dir\(s\)(?<more>.*)$')
    if ($read | is-empty) { stop $"($unit): a components line this part cannot read — ($components)" }
    let c = ($read | first)
    if $c.more != "" { stop $"($unit): the validator counts more than folders — ($components); under its own manifest a unit of this tooling loads no hook" }
    if ($c.skills | into int) < 1 { stop $"($unit): the validator counts no folder of skills — ($components)" }
    let agents = ($c.agents | into int)
    let withdrawn = ("agents" in ($m | columns))
    # a carrier is known by the rule this part wrote for it, not by the key under test
    let carrier = ([$dir $FOLDER $RULES $"($unit).md"] | path join | path exists)
    if $carrier and not $withdrawn { stop $"($unit): a carrier, and its manifest does not withdraw its agents" }
    if $withdrawn and not $carrier { stop $"($unit): its manifest withdraws its agents, and it is no carrier — it carries no rule" }
    if $withdrawn and $agents != 0 { stop $"($unit): its manifest withdraws its agents, and the validator counts ($agents) — ($components)" }
    if (not $withdrawn) and ($dir | path join agents | path exists) and $agents < 1 { stop $"($unit): it carries agents the validator does not count — ($components)" }
}

# The one place of the number for this system.
def "main number" [dir: path] {
    let m = ($dir | path join ...$MANIFEST)
    if ($m | path exists) { print (open $m | get version) }
}

# Report, without stopping: each description the model's list cuts — shortening it is the
# piece's presentation, not PACKAGE's — and, for a carrier, the weight of its rule, which no
# ceiling bounds and every session of the user pays.
def "main report" [file: path] {
    for u in (open $file) {
        for f in (glob ([$u.dir skills * SKILL.md] | path join)) {
            let fm = (open --raw $f | lines | skip 1 | take while {|l| $l != "---" })
            let line = ($fm | where {|l| $l | str starts-with "description: " } | get --optional 0)
            if $line == null { info $"($u.unit): skill ($f | path dirname | path basename) carries no description on one line — not measured"; continue }
            let raw = ($line | str replace "description: " "")
            # a quoted value doubles its apostrophes: count the text, not its writing
            let d = (if ($raw | str starts-with "'") and ($raw | str ends-with "'") { $raw | str substring 1..-2 | str replace --all "''" "'" } else { $raw })
            let n = ($d | str length --grapheme-clusters)
            if $n > $DESCRIPTION_KEPT { info $"($u.unit): skill ($f | path dirname | path basename) description is ($n) characters — the model's list under ($SYSTEM) cuts it near ($DESCRIPTION_KEPT): what it says last does not arrive" }
        }
        if $u.shape != carrier { continue }
        let text = (open --raw (rule-file $u))
        info $"($u.unit): carrier — its rule is (bytes-of $text) bytes, ($text | lines | length) lines; laid in the user's rules, it opens every session under ($SYSTEM), in every project; the system sets no ceiling on a rule, and none stops the passage"
    }
}

# This system reads no catalog of ours: a unit is reached by its address on a head.
def "main destination" [file: path] { }
def "main head" [file: path] { print "[]" }

# Where this system reads a project's skills: each skill in its own folder there, at the root
# of the repository.
def "main project-skills" [] { print $PROJECT_SKILLS }
