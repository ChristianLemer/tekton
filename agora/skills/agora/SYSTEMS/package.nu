#!/usr/bin/env nu
# package — regenerate the whole apparatus: the common part.
#
# PACKAGE, the mechanical part that every system reads alike. It resolves each unit's
# composition, writes the unit and what all its systems read the same way — its skills, and
# the agent file of a persona or of a guardian — then calls the part of each system the
# instance targets for that unit: `<system>/package.nu`, beside this script. A part adds
# only its own files. This script knows no system: it takes their names from the instance,
# and a system is added or removed with its file and its folder, nothing here.
#
# The script renders shapes — a method, a method and its guardian, a carrier — and
# knows nothing of a corpus's units, pieces or destinations: what a unit takes, in what
# order, with what, it reads in the instance at every passage (Agora, "What PACKAGE
# reads to compose a unit"). A piece's nature is the first word of the Nature line of
# its README, recognised through Agora's lexicon; a composition's rule names a nature
# and families, which resolve through the places of the pieces' folder; a list or an
# addition names pieces by their folder's name; the order is the instance's Reading
# order restricted to the selection. A persona and a guardian are cut at the marks the
# system files set. Where one of these is missing, the passage stops and names it.
#
# The descriptions a skill and an agent carry are readings (Agora, "What PACKAGE reads"):
# they are kept once, at the head of the corpus's place, in `readings.json` — the same for
# every system — and reread against each ABOUT.md at every passage.
#
# A unit carries one inventory, whatever the number of systems it targets: this script
# writes its trunk from `templates/` — what the unit carries, from where, in what order —
# and each targeted system says, under its own heading, what it does with the unit.
#
# Every passage regenerates every unit the instance declares and the files the instance
# names for the destination; each part regenerates what its system reads there: freshness
# is acquired by construction, it is not checked apart. A unit keeps the number it carries
# in the apparatus unless this passage gives it a new one — one number, the same in every
# manifest the unit carries.
#
# What this script does NOT do: review (the instance is read, not confirmed),
# qualify, decide the number, write the home page (DOCUMENT does, in the apparatus's
# destination folder, versioned with it), cut a skill, deploy.
# Judgment stays with the gesture.
#
# A part answers these calls, each with the path of a JSON file as its argument where one
# is given — and nothing else is asked of it:
#   inventory <unit.json>      print this system's section of the unit's inventory
#   render <unit.json>         write this system's files into the unit
#   validate <unit folder>     run the system's own validator, and stop when it does not pass clean
#   number <unit folder>       print the number this system's manifest carries, or nothing
#   report <units.json>        report what passes the system's ceilings, without stopping
#   destination <dest.json>    write what the system reads at the destination besides the units
#
# Run from the corpus's place — the folder that holds MANIFEST.md, which names the folders
# of the pieces and of the apparatus; nothing here knows the workspace around it:
#   nu "<path to>/package.nu"                       # same numbers, everything regenerated
#   nu "<path to>/package.nu" <unit>=<version> <unit>=<version>

# the instance, at the head of the corpus's place (Agora, "The Instance")
const INSTANCE = "MANIFEST.md"
# what the corpus has read for its units, beside the instance: one file for every system
const READINGS = "readings.json"
# where a piece that follows Kyklos keeps its product (Agora, "The Place of the Corpus")
const PRODUCT = "4. Forge"
# the presentation is consumed for metadata and never carried; a deliverable's own
# README is the hub of whoever opens it (system files, "What has no place")
const NOT_CARRIED = ["ABOUT.md" "README.md"]
# what the destination holds besides the units, in the apparatus (Agora, "The Destination")
const DESTINATION = "destination"
# the destination of a unit that serves the corpus itself (Agora, "The corpus itself")
const CORPUS_DESTINATION = "this corpus"
# the marks a persona and a guardian carry, as the system files set them ("Rendering of natures"):
# the conduct beside the persona's main document, starting at its first heading with this prefix;
# the guardian beside the method's main document, its body after the first rule
const ACTIVATION = "ACTIVATION.md"
const CONDUCT_MARK = "## 1."
const GUARDIAN = "GUARDIAN.md"
const RULE = "\n---\n"
# the natures a rendering knows, in the lexicon's first language — a piece may declare them in any of its languages
const NATURES = ["grammar" "method" "persona"]
# where this script lives: each system's part sits in its folder beside it, and Agora's lexicon one level up
const HERE = (path self | path dirname)
const LEXICON = (path self | path dirname | path join .. lexicon.md)

def info [text: string]: nothing -> nothing { print $"(ansi yellow)($text)(ansi reset)" }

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

