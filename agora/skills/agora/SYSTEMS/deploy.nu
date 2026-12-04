#!/usr/bin/env nu
# deploy — carry the apparatus to one channel of the destination, or to the corpus itself.
#
# DEPLOY, all of it: it is mechanical, and common to every system — a channel is a head of
# the destination, and a unit is one folder there whatever the systems it targets. What the
# system files say under *The gate* and *The comparison*, and nothing else:
#
#   1. the working copy is on the channel's head, and clean — no alignment over work in progress;
#   2. the four-way comparison, apparatus against destination, over what this passage carries;
#   3. refuse a number already served — on this head or another — under another content;
#   4. dry run by default; with --apply, a complete alignment of what git tracks, deletions
#      included — what git ignores at the destination is never touched;
#   5. report what changed, and what remains to commit and push.
#
# What this script does NOT do: package (package.nu does), decide the channel (the review
# does, with the user), commit or push (the operator does — push is conscious).
#
# It knows no system. What a system reads at a head besides the units — a catalog, for one
# that reads one — and where it reads a project's skills, it asks that system's part,
# `<system>/package.nu` beside this script: `head`, `project-skills`, and `number` for the
# number a unit carries.
#
# The destination is reached through $AGORA_DESTINATION, default ~/<destination> — the
# destination's name as the instance writes it, never a machine path written here. Run from
# the corpus's place — the folder that holds MANIFEST.md:
#   nu "<path to>/deploy.nu" <channel> <unit>                  # dry run
#   nu "<path to>/deploy.nu" <channel> <unit> <unit> --apply
#   nu "<path to>/deploy.nu" <other channel> <unit> --apply    # to all: the same unit, on the other head
# A channel is named by its head, or by the catalog name its row gives it.
#
# A unit whose destination is the corpus itself is served to this working copy, as project
# skills at the root of the repository, where each system it targets reads them — the root
# serves wherever the agent starts; --to names another root. The same comparison, bounded to
# the folder of each skill the unit carries:
#   nu "<path to>/deploy.nu" corpus <unit>                     # dry run
#   nu "<path to>/deploy.nu" corpus <unit> --apply

# what the destination holds besides the units, in the apparatus (Agora, "The Destination")
const DESTINATION = "destination"
# the corpus as a destination: its channel row
const CORPUS_DESTINATION = "this corpus"
# where this script lives: each system's part sits in its folder beside it
const HERE = (path self | path dirname)
# the instance, at the head of the corpus's place (Agora, "The Instance")
const INSTANCE = "MANIFEST.md"

def info [text: string]: nothing -> nothing { print $"(ansi yellow)($text)(ansi reset)" }
def stop [text: string] { error make {msg: $text} }

# ---------------------------------------------------------------- the instance

def cells [line: string]: nothing -> list<string> {
    $line | str trim | str trim --char "|" | split row "|" | each {|c| $c | str trim | str trim --char "`" }
}

# The first Markdown table after the line that starts with `marker`, as records.
def table-after [text: string, marker: string]: nothing -> list<record> {
    let lines = ($text | lines)
    let hits = ($lines | enumerate | where {|l| $l.item | str trim | str starts-with $marker })
    if ($hits | is-empty) { return [] }
    let rows = ($lines | skip ($hits.0.index + 1)
        | skip while {|l| not ($l | str trim | str starts-with "|") }
        | take while {|l| $l | str trim | str starts-with "|" })
    if ($rows | length) < 3 { return [] }
    let head = (cells $rows.0)
    $rows | skip 2 | each {|l|
        let c = (cells $l)
        $head | enumerate | reduce --fold {} {|h, acc| $acc | insert $h.item ($c | get --optional $h.index | default "") }
    }
}

# ---------------------------------------------------------------- the parts

# The systems a unit targets: each system file its System cell names, by the file's name.
def systems-of [unit: string, cell: string]: nothing -> list<string> {
    let names = ($cell | parse --regex '(?<s>[a-z0-9-]+)\.md' | get s | uniq)
    if ($names | is-empty) { stop $"($unit): its System cell names no system file — « ($cell) »" }
    for s in $names { if not ($HERE | path join $s package.nu | path exists) { stop $"($unit): it targets ($s), whose file has no part beside it — ($s)/package.nu" } }
    $names
}

# Ask a system's part, and return what it prints.
def --wrapped ask [system: string, ...args]: nothing -> string {
    let r = (do { ^nu ($HERE | path join $system package.nu) ...$args } | complete)
    if $r.exit_code != 0 { stop $"($system): its part stopped at « ($args | first) » — ($r.stderr | str trim)" }
    $r.stdout | str trim
}

# ---------------------------------------------------------------- the destination

