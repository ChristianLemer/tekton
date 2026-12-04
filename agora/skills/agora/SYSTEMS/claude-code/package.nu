#!/usr/bin/env nu
# package — the Claude Code part of PACKAGE.
#
# Called by the common `package.nu`, one level up, for each unit the instance targets at
# this system. The common has already resolved the unit's composition and written what
# every system reads alike — its skills, and the agent file of a persona or of a guardian.
# This part adds only this system's files, as the system file `claude-code.md` declares
# them: the manifest (transformation 6), its section of the inventory from `templates/`, the
# conduct payload and the activation code of a carrier, and, at the destination, the
# catalog of each channel (transformation 8). It runs the system's validator and reports
# what passes its ceilings. It touches nothing another system wrote.
#
# What this system reads of a corpus is in the corpus's one readings file, which the common
# part names: the owner, each unit's description, a persona's glyph — and, under a key of
# its own, the purpose of the catalog.
#
# The calls, each taking the path of a JSON file the common writes, or a unit's folder:
#   inventory <unit.json>     its section of the unit's inventory
#   render <unit.json>        the manifest, and a carrier's payload and handler
#   validate <unit folder>    `claude plugin validate --strict`
#   number <unit folder>      the version the manifest carries, or nothing
#   report <units.json>       skills past the
#                             re-attach ceiling; for a carrier, the sum of its grammars
#   destination <dest.json>   one catalog per channel, in the apparatus
#   head <head.json>          the catalog of one head as it will be once aligned, for DEPLOY
#   project-skills            where this system reads a project's skills

const MANIFEST = [".claude-plugin" "plugin.json"]
const CATALOG = [".claude-plugin" "marketplace.json"]
const PROJECT_SKILLS = ".claude/skills"
# after compaction the system re-attaches only this many tokens of an invoked skill (system file, "Limits")
const REATTACH_CEILING = 5000
# ... within one budget shared by every invoked skill (system file, "Limits")
const REATTACH_BUDGET = 25000
# the ceiling of one hook payload, under which the essence must fit whole (system file, "Limits")
const PAYLOAD_LIMIT = 9500
# where this script lives: templates/ and hooks-handlers/ sit beside it
const HERE = (path self | path dirname)
# the system's readings, at the head of the corpus's place, named after the system file
const SYSTEM = (path self | path dirname | path basename)

def info [text: string]: nothing -> nothing { print $"(ansi yellow)($text)(ansi reset)" }
def stop [text: string] { error make {msg: $text} }

def write [file: path, text: string]: nothing -> nothing {
    mkdir ($file | path dirname)
    $text | save --raw --force $file
}

# What the corpus has read, in the one file the common part names. This system reads there the
# owner, each unit's description and glyph, and — its own key — the catalog's purpose.
def readings [file: path]: nothing -> record {
    let r = (open $file)
    if ($r | get --optional owner) == null { stop $"($file | path basename) holds no owner — the author of every unit, at the head of the file" }
    if ($r | get --optional catalogue | default {} | get --optional description) == null { stop $"($file | path basename) holds no catalogue.description — the purpose of the catalog this system reads" }
    $r
}