def stop [text: string] { error make {msg: $text} }

# The systems a unit targets: each system file its System cell names, by the file's name.
def systems-of [unit: string, cell: string]: nothing -> list<string> {
    let names = ($cell | parse --regex '(?<s>[a-z0-9-]+)\.md' | get s | uniq)
    if ($names | is-empty) { stop $"($unit): its System cell names no system file — « ($cell) »" }
    for s in $names {
        if not ($HERE | path join $"($s).md" | path exists) { stop $"($unit): it targets ($s), and Agora has no system file ($s).md" }
        if not ($HERE | path join $s package.nu | path exists) { stop $"($unit): it targets ($s), whose file has no part beside it — ($s)/package.nu" }
    }
    $names
}

def read-instance [file: path]: nothing -> record {
    if not ($file | path exists) {
        if ($file | path dirname | path join AGORA.md | path exists) {
            stop $"no ($file) here, but an AGORA.md — the corpus is in the previous form: rename the instance ($INSTANCE), name its folders, put the destination files in 0. Colophon/ \(Agora's template\)"
        }
        stop $"no instance at ($file) — run from the corpus's place"
    }
    let text = (open --raw $file)
    let folders = (table-after $text "**Folders**")
    let pieces = ($folders | where Folder == pieces | get --optional Path.0 | default "")
    let apparatus = ($folders | where Folder == apparatus | get --optional Path.0 | default "")
    if $pieces == "" or $apparatus == "" { stop "the instance names no folder for the pieces or the apparatus — REVIEW writes them under Units (Agora's template)" }
    if ($text | str contains "\n## Opportunity") and not ($text | str contains "\n## Pauses") {
        stop "the instance is in the previous form (Opportunity, not Pauses) — REVIEW must rewrite it from Agora's template"
    }
    let rows = (table-after $text "## Units" | where {|r| $r.Unit != "" } | each {|r| $r | insert systems (systems-of $r.Unit ($r | get --optional System | default "")) })
    if ($rows | is-empty) { stop "the instance declares no unit" }
    let units = ($rows | get Unit)
    let channels = (table-after $text "**Channels**")
    if ($channels | is-empty) { stop "the instance declares no channel — REVIEW writes them under Units (Agora's template)" }
    # each unit names its destination as a channel row names it
    let known = ($channels | get Destination | uniq)
    for r in $rows { if $r.Destination not-in $known { stop $"($r.Unit): destination ($r.Destination) is not a destination of the channels — declared: ($known | str join ', ')" } }
    let files = (table-after $text "**Destination files**")
    let pauses = (table-after $text "## Pauses" | get --optional Piece | default [] | where {|p| $p not-in ["" "—"] })
    {units: $units, rows: $rows, channels: $channels, files: $files, pauses: $pauses, pieces: $pieces, apparatus: $apparatus,
     order: (reading-order $text), compositions: (compositions $text), dir: ($file | path expand | path dirname)}
}

# The lines of a `## ` section, up to the next one.
def section [text: string, heading: string]: nothing -> list<string> {
    $text | lines | skip until {|l| $l == $heading } | skip 1 | take until {|l| $l | str starts-with "## " }
}

# Reading order: the numbered list of pieces, each by its path relative to the pieces' folder.
def reading-order [text: string]: nothing -> list<string> {
    section $text "## Reading order" | parse --regex '^\d+\.\s+`(?<piece>[^`]+)`' | get piece
}

# Composition: per `### `<unit>``, its Rule, List, Adds and Injects, as written.
def compositions [text: string]: nothing -> record {
    let lines = (section $text "## Composition")
    $lines | enumerate | where {|l| $l.item | str starts-with "### `" } | reduce --fold {} {|h, acc|
        let unit = ($h.item | parse --regex '^### `(?<u>[^`]+)`' | get u.0)
        let block = ($lines | skip ($h.index + 1) | take until {|l| $l | str starts-with "### " })
        let field = {|key| $block | parse --regex ('^- \*\*' + $key + ':\*\*\s*(?<v>.*)$') | get --optional v.0 | default "" }
        $acc | insert $unit {rule: (do $field Rule), list: (do $field List), adds: (do $field Adds), injects: (do $field Injects)}
    }
}

# A composition that names a paused piece stops here: the composition follows the pause, not the reverse.
def unpaused [piece: string, pauses: list<string>]: nothing -> nothing {
    let name = ($piece | path basename)
    if $name in $pauses { stop $"($name) is paused in the instance — the composition of its unit must leave it out first" }
}

