#!/usr/bin/env nu
# package — the OpenCode part of PACKAGE.
#
# Called by the common `package.nu`, one level up, for each unit the instance targets at
# this system. The common has already resolved the unit's composition and written what
# every system reads alike — its skills, and the agent file of a persona or of a guardian.
# This part adds only this system's files, as the system file `opencode.md` declares them:
# `package.json` at the unit's root (transformation 2); the folder `opencode/` — the code,
# copied (transformation 3), what that code reads of the unit (transformation 4) and, for a
# carrier, its persona assembled (transformation 5). It runs the loading check that stands
# where this system has no validator, and reports what a carrier adds to the system prompt.
# It touches nothing another system wrote.
#
# What this system reads of a corpus is in the corpus's one readings file, which the common
# part names. It keeps no reading of its own.
#
# The calls, each taking the path of a JSON file the common writes, or a unit's folder:
#   inventory <unit.json>     its section of the unit's inventory
#   render <unit.json>        package.json, and the folder opencode/
#   validate <unit folder>    the loading check — this system has no validator
#   number <unit folder>      the version package.json carries, or nothing
#   report <units.json>       the size of what a carrier adds to the system prompt
#   destination <dest.json>   nothing: this system reads no catalog of ours
#   head <head.json>          nothing, for the same reason
#   project-skills            where this system reads a project's skills

const PACKAGE = "package.json"
const PROJECT_SKILLS = ".opencode/skills"
# the unit's folder for this system's code, and what sits in it
const FOLDER = "opencode"
const CODE = "plugin.mjs"
const UNIT_FILE = "unit.json"
const PERSONA_FILE = "persona.md"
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

def presentation [r: record, about: record]: nothing -> record {
    let repo = ($r | get --optional repository | default "")
    let license = ($r | get --optional license | default "")
    let keywords = ($about | get --optional keywords | default [])
    ({} | merge (if $license == "" { {} } else { {license: $license} })
        | merge (if $repo == "" { {} } else { {homepage: $repo, repository: $repo} })
        | merge (if ($keywords | is-empty) { {} } else { {keywords: $keywords} }))
}

def fill [template: string, values: record]: nothing -> string {
    $values | transpose key value | reduce --fold $template {|it, acc| $acc | str replace --all $"{($it.key)}" $it.value }
}

# Transformation 2. What the installation from a repository asks for: the unit's name, its
# number and the entry point. No `type`: it would make modules of the code other systems keep
# in the unit, and their handlers would stop running — this system's code is a module by its
# extension. No dependency: the code imports nothing the runtime lacks.
def package-json [u: record]: nothing -> nothing {
    let r = (readings $u)
    let m = ({name: $u.unit, version: $u.version, description: $r.about.description,
              exports: {".": $"./($FOLDER)/($CODE)"}, author: $r.owner}
        | merge (presentation $r.all $r.about))
    write ($u.dir | path join $PACKAGE) (($m | to json --indent 2) + "\n")
}

# Transformation 5. A carrier's persona: its essence, then its conduct, each as the persona's
# documents say it, cut at the marks — the same assembly, from the same texts, as any system
# that keeps a persona in one file.
def persona [u: record]: nothing -> string {
    ($u.persona.essence | str trim --right) + "\n\n---\n\n" + ($u.persona.conduct.body | str trim --right) + "\n"
}

# Transformation 4. What the code reads of the unit, beside itself.
def unit-file [u: record]: nothing -> nothing {
    let base = {unit: $u.unit, version: $u.version, shape: $u.shape, skills: ($u.skills | get name)}
    let more = (match $u.shape {
        carrier => { {inject: (if $u.injects { $u.skills | get name } else { [] })} }
        guardian => { {guardian: $u.guardian.name} }
        method => { {} }
        _ => { stop $"($u.unit): a ($u.shape) — no shape the system file describes" }
    })
    write ([$u.dir $FOLDER $UNIT_FILE] | path join) ((($base | merge $more) | to json --indent 2) + "\n")
}

def main [] { stop "a part of PACKAGE — called by the common package.nu, beside this folder" }

# This system's section of the unit's inventory: what it adds, what it does with the unit,
# what it cannot guarantee.
def "main inventory" [file: path] {
    let u = (open $file)
    let template = (open --raw ($HERE | path join templates $"inventory-($u.shape).md"))
    print (match $u.shape {
        carrier => {
            let grammars = (if $u.injects {
                "then the grammars, each whole, in the order above — present at every request, compaction included"
            } else {
                "the grammars stay skills, loaded by the model"
            })
            fill $template {UNIT: $u.unit, PERSONA: $u.persona.name, SOURCE: $u.persona.source, MARK: $u.persona.conduct.mark, GRAMMARS: $grammars}
        }
        guardian => { fill $template {UNIT: $u.unit, NAME: $u.guardian.name} }
        _ => { fill $template {UNIT: $u.unit} }
    } | str trim --right)
}

# Write this system's files into one unit.
def "main render" [file: path] {
    let u = (open $file)
    package-json $u
    let dst = ([$u.dir $FOLDER] | path join)
    mkdir $dst
    cp ($HERE | path join plugin $CODE) ($dst | path join $CODE)
    unit-file $u
    if $u.shape == carrier { write ($dst | path join $PERSONA_FILE) (persona $u) }
}

# This system has no validator (system file, "The gate"). In its place, the unit's code is
# loaded outside the system against a context that only records — by `node`, which the
# start-up code of other systems asks for too. It is not the trial.
def "main validate" [dir: path] {
    let r = (^node ($HERE | path join check.mjs) $dir | complete)
    if $r.exit_code != 0 {
        print ($r.stdout + $r.stderr)
        stop $"($dir | path basename): its code does not pass the loading check"
    }
}

# The one place of the number for this system.
def "main number" [dir: path] {
    let m = ($dir | path join $PACKAGE)
    if ($m | path exists) { print (open $m | get version) }
}

# This system documents no ceiling (system file, "Limits"): nothing stops the passage. What a
# carrier adds to the system prompt is sent at every request — its size is reported.
def "main report" [file: path] {
    for u in (open $file) {
        if $u.shape != carrier { continue }
        let persona = (bytes-of (open --raw ([$u.dir $FOLDER $PERSONA_FILE] | path join)))
        let names = (open ([$u.dir $FOLDER $UNIT_FILE] | path join) | get inject)
        # the skill files whole — a little over the bodies the code adds, a little under with its framing
        let grammars = (if ($names | is-empty) { 0 } else { $names | each {|n| bytes-of (open --raw ([$u.dir skills $n SKILL.md] | path join)) } | math sum })
        info $"($u.unit): carrier — it adds about ($persona + $grammars) bytes to the system prompt of every request under ($SYSTEM): its persona ($persona), and ($names | length) grammars; no ceiling is documented, and none stops the passage"
    }
}

# This system reads no catalog of ours: a unit is reached by its address on a head.
def "main destination" [file: path] { }
def "main head" [file: path] { print "[]" }

# Where this system reads a project's skills: each skill in its own folder there, at the root
# of the repository.
def "main project-skills" [] { print $PROJECT_SKILLS }
