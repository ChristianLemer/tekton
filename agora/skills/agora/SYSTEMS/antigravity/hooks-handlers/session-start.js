#!/usr/bin/env node
// SessionStart handler — carried into a unit by PACKAGE, invoked by the one command of
// the unit's hooks.json, from the unit's folder.
//
//   session-start.js <grammar> <grammar> …
//
// The persona is not here: its essence and its conduct are in the unit's rule,
// rules/AGENTS.md, which the system loads at every turn and keeps through compaction.
// This handler injects what may be present at start only — the grammars the command
// names, in the order it names them: the corpus's reading order, written by PACKAGE.
// It reads no file another system wrote.
//
// ONE ELEMENT PER GRAMMAR — the system cuts an injected element at 48 908 bytes, and the
// ceiling holds per element, not per hook. A first element says what follows; then each
// grammar goes whole in its own. None is split.
//
// WHAT IS INJECTED IS LOST AT COMPACTION — the system summarises it like an ordinary turn,
// and this hook runs once, at the birth of a conversation. The first element says so: the
// skills stay in the unit, to load a grammar again.
//
// NOTHING IN `metadata`, EVER — any value there makes the hook fail from inside, and
// everything it injected is lost (measured on 1.5.22). Nothing can be shown to the user.
//
// WHAT IT READS — the unit's own manifest, and the SKILL.md of each grammar named. Standard
// input carries the system's payload; its keys move from one version to the next, and
// nothing here needs one: it is not read.
//
// WHAT IT WRITES — one thing: the last number seen, in PLUGIN_DATA/last-version, when the
// system gives the unit a data folder. It is what lets the first element say, once, that
// the unit moved to a new number. A unit placed by hand in a project has no data folder:
// nothing is written and nothing is said. The write never fails the hook.
//
// A HOOK THAT FAILS IS IGNORED, AND NOBODY SEES IT — so a grammar whose file is missing is
// named in the first element rather than failing the others.

const fs = require('fs');
const path = require('path');

const ROOT = process.env.PLUGIN_ROOT || process.cwd();
const DATA = process.env.PLUGIN_DATA || '';
const manifest = JSON.parse(fs.readFileSync(path.join(ROOT, '.antigravity-plugin', 'plugin.json'), 'utf8'));
const UNIT = manifest.name;
const GRAMMARS = process.argv.slice(2);

function stripFrontmatter(content) {
  const lines = content.split('\n');
  let count = 0;
  for (let i = 0; i < lines.length; i++) {
    if (lines[i] === '---') {
      count++;
      if (count === 2) return lines.slice(i + 1).join('\n');
    }
  }
  return content;
}

// The number last seen on this machine, and the move to say once.
function moved() {
  if (!DATA) return '';
  try {
    const file = path.join(DATA, 'last-version');
    const last = fs.existsSync(file) ? fs.readFileSync(file, 'utf8').trim() : '';
    if (last === manifest.version) return '';
    fs.mkdirSync(DATA, { recursive: true });
    fs.writeFileSync(file, manifest.version + '\n');
    return last ? `This is the first session on v${manifest.version} — the unit was at v${last} before.` : '';
  } catch (err) {
    return '';
  }
}

const rule = '='.repeat(70);
const bodies = [];
const missing = [];
for (const name of GRAMMARS) {
  const file = path.join(ROOT, 'skills', name, 'SKILL.md');
  if (!/^[a-z0-9-]+$/.test(name) || !fs.existsSync(file)) { missing.push(name); continue; }
  bodies.push({ name, text: stripFrontmatter(fs.readFileSync(file, 'utf8')).trim() });
}

const move = moved();
const note =
  `${UNIT.toUpperCase()} — plugin v${manifest.version}\n\n` +
  (move ? `${move}\n\n` : '') +
  `--- The grammars you operate by ---\n\n` +
  `This unit carries ${bodies.length} grammars as skills, in this framing order: ` +
  `${bodies.map((b) => `${UNIT}:${b.name}`).join(', ')}. Their bodies follow in this session's context, ` +
  `injected at start — do not load them again now. What is injected at start does not survive ` +
  `compaction: once this conversation has been compacted, load a grammar again from its skill ` +
  `before you act on it.\n` +
  (missing.length ? `\nNot found in this unit, hence not injected: ${missing.join(', ')}.\n` : '');

const elements = [note].concat(bodies.map((b, i) =>
  `${rule}\n${UNIT.toUpperCase()} GRAMMAR — ${b.name.toUpperCase()} (${i + 1} of ${bodies.length}, in full)\n${rule}\n\n${b.text}\n`));

process.stdout.write(JSON.stringify({
  injectSteps: elements.map((text) => ({ systemMessage: { systemMessage: text } })),
}));