# ---------------------------------------------------------------- rendering

# A frontmatter value containing ': ' must be quoted; single quotes, doubled inside.
def quote [v: string]: nothing -> string {
    if ($v | str contains ": ") { "'" + ($v | str replace --all "'" "''") + "'" } else { $v }
}

def frontmatter [name: string, description: string, --skills: list<string> = []]: nothing -> string {
    let head = $"---\nname: ($name)\ndescription: (quote $description)\n"
    # skills: — the listed skills' descriptions, for a system that hands them to the agent at start
    let sk = if ($skills | is-empty) { "" } else { "skills:\n" + ($skills | each {|s| $"  - ($s)\n" } | str join) }
    $head + $sk + "---\n"
}

def write [file: path, text: string]: nothing -> nothing {
    mkdir ($file | path dirname)
    $text | save --raw --force $file
}

def copy-entry [src: path, dst: path]: nothing -> nothing {
    if ($dst | path exists) { stop $"two files of one deliverable land on ($dst)" }
    mkdir ($dst | path dirname)
    cp -r $src $dst
}

# A piece's product, where Kyklos puts it. No fallback to an earlier form: a piece whose
# product is not there stops the passage, named.
def deliverable [piece: string, name: string]: nothing -> path {
    let p = ([$env.PIECES $piece $PRODUCT $name] | path join)
    if not ($p | path exists) { stop $"($piece): no product at ($PRODUCT)/($name)/ — the piece is not in the form its method sets" }
    $p
}

# The same, as an inventory cites it: relative to the pieces' folder.
def source-of [piece: string, name: string]: nothing -> string { $"($piece)/($PRODUCT)/($name)/" }

# A piece's product is the one folder of its Forge level; none, or several, stops the passage.
def product-of [piece: string]: nothing -> string {
    let forge = ([$env.PIECES $piece $PRODUCT] | path join)
    let dirs = (if ($forge | path exists) { ls $forge | where type == dir | get name | each {|d| $d | path basename } } else { [] })
    if ($dirs | length) != 1 { stop $"($piece): ($dirs | length) product folders in ($PRODUCT)/ — one is expected" }
    $dirs.0
}

# The places of the pieces' folder, and the name each is recognised by — its folder name
# without the letter that orders it ("c. <Family>" → "<Family>").
def places []: nothing -> list<record> {
    ls $env.PIECES | where type == dir | get name | each {|d|
        let folder = ($d | path basename)
        {folder: $folder, name: ($folder | str replace --regex '^[a-z0-9]+\.\s+' '')}
    }
}

# Every piece, as `<place>/<piece>`.
def all-pieces []: nothing -> list<string> {
    places | each {|p| ls ([$env.PIECES $p.folder] | path join) | where type == dir | get name | each {|d| $"($p.folder)/($d | path basename)" } } | flatten
}

# The natures, as Agora's lexicon writes them: each known nature with all its translations.
def natures []: nothing -> list<record> {
    let rows = (open --raw $LEXICON | lines | where {|l| $l | str starts-with "|" } | each {|l| cells $l })
    $NATURES | each {|n|
        let row = ($rows | where {|r| ($r | get --optional 0 | default "") == $n })
        if ($row | is-empty) { stop $"Agora's lexicon has no row for the nature ($n)" }
        {nature: $n, words: ($row.0 | each {|w| $w | str lowercase })}
    }
}

# A piece's nature: the first word of the Nature line its README declares, under État or
# Status, recognised through the lexicon. Absent or unknown, the passage stops.
def nature-of [piece: string]: nothing -> string {
    let readme = ([$env.PIECES $piece README.md] | path join)
    let text = (if ($readme | path exists) { open --raw $readme } else { "" })
    let state = ($text | lines | skip until {|l| $l =~ '^## (État|Etat|Status|State)\b' } | skip 1 | take until {|l| $l | str starts-with "## " })
    let value = ($state | parse --regex '\*\*Nature\*\*\s*[—–:-]+\s*(?<v>.*)$' | get --optional v.0 | default "")
    if $value == "" { stop $"($piece): its README declares no nature — a Nature line under État or Status" }
    let word = ($value | split row --regex '[\s.,:;—–()]+' | where {|w| $w != "" } | first | str lowercase)
    let hit = (natures | where {|n| $word in $n.words })
    if ($hit | is-empty) { stop $"($piece): its declared nature « ($word) » is none the lexicon knows — ($NATURES | str join ', ')" }
    $hit.0.nature
}