def --wrapped git-in [dir: path, ...args]: nothing -> record { ^git -C $dir ...$args | complete }

# The head's content for one unit, as a temporary folder — or null if the head lacks it.
def served [dir: path, ref: string, unit: string]: nothing -> any {
    if (git-in $dir cat-file -e $"($ref):($unit)").exit_code != 0 { return null }
    let tmp = (^mktemp -d | str trim)
    ^git -C $dir archive --format=tar $ref $unit | ^tar -x -C $tmp
    $tmp | path join $unit
}

# A head is read locally if the working copy has it, else from its remote.
def ref-of [dir: path, head: string]: nothing -> any {
    for r in [$head $"origin/($head)"] { if (git-in $dir rev-parse --verify --quiet $r).exit_code == 0 { return $r } }
    null
}

# What git tracks at the destination, under the given paths (all of it with none). Alignment
# reads and deletes through git only: the clean check sees nothing git ignores, so a deletion
# read from the disk would erase, without trace, what the guard never saw.
def tracked [dir: path, ...paths: string]: nothing -> list<string> {
    (^git -C $dir ls-files -z -- ...$paths) | split row (char nul) | where {|f| $f != "" } | sort
}

def files-under [dir: path]: nothing -> list<string> {
    if not ($dir | path exists) { return [] }
    ^find $dir -type f -not -path "*/.git/*" -printf "%P\n" | lines | sort
}

def same-file [a: path, b: path]: nothing -> bool { (^cmp -s $a $b | complete).exit_code == 0 }

def same-tree [a: path, b: path]: nothing -> bool { (^diff -rq $a $b | complete).exit_code == 0 }

# The number a unit carries: the one the manifest of a system it targets gives — the first
# that has one; they agree, PACKAGE sees to it.
def version-in [unit_dir: path, systems: list<string>]: nothing -> string {
    if not ($unit_dir | path exists) { return "" }
    $systems | each {|s| ask $s number ($unit_dir | path expand) } | where {|v| $v != "" } | get --optional 0 | default ""
}

# Serve units to the corpus itself, as project skills, where each system a unit targets reads
# them. No catalog, no head, no cache by number: the folder is ignored by git — serving is an
# installation, each working copy serves itself — so the clean check has no hold there. Its
# place is taken by a bound: nothing is written or removed outside the folder of each skill
# the unit carries.
def deploy-corpus [units: list<string>, systems: record, app: path, apply: bool, base: path]: nothing -> nothing {
    let skills = ($units | each {|u|
        let dir = ($app | path join $u skills)
        if not ($dir | path exists) { stop $"($u) carries no skill — nothing to serve to the corpus" }
        let found = (ls $dir | where type == dir | get name)
        $systems | get $u | each {|sys|
            let root = ($base | path join (ask $sys project-skills))
            $found | each {|s| {unit: $u, skill: ($s | path basename), src: $s, root: $root} }
        } | flatten
    } | flatten)
    let rows = ($skills | each {|s|
        let dst = ($s.root | path join $s.skill)
        let wanted = (files-under $s.src)
        let present = (files-under $dst)
        {
            skill: $s.skill, src: $s.src, dst: $dst, root: $s.root
            added: ($wanted | where {|f| $f not-in $present })
            gone: ($present | where {|f| $f not-in $wanted })
            changed: ($wanted | where {|f| $f in $present and not (same-file ($s.src | path join $f) ($dst | path join $f)) })
        }
    })
    let numbers = ($units | each {|u| $"($u) (version-in ($app | path join $u) ($systems | get $u))" } | str join ", ")
    let roots = ($rows | get root | uniq)
    print $"(ansi cyan)corpus(ansi reset) — project skills in ($roots | str join ', ')"
    for r in $rows {
        print $"  ($r.skill) — ($r.root)"
        print $"    1. to carry \(($r.added | length)\):   ($r.added | str join ', ')"
        print $"    2. without a source here \(($r.gone | length)\): ($r.gone | str join ', ')"
        print $"    3. different \(($r.changed | length)\): ($r.changed | str join ', ')"
    }
    print $"  4. numbers: ($numbers) — not consumed here: nothing caches by number"
    print $"  left alone: whatever else those folders, and the ones that hold them, carry"

    if not $apply { info "dry run — nothing written. --apply aligns."; return }
    for r in $rows {
        for f in $r.gone { rm ($r.dst | path join $f) }
        for f in ($r.added | append $r.changed) { let to = ($r.dst | path join $f); mkdir ($to | path dirname); ^cp ($r.src | path join $f) $to }
        if ($r.dst | path exists) { ^find $r.dst -mindepth 1 -type d -empty -delete }
    }
    info $"aligned: ($rows | get skill | uniq | str join ', ') — an installation, nothing to commit."
}

