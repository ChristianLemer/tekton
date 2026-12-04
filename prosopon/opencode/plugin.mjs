// The code of a unit under OpenCode — carried into the unit by PACKAGE, the same file in
// every unit. It names no unit: it reads, beside itself, what PACKAGE wrote of this one.
//
//   opencode/unit.json     the unit's name, number and shape; its skills; for a carrier the
//                          grammars to add to the system prompt, in the reading order; for a
//                          method with a guardian, the guardian's name
//   opencode/persona.md    a carrier's essence, a rule, then its conduct — assembled by PACKAGE
//
// and, of what the common part wrote for every system: skills/<skill>/SKILL.md, and the
// agent file of a guardian. It reads no file another system wrote for itself.
//
// WHAT IT DOES
//   - registers each skill under <unit>:<skill> — the name the instructions of a piece write;
//   - for a carrier, adds to the system prompt of every request — loop, compaction summary,
//     generation — the essence, the conduct, then the grammars. The system prompt is rebuilt
//     at each request: nothing is to be put back after a compaction;
//   - never in a delegated session: a persona that holds the main thread is not dispatched;
//   - for a guardian, registers its agent, dispatchable only;
//   - for a carrier, says a move to a new number once, to the model, in the launch that
//     first sees it. A unit without a persona adds nothing to the system prompt: it says
//     no move, and keeps nothing.
//
// IN DOUBT IT ABSTAINS — a session whose mother cannot be read receives nothing.
//
// AN ERROR HERE DISABLES THE WHOLE UNIT, AND NOBODY SEES IT — so every registration and
// every hook has its own guard, and whatever the system no longer offers is skipped.
//
// NO DEPENDENCY — nothing is imported but what the runtime carries.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.dirname(HERE);
// unreadable, the unit registers nothing — and loading it still does not throw
const UNIT = (() => {
  try {
    const u = JSON.parse(fs.readFileSync(path.join(HERE, 'unit.json'), 'utf8'));
    if (typeof u?.unit === 'string' && u.unit) return u;
  } catch { /* below */ }
  return { unit: path.basename(ROOT), version: '', shape: '', skills: [] };
})();
const list = (v) => (Array.isArray(v) ? v.filter((n) => typeof n === 'string') : []);
const RULE = '='.repeat(70);
// the requests a persona must be present in; each kind has its own hook
const REQUESTS = ['context', 'compaction', 'generate'];

function read(...parts) { return fs.readFileSync(path.join(ROOT, ...parts), 'utf8'); }

// A file's frontmatter and its body. Values are read as PACKAGE writes them: plain, or in
// single quotes, doubled inside.
function split(text) {
  const lines = text.split('\n');
  if (lines[0] !== '---') return { meta: {}, body: text };
  const end = lines.indexOf('---', 1);
  if (end < 0) return { meta: {}, body: text };
  const meta = {};
  for (const line of lines.slice(1, end)) {
    const m = /^([A-Za-z][\w-]*):\s?(.*)$/.exec(line);
    if (!m) continue;
    let v = m[2];
    if (v.length > 1 && v.startsWith("'") && v.endsWith("'")) v = v.slice(1, -1).replace(/''/g, "'");
    meta[m[1]] = v;
  }
  return { meta, body: lines.slice(end + 1).join('\n') };
}

function attempt(fn) { try { return fn(); } catch { return undefined; } }