# A rule — « every grammar of the families <A> and <B> » — names a nature
# and families: each family must be a place of the pieces' folder, and every piece in it
# that declares that nature is selected.
def by-rule [unit: string, rule: string]: nothing -> list<string> {
    let parsed = ($rule | parse --regex '^every\s+(?<n>\S+)\s+of\s+(?:the\s+)?famil(?:y|ies)\s+(?<f>.+)$')
    if ($parsed | is-empty) { stop $"($unit): its rule names no nature and families — « ($rule) »" }
    let nature = ($parsed.0.n | str lowercase)
    if $nature not-in $NATURES { stop $"($unit): its rule names the nature ($nature), none a rendering knows — ($NATURES | str join ', ')" }
    let families = ($parsed.0.f | split row --regex ',\s*|\s+and\s+' | each {|f| $f | str trim | str trim --char "`" } | where {|f| $f != "" })
    let ps = (places)
    $families | each {|f|
        let hit = ($ps | where {|p| $p.name == $f or ($p.name | str ends-with $" ($f)") })
        if ($hit | is-empty) { stop $"($unit): the family ($f) its rule names is no place of the pieces' folder" }
        let folder = $hit.0.folder
        ls ([$env.PIECES $folder] | path join) | where type == dir | get name | each {|d| $"($folder)/($d | path basename)" }
            | where {|p| (nature-of $p) == $nature }
    } | flatten
}

# The readings every unit takes its descriptions from: one file beside the instance. A file
# under the name of a system is the former form, one per system: the passage stops on it.
def readings-file [systems: list<string>]: nothing -> string {
    if ($READINGS | path exists) { return $READINGS }
    let former = ($systems | each {|s| $"($s).json" } | where {|f| $f | path exists })
    if ($former | is-not-empty) { stop $"($former | str join ', ') beside ($INSTANCE): the readings of one system, the former form — one file for every system now, ($READINGS), in the form the method's detail gives" }
    stop $"no ($READINGS) beside ($INSTANCE) — what the corpus has read for its units, in the form the method's detail gives"
}

# A key a unit asks for and the readings file does not hold stops the passage.
def reading [file: string, kind: string, key: string]: nothing -> any {
    let v = (open $file | get --optional $kind | default {} | get --optional $key)
    if $v == null { stop $"($file) holds no ($kind).($key) — PACKAGE reads it from the ABOUT.md and writes it there" }
    $v
}

# A list, or an addition, names pieces by their folder's name.
def named-in [text: string]: nothing -> list<string> {
    all-pieces | where {|p| $text | str contains ($p | path basename) }
}

# The unit's order: the instance's Reading order, restricted to the selection. A selected
# piece the order does not place stops the passage.
def ordered [unit: string, selection: list<string>, order: list<string>]: nothing -> list<string> {
    for p in $selection { if $p not-in $order { stop $"($unit): ($p) is selected and Reading order does not place it — REVIEW places it" } }
    $order | where {|p| $p in $selection }
}

def unit-dir [unit: string]: nothing -> path { [$env.APPARATUS $unit] | path join }

def revision []: nothing -> string { ^git rev-parse --short HEAD | str trim }

# Grammar and method render the same way: one skill, the main document as body, and
# everything else the deliverable carries beside it, each at its place — placement is the
# author's promise of use, and the body's links resolve unchanged. Returns what was carried.
def skill [unit: string, name: string, src: path, main: string, description: string, --exclude: list<string> = []]: nothing -> list<string> {
    let dst = ([(unit-dir $unit) skills $name] | path join)
    write ($dst | path join SKILL.md) ((frontmatter $name $description) + (open --raw ($src | path join $main)))
    ls $src | sort-by name | each {|e|
        let base = ($e.name | path basename)
        if $base == $main or $base in $NOT_CARRIED or $base in $exclude { return [] }
        copy-entry $e.name ($dst | path join $base)
        [(if $e.type == dir { $base + "/" } else { $base })]
    } | flatten
}

# A persona's title and the italic subtitle under it, at the head of a document — the marks
# the persona declares; missing, the passage stops.
def title-block [piece: string, file: string, text: string]: nothing -> record {
    let ls = ($text | lines)
    let title = ($ls | where {|l| $l | str starts-with "# " } | get --optional 0 | default "" | str replace "# " "")
    let sub = ($ls | skip while {|l| not ($l | str starts-with "# ") } | skip 1 | where {|l| $l | str trim | is-not-empty } | get --optional 0 | default "" | str trim)
    if $title == "" or not ($sub =~ '^\*[^*].*[^*]\*$') { stop $"($piece): ($file) has no title and italic subtitle at its head — the marks it declares" }
    {title: $title, subtitle: ($sub | str trim --char "*")}
}