# Carry the apparatus to one channel. Run from the corpus's place.
def main [
    channel: string                          # the channel, by its head or by its catalog name in the instance — or `corpus`
    ...units: string                         # the units the review sent to this channel
    --apply                                  # align; without it, the dry run only
    --to: string = ""                        # the channel's working copy, default $AGORA_DESTINATION then ~/<destination>; for `corpus`, the root to serve, default the repository's
] {
    if not ($INSTANCE | path exists) { stop $"no ($INSTANCE) here — run from the corpus's place" }
    let text = (open --raw $INSTANCE)
    let apparatus = (table-after $text "**Folders**" | where Folder == apparatus | get --optional Path.0 | default "")
    if $apparatus == "" { stop "the instance names no folder for the apparatus — REVIEW writes it under Units (Agora's template)" }
    let rows = (table-after $text "## Units" | where {|r| $r.Unit != "" })
    let channels = (table-after $text "**Channels**")
    if ($units | is-empty) { stop "name the units the review sent to this channel — nothing leaves by default" }
    for u in $units { if $u not-in ($rows | get Unit) { stop $"($u) is not a unit of the instance" } }
    let systems = ($rows | reduce --fold {} {|r, acc| $acc | insert $r.Unit (systems-of $r.Unit ($r | get --optional System | default "")) })
    let names = ($channels | each {|c| [($c | get --optional Head | default "") ($c | get --optional Catalogue | default "")] } | flatten | where {|n| $n not-in ["" "—"] } | uniq)
    let public = ($channels | where {|c| $c.Destination != $CORPUS_DESTINATION and $channel in [($c | get --optional Head | default "") ($c | get --optional Catalogue | default "")] })
    if ($public | length) > 1 { stop $"($channel) names ($public | length) channels of the instance — name the one by what tells them apart" }
    let target = (if $channel == "corpus" { $CORPUS_DESTINATION } else { $public | get --optional Destination.0 | default "" })
    if $target == "" { stop $"($channel) is not a channel of the instance — declared: ($names | str join ', '), or corpus" }
    # a unit goes only where the instance sends it: to a catalog of its destination, or to the corpus
    for u in $units {
        let d = ($rows | where Unit == $u | get Destination.0)
        if $d != $target { stop $"($u) is served to ($d) — not to (if $channel == 'corpus' { 'the corpus' } else { $channel })" }
    }
    if $channel == "corpus" {
        let app = ($apparatus | path expand)
        for u in $units { if not ($app | path join $u | path exists) { stop $"($u) is not in the apparatus — PACKAGE first" } }
        let base = (if $to != "" { $to | path expand } else { ^git rev-parse --show-toplevel | str trim })
        deploy-corpus $units $systems $app $apply $base
        return
    }
    let declared = ($rows | where Destination == $target | get Unit)
    let row = $public.0
    let head = $row.Head
    # what the apparatus keeps per channel, in a folder named after it — a system's part put it there
    let per_channel = ($channels | where {|c| $c.Destination != $CORPUS_DESTINATION } | each {|c| $c | get --optional Catalogue | default "" } | where {|n| $n not-in ["" "—"] })

    # 1. the working copy: on the channel's head, and clean
    let dest = (if $to != "" { $to } else { $env.AGORA_DESTINATION? | default ($nu.home-dir | path join $target) } | path expand)
    if not ($dest | path join .git | path exists) { stop $"($dest) is not a working copy of the destination" }
    let branch = ((git-in $dest branch --show-current).stdout | str trim)
    if $branch != $head { stop $"($dest) is on ($branch) — the channel ($channel) is served from ($head)" }
    let dirty = ((git-in $dest status --porcelain).stdout | str trim)
    if $dirty != "" { print $dirty; stop $"($dest) has work in progress — not aligned over; commit or set it aside first" }

    # what the apparatus carries for this passage
    let app = ($apparatus | path expand)
    for u in $units { if not ($app | path join $u | path exists) { stop $"($u) is not in the apparatus — PACKAGE first" } }
    let home = ($app | path join $DESTINATION README.md)
    if not ($home | path exists) { stop "the destination's home page is not in the apparatus — DOCUMENT writes it first" }
    let extras = (ls -a ($app | path join $DESTINATION) | where {|e| ($e.name | path basename) not-in $per_channel } | get name)

    # 3. a served number is consumed — on this head and on every other
    for u in $units {
        let v = (version-in ($app | path join $u) ($systems | get $u))
        for c in $channels {
            let ref = (ref-of $dest $c.Head)
            if $ref == null { continue }
            let s = (served $dest $ref $u)
            if $s == null { continue }
            if (version-in $s ($systems | get $u)) == $v and not (same-tree ($app | path join $u) $s) {
                stop $"($u) ($v) is already served on ($c.Head) with another content — PACKAGE must set a new number"
            }
        }
    }

    # 2. the four-way comparison, over what this passage carries
    let wanted = ($units | each {|u| files-under ($app | path join $u) | each {|f| $"($u)/($f)" } } | flatten
        | append ($extras | each {|e| let b = ($e | path basename); if ($e | path type) == dir { files-under $e | each {|f| $"($b)/($f)" } } else { [$b] } } | flatten))
    let present = (tracked $dest ...($units | append ($extras | each {|e| $e | path basename })))
    let src_of = {|f| let top = ($f | split row "/" | first); if $top in $units { $app | path join $f } else { $app | path join $DESTINATION $f } }
    let added = ($wanted | where {|f| $f not-in $present })
    let gone = ($present | where {|f| $f not-in $wanted })
    let changed = ($wanted | where {|f| $f in $present and not (same-file (do $src_of $f) ($dest | path join $f)) })
    # what each system reads at this head besides the units, as it will be once aligned: asked
    # of the part of every system a unit of this destination targets
    let head_files = ($declared | each {|u| $systems | get $u } | flatten | uniq | each {|s|
        let file = (^mktemp --suffix .json | str trim)
        {apparatus: $app, folder: $DESTINATION, dest: $dest, channel: $row, units: ($units | where {|u| $s in ($systems | get $u) }),
         declared: ($declared | where {|u| $s in ($systems | get $u) })} | to json | save --raw --force $file
        let out = (ask $s head $file | from json)
        rm $file
        $out
    } | flatten)
    # what the head tracks without a source: neither a unit, nor a destination file, nor what a
    # system reads there — a remnant of the time the destination was worked in, or a text retouched there
    let keep = ($declared | append ($extras | each {|e| $e | path basename }) | append ($head_files | each {|f| $f.path | split row "/" | first }))
    let strays = (tracked $dest | each {|f| $f | split row "/" | first } | uniq | where {|n| $n not-in $keep })
    let ignored = ((git-in $dest ls-files --others --ignored --exclude-standard --directory).stdout | lines | where {|l| $l != "" })
    # removing an ignore file would expose what it hides — one `git add` from published
    if $apply and ($strays | any {|n| $n == .gitignore }) and ($ignored | is-not-empty) {
        stop $"the .gitignore the alignment removes still hides: ($ignored | str join ', ') — move those out of the working copy first, or declare .gitignore as a destination file"
    }
    let numbers = ($units | each {|u| {unit: $u, served: (version-in ($dest | path join $u) ($systems | get $u)), carried: (version-in ($app | path join $u) ($systems | get $u))} })

    print $"(ansi cyan)($channel)(ansi reset) — head ($head), working copy ($dest)"
    print $"  1. to carry \(($added | length)\):   ($added | str join ', ')"
    print $"  2. without a source here \(($gone | length)\): ($gone | str join ', ')"
    print $"  3. different \(($changed | length)\): ($changed | str join ', ')"
    print $"  4. numbers: ($numbers | each {|n| $'($n.unit) (if $n.served == "" { "—" } else { $n.served }) → ($n.carried)' } | str join ', ')"
    for f in $head_files {
        let at = ($dest | path join $f.path)
        let changed = (not ($at | path exists)) or ((open --raw $at) != $f.text)
        print $"  ($f.path): (if $changed { 'regenerated' } else { 'unchanged' }) — ($f.says)"
    }
    print $"  not from the apparatus, removed by the alignment: (if ($strays | is-empty) { '—' } else { $strays | str join ', ' })"
    print $"  ignored by git, left alone: (if ($ignored | is-empty) { '—' } else { $ignored | str join ', ' })"

    if not $apply { info "dry run — nothing written. --apply aligns."; return }

    # 4. complete alignment of what git tracks, deletions included — file by file, so that
    # nothing git ignores goes with a folder
    for f in ($gone | append (if ($strays | is-empty) { [] } else { tracked $dest ...$strays })) { rm ($dest | path join $f) }
    for f in $wanted { let to = ($dest | path join $f); mkdir ($to | path dirname); ^cp (do $src_of $f) $to }
    for d in ($units | append $strays) { let p = ($dest | path join $d); if ($p | path exists) and ($p | path type) == dir { ^find $p -type d -empty -delete } }
    for f in $head_files { let at = ($dest | path join $f.path); mkdir ($at | path dirname); $f.text | save --raw --force $at }

    # 5. what remains for the operator
    print ((git-in $dest status --short).stdout)
    info $"aligned. Commit and push from ($dest) — that act is yours."
}