// What a carrier adds to the system prompt: one part for the persona, one per grammar.
function parts(move) {
  if (UNIT.shape !== 'carrier') return [];
  const persona = attempt(() => read('opencode', 'persona.md'));
  if (!persona) return [];
  const bodies = [];
  const missing = [];
  for (const name of list(UNIT.inject)) {
    const text = attempt(() => split(read('skills', name, 'SKILL.md')).body.trim());
    if (text) bodies.push({ name, text }); else missing.push(name);
  }
  const head =
    `${RULE}\n${UNIT.unit.toUpperCase()} — plugin v${UNIT.version}\n${RULE}\n\n` +
    (move ? `${move}\n\n` : '') + persona.trim() + '\n' +
    (bodies.length
      ? `\n--- The grammars you operate by ---\n\n` +
        `This unit carries ${bodies.length} grammars as skills, in this framing order: ` +
        `${bodies.map((b) => `${UNIT.unit}:${b.name}`).join(', ')}. Their bodies follow in this system prompt, ` +
        `at every request — do not load them again; the skills stay within reach to read what a grammar carries beside its body.\n`
      : '') +
    (missing.length ? `\nNot found in this unit, hence not added: ${missing.join(', ')}.\n` : '');
  return [head].concat(bodies.map((b, i) =>
    `${RULE}\n${UNIT.unit.toUpperCase()} GRAMMAR — ${b.name.toUpperCase()} (${i + 1} of ${bodies.length}, in full)\n${RULE}\n\n${b.text}\n`));
}

// The number last seen on this machine, and the move to say once.
async function moved(ctx) {
  try {
    if (!ctx.storage?.get || !ctx.storage?.set) return '';
    const last = await ctx.storage.get('last-version');
    if (last === UNIT.version) return '';
    await ctx.storage.set('last-version', UNIT.version);
    return typeof last === 'string' && last
      ? `This is the first launch on v${UNIT.version} — the unit was at v${last} before.` : '';
  } catch { return ''; }
}

export default {
  id: UNIT.unit,
  async setup(ctx) {
    // the skills, each in its own guard: one refused takes away that one only
    if (ctx.skill?.transform) {
      const skills = [];
      for (const name of list(UNIT.skills)) {
        const file = path.join(ROOT, 'skills', name, 'SKILL.md');
        const s = attempt(() => split(fs.readFileSync(file, 'utf8')));
        // the name is the prefixed identifier: the system reads a name as a label only
        if (s) skills.push({ id: `${UNIT.unit}:${name}`, name: `${UNIT.unit}:${name}`, description: s.meta.description || '', path: file, content: s.body });
      }
      try {
        await ctx.skill.transform((editor) => {
          for (const s of skills) { try { editor.add(s); } catch { /* that skill only */ } }
        });
      } catch { /* the unit goes on without its skills */ }
    }

    // the guardian of a method: an agent, dispatchable only
    if (typeof UNIT.guardian === 'string' && UNIT.guardian && ctx.agent?.transform) {
      const g = attempt(() => split(read('agents', `${UNIT.guardian}.md`)));
      if (g) {
        try {
          await ctx.agent.transform((editor) => {
            try {
              editor.update(UNIT.guardian, (agent) => {
                agent.description = g.meta.description || '';
                agent.mode = 'subagent';
                agent.system = g.body.trim();
              });
            } catch { /* no guardian */ }
          });
        } catch { /* no guardian */ }
      }
    }

    // the persona, in the system prompt of every request of a session that has no mother
    // — and whose mother can be read: without that reading, nothing is added at all
    if (UNIT.shape === 'carrier' && ctx.session?.hook && ctx.session?.get) {
      let added = [];
      try { added = parts(await moved(ctx)); } catch { added = []; }
      if (!added.length) return;
      const mark = added[0].slice(0, added[0].indexOf('\n', RULE.length + 1));
      // what is known of a session's mother; a reading that fails is not kept, and counts as delegated
      const known = new Map();
      const isDelegated = async (sessionID) => {
        if (known.has(sessionID)) return known.get(sessionID);
        let session;
        try { session = await ctx.session.get({ sessionID }); } catch { return true; }
        if (!session || typeof session !== 'object') return true;
        const child = Boolean(session.parentID);
        if (known.size > 1000) known.clear();
        known.set(sessionID, child);
        return child;
      };
      for (const kind of REQUESTS) {
        try {
          await ctx.session.hook(kind, async (event) => {
            try {
              if (!Array.isArray(event?.system)) return;
              if (await isDelegated(event.sessionID)) return;
              if (event.system.some((p) => typeof p?.text === 'string' && p.text.includes(mark))) return;
              for (const text of added) event.system.push({ type: 'text', text });
            } catch { /* this request goes without */ }
          });
        } catch { /* this kind of request goes without */ }
      }
    }
  },
};