# ---------------------------------------------------------------- the three shapes
# Each writes what every system reads alike, and returns what a part needs to add its own:
# the skills in order, with where each comes from and what it carries; and, for a persona or
# a guardian, the texts cut at their marks.

# A persona that holds the main thread and carries grammars as skills. Its grammars are
# the composition's rule resolved, in the corpus's reading order; the persona is the piece
# its addition names. Address, essence and conduct are cut where the persona declares.
def compose-carrier [unit: string, readings: string, inst: record, persona_piece: string]: nothing -> record {
    let comp = ($inst.compositions | get $unit)
    if $comp.rule == "" { stop $"($unit): a carrier takes its grammars by a rule — its composition has none" }
    let selection = (by-rule $unit $comp.rule | where {|p| ($p | path basename) not-in $inst.pauses })
    if ($selection | any {|p| (nature-of $p) != grammar }) { stop $"($unit): a carrier carries grammars — its rule selects another nature" }
    let grammars = (ordered $unit $selection $inst.order | each {|piece|
        let upper = (product-of $piece)
        {name: ($upper | str lowercase), piece: $piece, upper: $upper, family: (places | where folder == ($piece | path dirname) | get name.0)}
    })
    let piece = $persona_piece
    unpaused $piece $inst.pauses
    let skills = ($grammars | each {|g|
        let carried = (skill $unit $g.name (deliverable $g.piece $g.upper) $"($g.upper).md" (reading $readings skills $g.name))
        {name: $g.name, family: $g.family, source: (source-of $g.piece $g.upper), carried: $carried}
    })

    # the persona, at the marks it declares: the address from its title and subtitle, the essence
    # from its first section heading, the conduct from its first executable heading
    let upper = (product-of $piece)
    let persona = ($upper | str lowercase)
    let src = (deliverable $piece $upper)
    let essence = (open --raw ($src | path join $"($upper).md"))
    let head = (title-block $piece $"($upper).md" $essence)
    let start = ($essence | str index-of "\n## ")
    if $start < 0 { stop $"($piece): ($upper).md has no section heading — the essence starts at its first" }
    let body = ($essence | str substring ($start + 1)..)
    let sub = ($head.subtitle | str trim --right --char ".")
    let opening = $"You are ($head.title) — ($sub | str substring 0..0 | str lowercase)($sub | str substring 1..)."
    let agent_body = $"# ($head.title)\n\n($opening)\n\n" + $body
    write ([(unit-dir $unit) agents $"($persona).md"] | path join) ((frontmatter $persona (reading $readings agents $persona) --skills ($skills | each {|s| $"($unit):($s.name)" })) + "\n" + $agent_body)
    if not ($src | path join $ACTIVATION | path exists) { stop $"($piece): no ($ACTIVATION) beside its main document — the conduct the system files' marks expect" }
    let conduct = (open --raw ($src | path join $ACTIVATION))
    let chead = (title-block $piece $ACTIVATION $conduct)
    let cut = ($conduct | str index-of $"\n($CONDUCT_MARK)")
    if $cut < 0 { stop $"($piece): ($ACTIVATION) has no heading starting « ($CONDUCT_MARK) » — the conduct starts there" }
    {skills: $skills, injects: (injects-grammars $comp),
     persona: {name: $persona, piece: $piece, source: (source-of $piece $upper), essence: $agent_body,
               conduct: {title: $chead.title, subtitle: $chead.subtitle, mark: $CONDUCT_MARK, body: ($conduct | str substring ($cut + 1)..)}}}
}

# Whether a carrier's composition injects its grammars at session start: its Injects line,
# written by REVIEW. Absent, or « nothing », the grammars stay skills, loaded by the model.
def injects-grammars [comp: record]: nothing -> bool {
    let v = ($comp | get --optional injects | default "" | str trim | str lowercase)
    $v != "" and not ($v | str starts-with "nothing")
}