def reading [r: record, kind: string, key: string]: nothing -> any {
    let v = ($r | get --optional $kind | default {} | get --optional $key)
    if $v == null { stop $"the readings hold no ($kind).($key) — PACKAGE reads it from the ABOUT.md and writes it there" }
    $v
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

# Transformation 6. `hooks` carries one SessionStart entry per payload injected at session start —
# for a carrier, its persona's essence first; `extra` is free-form metadata the system does not read
# (the carrier does — the glyph). No `settings.agent`: the system announces its withdrawal from plugins.
def manifest [dir: path, unit: string, version: string, r: record, --hooks: record = {}, --extra: record = {}]: nothing -> nothing {
    let about = (reading $r units $unit)
    let m = ({name: $unit} | merge (titled $about) | merge {version: $version, description: $about.description, author: $r.owner}
        | merge (presentation $r $about)
        | merge (if ($extra | is-empty) { {} } else { {metadata: $extra} })
        | merge (if ($hooks | is-empty) { {} } else { {hooks: $hooks} }))
    write ($dir | path join ...$MANIFEST) (($m | to json --indent 2) + "\n")
}

def hook [arg: string, label: string]: nothing -> record {
    {hooks: [{type: command, command: $'node "${CLAUDE_PLUGIN_ROOT}/hooks-handlers/session-start.js" ($arg)', timeout: 5, statusMessage: $"Loading ($label)..."}]}
}

def fill [template: string, values: record]: nothing -> string {
    $values | transpose key value | reduce --fold $template {|it, acc| $acc | str replace --all $"{($it.key)}" $it.value }
}

def template [shape: string]: nothing -> string { open --raw ($HERE | path join templates $"inventory-($shape).md") }

# What the inventory says of the grammars at session start, by the composition's Injects line.
const INJECTED = "**The grammars are injected at session start**, after the conduct, in the order above — each cut by the handler into parts under the ceiling the system file states, one hook entry per part. Decided at the review; revalidated when a grammar changes size or the ceiling moves."
const NOT_INJECTED = "**No grammar is injected at session start.** Their descriptions are present from the first reply; the bodies load when a description triggers, or when the conduct asks for them in full. Decided at the review."

# ---------------------------------------------------------------- a carrier
# The persona holds the main thread by what the hook injects at session start — its essence
# first, without a message, then its conduct, then the grammars when the composition says so
# (Injects), each in the parts the handler cuts, one entry per part, in the reading order.
def render-carrier [u: record, r: record, owner: record]: nothing -> nothing {
    let p = $u.persona
    if ($p.essence | str trim | str length) > $PAYLOAD_LIMIT { stop $"($p.piece): the essence is ($p.essence | str trim | str length) characters — over the ($PAYLOAD_LIMIT) one hook entry carries; the persona's cycle shortens it" }
    # the conduct payload, in a folder the system ignores: a file under agents/ is validated as an agent
    write ([$u.dir persona activation.md] | path join) ($"# ($p.conduct.title)\n\n*($p.conduct.subtitle)*\n\n*Derived, not authored here — `INVENTORY.md` declares the source and what it drops.*\n\n" + $p.conduct.body)

    # the carrier's activation code lives beside the system file and travels with the unit
    let handler = ([$u.dir hooks-handlers session-start.js] | path join)
    mkdir ($handler | path dirname)
    cp ($HERE | path join hooks-handlers session-start.js) $handler

    let about = (reading $r units $u.unit)
    let essence_entry = {type: command, command: 'node "${CLAUDE_PLUGIN_ROOT}/hooks-handlers/session-start.js" --essence', timeout: 5}
    let conduct_hook = (hook (if $u.injects { "--conduct --injected" } else { "--conduct" }) $"($p.name) conduct")
    # the handler reads the unit's manifest when it starts: a manifest without hooks comes first,
    # the one that declares the parts replaces it
    if $u.injects { manifest $u.dir $u.unit $u.version $r }
    let hooks = (if $u.injects {
        let parts = ($u.skills | each {|g|
            let n = (do { with-env {CLAUDE_PLUGIN_ROOT: $u.dir} { ^node $handler --parts $g.name } } | complete)
            if $n.exit_code != 0 { stop $"($u.unit): the handler cannot cut ($g.name) — ($n.stderr | str trim)" }
            1..($n.stdout | str trim | into int) | each {|k| {type: command, command: $'node "${CLAUDE_PLUGIN_ROOT}/hooks-handlers/session-start.js" --grammar-part ($g.name) ($k)', timeout: 5} }
        } | flatten)
        [{hooks: ([$essence_entry] | append $conduct_hook.hooks | append $parts)}]
    } else { [{hooks: ([$essence_entry] | append $conduct_hook.hooks)}] })
    manifest $u.dir $u.unit $u.version $r --hooks {SessionStart: $hooks} --extra (if ($about | get --optional glyph | default "") == "" { {} } else { {glyph: $about.glyph} })
}

# ---------------------------------------------------------------- a method
def render-method [u: record, r: record, owner: record]: nothing -> nothing {
    manifest $u.dir $u.unit $u.version $r
}

# ---------------------------------------------------------------- a method and its guardian
# The guardian is the unit's agent, dispatchable only — no agent setting, no hook, no conduct.
def render-guardian [u: record, r: record, owner: record]: nothing -> nothing {
    manifest $u.dir $u.unit $u.version $r
}

# ---------------------------------------------------------------- the calls

def main [] { stop "a part of PACKAGE — called by the common package.nu, beside this folder" }

# This system's section of the unit's inventory: what it adds, what it does with the unit,
# what it cannot execute. For a carrier, the handler reads the channels table it holds.
def "main inventory" [file: path] {
    let u = (open $file)
    print (match $u.shape {
        carrier => {
            fill (template carrier) {SOURCE: $u.persona.source, MARK: $u.persona.conduct.mark, INJECTED: (if $u.injects { $INJECTED } else { $NOT_INJECTED }),
                CHANNELS: ($u.channels | each {|c| $"| `($c.Catalogue)` | ($c.Serves) |" } | str join "\n")}
        }
        _ => { template $u.shape }
    } | str trim --right)
}

# Write this system's files into one unit.
def "main render" [file: path] {
    let u = (open $file)
    let r = (readings $u.readings)
    let owner = $r.owner
    match $u.shape {
        carrier => { render-carrier $u $r $owner }
        guardian => { render-guardian $u $r $owner }
        method => { render-method $u $r $owner }
        _ => { stop $"($u.unit): a ($u.shape) — no shape the system file describes" }
    }
}

# The system's validator, which must pass without warnings (system file, "The gate"): --strict
# turns its warnings into a failure. The plugin-directory checks it prints besides do not
# change the result, and are not this gate.
def "main validate" [dir: path] {
    let r = (^claude plugin validate --strict $dir | complete)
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

# Skills past the re-attach ceiling: reported, never cut — where a head ends is a decision of
# frequency, the piece's cycle makes it (system file, "Limits"). The measure is the system's
# own projection of each skill's cost on invoke; without it, the step says so and goes on.
# A carrier invokes all its grammars before its first reply, so it pays their sum: for a
# carrier, the sum and the margin left in the budget are always reported — information for
# REVIEW and the pieces' cycles, not a threshold.
def reattach [units: list<record>]: nothing -> nothing {
    for u in $units {
        let skills = ($u.skills | get name)
        if ($skills | is-empty) { continue }
        let r = (do { ^claude --plugin-dir $u.dir plugin details $u.unit } | complete)
        if $r.exit_code != 0 { info $"($u.unit): the system's projection is unavailable — re-attach ceiling not measured"; continue }
        let costs = ($r.stdout | lines | parse --regex '^\s+(?<name>[a-z0-9-]+)\s+~(?<always>[0-9.]+k?)\s+~(?<invoke>[0-9.]+k?)\s*$'
            | where name in $skills
            | each {|row| {name: $row.name, shown: $row.invoke, tokens: (if ($row.invoke | str ends-with "k") { ($row.invoke | str trim --right --char "k" | into float) * 1000 } else { $row.invoke | into float })} })
        for c in ($costs | where tokens > $REATTACH_CEILING) {
            info $"($u.unit): skill ($c.name) costs ~($c.shown) tokens on invoke — past the ($REATTACH_CEILING) re-attached after compaction; the head of its main document is the piece's cycle to cut"
        }
        if $u.shape == carrier {
            let sum = ($costs | get tokens | math sum | math round)
            info $"($u.unit): carrier — its ($costs | length) grammars cost ~($sum) tokens on invoke together, paid at every start; ($REATTACH_BUDGET - $sum) left of the ($REATTACH_BUDGET) re-attach budget for the methods a session invokes — which grammars it takes is REVIEW's, where each head ends is each piece's cycle's"
        }
    }
}

# Report what passes this system's ceilings, without stopping.
def "main report" [file: path] {
    let units = (open $file)
    reattach $units
}

# A catalog entry, from the manifest of the unit a head serves.
def entry [unit: string, dir: path]: nothing -> record {
    let m = (open ($dir | path join ...$MANIFEST))
    {name: $unit, displayName: ($unit | str capitalize), description: $m.description, source: $"./($unit)"}
}

# A channel this system reads a catalog for: one whose row names it.
def cataloged [channels: list<record>]: nothing -> list<record> {
    $channels | where {|c| ($c | get --optional Catalogue | default "") not-in ["" "—"] }
}

# Transformation 8 — one catalog per channel, generated from the units of that channel's
# destination this system is targeted for, and the units' manifests. Nothing about the channel
# but the catalog's name.
def "main destination" [file: path] {
    let d = (open $file)
    let r = (readings $d.readings)
    for c in (cataloged $d.channels) {
        let entries = ($d.units | where destination == $c.Destination | each {|u| entry $u.unit $u.dir })
        let cat = {name: $c.Catalogue, owner: $r.owner, metadata: {description: $r.catalogue.description}, plugins: $entries}
        write ([$d.apparatus $d.folder $c.Catalogue ...$CATALOG] | path join) (($cat | to json --indent 2) + "\n")
    }
    let names = (cataloged $d.channels | get Catalogue)
    if ($names | is-not-empty) { info $"($SYSTEM): catalogs ($names | str join ', ')" }
}

# What a head holds for this system besides the units, once aligned: its catalog, listing the
# units the head will carry — its frame as the apparatus generated it, each entry from the
# manifest of the unit this head will serve; a unit not carried at this passage keeps the
# version, hence the description, it is served with. Printed as JSON: each file by its path
# from the head's root, its text, and a line that says what it lists.
def "main head" [file: path] {
    let h = (open $file)
    if ($h.channel | get --optional Catalogue | default "") in ["" "—"] { print "[]"; return }
    let generated = (open ([$h.apparatus $h.folder $h.channel.Catalogue ...$CATALOG] | path join))
    let after = ($h.declared | where {|u| $u in $h.units or ($h.dest | path join $u | path exists) })
    let entries = ($after | each {|u| entry $u ((if $u in $h.units { $h.apparatus } else { $h.dest }) | path join $u) })
    let text = ((($generated | update plugins $entries) | to json --indent 2) + "\n")
    print ([{path: ($CATALOG | path join), text: $text, says: $"catalog ($h.channel.Catalogue) — ($after | str join ', ')"}] | to json)
}

# Where this system reads a project's skills: each skill in its own folder there, at the root
# of the repository — read from the folder a session starts in and every folder above it.
def "main project-skills" [] { print $PROJECT_SKILLS }