# One piece, a method or a grammar, nothing added: one skill — or one skill per profile when
# the deliverable is partitioned into profiles, each with its own presentation. Whatever the
# unit: a unit more of this shape is a line more in the instance, nothing here.
def compose-method [unit: string, readings: string, inst: record]: nothing -> record {
    let comp = ($inst.compositions | get $unit)
    let piece = (the-method $unit $inst)
    let upper = (product-of $piece)
    let base = (deliverable $piece $upper)
    let found = (ls $base | where type == dir | where {|e| ($e.name | path join ABOUT.md | path exists) } | get name | each {|e| $e | path basename })
    # profiles in the order the composition names them, the others after
    let named = ($comp.list | str lowercase)
    let profiles = ($found | sort-by {|p| let i = ($named | str index-of ($p | str lowercase)); if $i < 0 { 1000000 } else { $i } })
    let skills = (if ($profiles | is-empty) {
        let name = ($upper | str lowercase)
        let carried = (skill $unit $name $base $"($upper).md" (reading $readings skills $name))
        [{name: $name, source: (source-of $piece $upper), carried: $carried}]
    } else {
        $profiles | each {|prof|
            unpaused $prof $inst.pauses
            let name = ($prof | str lowercase)
            let carried = (skill $unit $name ($base | path join $prof) $"($prof).md" (reading $readings skills $name))
            {name: $name, source: $"(source-of $piece $upper)($prof)/", carried: $carried}
        }
    })
    {skills: $skills, profiles: ($profiles | length)}
}

# The one piece a unit of one skill carries, by its list or its rule. Grammar and method render
# alike; a guardian holds a method only.
def the-method [unit: string, inst: record, --natures: list<string> = ["grammar" "method"]]: nothing -> string {
    let comp = ($inst.compositions | get $unit)
    let pieces = (if $comp.rule != "" { by-rule $unit $comp.rule } else { named-in $comp.list })
    if ($pieces | length) != 1 { stop $"($unit): its composition names ($pieces | length) pieces — a method unit carries one: « ($comp.list)($comp.rule) »" }
    let piece = $pieces.0
    unpaused $piece $inst.pauses
    let n = (nature-of $piece)
    if $n not-in $natures { stop $"($unit): ($piece) declares itself a ($n) — this shape carries a ($natures | str join ' or ')" }
    $piece
}

# One method, and the guardian that holds it, added by the instance: the skill, without the
# guardian; the guardian as the unit's agent, dispatchable only. Its marks are the system
# files': GUARDIAN.md beside the main document, its body after the first rule, under the main
# document's title.
def compose-guardian [unit: string, readings: string, inst: record]: nothing -> record {
    let piece = (the-method $unit $inst --natures [method])
    let upper = (product-of $piece)
    let name = ($upper | str lowercase)
    let main = $"($upper).md"
    let src = (deliverable $piece $upper)
    if not ($src | path join $GUARDIAN | path exists) { stop $"($unit): it adds a guardian, and ($piece) carries no ($GUARDIAN) beside its main document" }
    # the guardian renders elsewhere — as the unit's agent — so it is not carried beside the skill
    let carried = (skill $unit $name $src $main (reading $readings skills $name) --exclude [$GUARDIAN])
    let guardian = (open --raw ($src | path join $GUARDIAN))
    let at = ($guardian | str index-of $RULE)
    if $at < 0 { stop $"($piece): ($GUARDIAN) has no rule `---` — its body starts after the first" }
    let body = ($guardian | str substring ($at + ($RULE | str length)).. | str trim --left --char "\n")
    let title = (open --raw ($src | path join $main) | lines | where {|l| $l | str starts-with "# " } | get --optional 0 | default "")
    if $title == "" { stop $"($piece): ($main) has no title — the guardian takes it" }
    write ([(unit-dir $unit) agents $"($name).md"] | path join) ((frontmatter $name (reading $readings agents $name)) + $"\n($title)\n\n" + $body)
    {skills: [{name: $name, source: (source-of $piece $upper), carried: $carried}],
     guardian: {name: $name, main: $main, file: $GUARDIAN, source: (source-of $piece $upper)}}
}

# A unit's shape, read in its composition and in the natures of its pieces — never in its
# name. « nothing », and whatever the instance says after it, adds nothing; a piece the
# addition names that declares itself a persona makes a carrier, when the composition says it
# holds the main thread; the word guardian, a method and its guardian. Anything else is a
# shape no rendering knows yet.
def shape [unit: string, inst: record]: nothing -> record {
    let comp = ($inst.compositions | get --optional $unit)
    if $comp == null { stop $"($unit): no composition in the instance" }
    let adds = ($comp.adds | str trim)
    let low = ($adds | str lowercase)
    if $adds == "" or ($low | str starts-with "nothing") { return {shape: method} }
    let personas = (named-in $adds | where {|p| (nature-of $p) == persona })
    if ($personas | length) > 1 { stop $"($unit): its addition names ($personas | length) personas — a carrier carries one: « ($adds) »" }
    if ($personas | length) == 1 {
        if ($low | str contains "does not hold the main thread") { stop $"($unit): it adds a persona that does not hold the main thread — no shape the system files describe renders that" }
        if not ($low | str contains "holds the main thread") { stop $"($unit): it adds a persona, and its composition does not say whether it holds the main thread — REVIEW writes it" }
        return {shape: carrier, persona: $personas.0}
    }
    if ($low | str contains "guardian") { return {shape: guardian} }
    stop $"($unit): it adds « ($adds) » — no shape the system files describe renders that"
}

# ---------------------------------------------------------------- the parts

def part [system: string]: nothing -> path { $HERE | path join $system package.nu }

# Call a system's part, and stop where it stops. What it prints is shown as it comes.
def --wrapped ask [system: string, ...args]: nothing -> nothing {
    let r = (do { ^nu (part $system) ...$args } | complete)
    if ($r.stdout | str trim) != "" { print ($r.stdout | str trim --right) }
    if $r.exit_code != 0 { stop $"($system): its part stopped at « ($args | first) » — ($r.stderr | str trim)" }
}

# The number a unit carries in the apparatus: the one its manifests agree on.
def numbers-in [unit: string, systems: list<string>]: nothing -> list<record> {
    $systems | each {|s|
        let r = (do { ^nu (part $s) number (unit-dir $unit | path expand) } | complete)
        if $r.exit_code != 0 { stop $"($s): its part cannot read the number of ($unit) — ($r.stderr | str trim)" }
        {system: $s, version: ($r.stdout | str trim)}
    }
}

def current-version [unit: string, systems: list<string>]: nothing -> string {
    let found = (numbers-in $unit $systems | where version != "" | get version | uniq)
    if ($found | is-empty) { stop $"($unit) is packaged for the first time — give it a number: ($unit)=<version>" }
    if ($found | length) > 1 { stop $"($unit) carries ($found | str join ' and ') in the apparatus — one number for the unit: give it, ($unit)=<version>" }
    $found.0
}

# Call a system's part for what it prints, and stop where it stops.
def --wrapped tell [system: string, ...args]: nothing -> string {
    let r = (do { ^nu (part $system) ...$args } | complete)
    if $r.exit_code != 0 { stop $"($system): its part stopped at « ($args | first) » — ($r.stderr | str trim)" }
    $r.stdout | str trim
}

# ---------------------------------------------------------------- the inventory
# One per unit: the trunk says what the unit carries, from where, in what order; each system
# the unit targets adds what it does with it. Written before the parts render: a part may
# read it.

def fill [template: string, values: record]: nothing -> string {
    $values | transpose key value | reduce --fold $template {|it, acc| $acc | str replace --all $"{($it.key)}" $it.value }
}

def carried-list [carried: list<string>]: nothing -> string {
    if ($carried | is-empty) { "—" } else { $carried | each {|c| $'`($c)`' } | str join ", " }
}

def composition-line [comp: record]: nothing -> string { if $comp.rule != "" { $"rule: ($comp.rule)" } else { $"list: ($comp.list)" } }

def inventory [u: record, sections: list<string>]: nothing -> nothing {
    let trunk = (open --raw ($HERE | path join templates $"inventory-($u.shape).md"))
    let values = (match $u.shape {
        carrier => {
            {PERSONA: $u.persona.name, N: ($u.skills | length | into string), RULE: $u.composition.rule, SOURCE: $u.persona.source,
             ROWS: ($u.skills | enumerate | each {|s| $"| ($s.index + 1) | `($s.item.name)` | ($s.item.family) |" } | str join "\n"),
             PROV: ($u.skills | each {|s| $"| `($s.name)` | `($s.source)` | (carried-list $s.carried) |" } | str join "\n")}
        }
        guardian => {
            let g = $u.guardian
            {NAME: $g.name, MAIN: $g.main, GUARDIAN: $g.file, SOURCE: $g.source, COMPOSITION: (composition-line $u.composition), ADDS: $u.composition.adds,
             REFS: ($u.skills.0.carried | each {|c| $"| `skills/($g.name)/($c)` | `($c)` | copied as-is |" } | str join "\n")}
        }
        method => {
            {SHAPE: (if $u.profiles == 0 { "one method, one skill" } else { $"one method, ($u.profiles) profiles — one skill each" }), COMPOSITION: (composition-line $u.composition),
             ROWS: ($u.skills | each {|s| $"| `($s.name)` | `($s.source)` | (carried-list $s.carried) |" } | str join "\n")}
        }
    })
    write ($u.dir | path join INVENTORY.md) (fill $trunk ($values | merge {UNIT: $u.unit, REV: $u.revision, SYSTEMS: ($sections | str join "\n\n")}))
}

def context [data: any]: nothing -> path {
    let f = (^mktemp --suffix .json | str trim)
    $data | to json | save --raw --force $f
    $f
}

# The files the instance names for the destination, copied from their source beside it (0. Colophon/).
def destination-files [files: list<record>, dir: path]: nothing -> nothing {
    for f in $files {
        let src = ($dir | path join $f.Source)
        if not ($src | path exists) { stop $"the instance names ($f.File) for the destination, from ($f.Source) — absent" }
        let dst = ([$env.APPARATUS $DESTINATION $f.File] | path join)
        mkdir ($dst | path dirname)
        cp $src $dst
    }
}

# Regenerate the whole apparatus. Run from the corpus's place.
def main [
    ...bumps: string                         # unit=version, for each unit whose number changes at this passage
    --no-validate                            # skip the systems' validators — only to inspect a rendering
] {
    let inst = (read-instance $INSTANCE)
    $env.APPARATUS = $inst.apparatus
    $env.PIECES = $inst.pieces
    let given = ($bumps | each {|b| let p = ($b | split row "="); if ($p | length) != 2 { stop $"not unit=version: ($b)" }; {unit: $p.0, version: $p.1} })
    for g in $given { if $g.unit not-in $inst.units { stop $"($g.unit) is not a unit of the instance" } }
    let versions = ($inst.rows | each {|row|
        let g = ($given | where unit == $row.Unit)
        {unit: $row.Unit, systems: $row.systems, destination: $row.Destination, version: (if ($g | is-empty) { current-version $row.Unit $row.systems } else { $g.0.version })}
    })
    let rev = (revision)

    let units = ($versions | each {|v|
        let readings = (readings-file $v.systems)
        rm -rf (unit-dir $v.unit)
        let s = (shape $v.unit $inst)
        # a unit served to the corpus is installed as project skills: nothing but skills can go
        # there — rather stop than serve it amputated of an agent or of what holds a session
        if $v.destination == $CORPUS_DESTINATION and $s.shape != method { stop $"($v.unit) serves ($CORPUS_DESTINATION), installed as project skills — a ($s.shape) carries more than skills" }
        let made = (match $s.shape {
            carrier => { compose-carrier $v.unit $readings $inst $s.persona }
            guardian => { compose-guardian $v.unit $readings $inst }
            method => { compose-method $v.unit $readings $inst }
        })
        let unit = ({unit: $v.unit, version: $v.version, shape: $s.shape, dir: (unit-dir $v.unit | path expand), systems: $v.systems,
            destination: $v.destination, channels: ($inst.channels | where Destination == $v.destination),
            composition: ($inst.compositions | get $v.unit), revision: $rev, corpus: $inst.dir,
            readings: ($readings | path expand)} | merge $made)
        let file = (context $unit)
        inventory $unit ($v.systems | each {|s| tell $s inventory $file })
        for s in $v.systems { ask $s render $file }
        let numbers = (numbers-in $v.unit $v.systems)
        for n in $numbers { if $n.version != $v.version { stop $"($v.unit): ($n.system) carries « ($n.version) » where the unit's number is ($v.version) — one number for the unit" } }
        if not $no_validate { for s in $v.systems { ask $s validate $unit.dir } }
        rm $file
        $unit
    })

    let systems = ($versions | get systems | flatten | uniq)
    for s in $systems {
        let file = (context ($units | where {|u| $s in $u.systems }))
        ask $s report $file
        rm $file
    }

    # what the destination holds besides the units — the home page is DOCUMENT's, kept as it is:
    # written by judgment, its only source is this folder under version control
    let dest = ([$env.APPARATUS $DESTINATION] | path join)
    if ($dest | path exists) { ls -a $dest | where {|e| ($e.name | path basename) != "README.md" } | each {|e| rm -rf $e.name } | ignore }
    destination-files $inst.files $inst.dir
    for s in $systems {
        let file = (context {apparatus: ($inst.apparatus | path expand), folder: $DESTINATION, corpus: $inst.dir, readings: ($READINGS | path expand),
            channels: ($inst.channels | where {|c| $c.Destination != $CORPUS_DESTINATION }), units: ($units | where {|u| $s in $u.systems and $u.destination != $CORPUS_DESTINATION } | select unit dir destination)})
        ask $s destination $file
        rm $file
    }

    let summary = ($versions | each {|v| $"($v.unit) ($v.version)" } | str join ", ")
    info $"apparatus regenerated in ($inst.apparatus) at corpus revision ($rev): ($summary); systems: ($systems | str join ', ')"
}
