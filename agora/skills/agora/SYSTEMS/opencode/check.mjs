// The loading check — this system has no validator; in its place, PACKAGE loads the code of
// a packaged unit outside the system, against a context that only records, and stops when
// it throws, when a skill of the unit is not registered under its prefixed name, when a
// guardian is not registered as a subagent, when a carrier adds nothing to the system
// prompt, adds it twice, adds it to a delegated session or to one whose mother cannot be
// read; when the unit's code differs from its source beside this file; when package.json
// carries a `type`, which would stop the code other systems keep in the unit. No network,
// no model. It does not replace the trial in session.
//
//   node check.mjs <unit folder>

import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const dir = path.resolve(process.argv[2] || '');
const fail = (text) => { console.error(`${path.basename(dir)}: ${text}`); process.exit(1); };

const pkg = JSON.parse(fs.readFileSync(path.join(dir, 'package.json'), 'utf8'));
const entry = pkg.exports?.['.'];
if (!entry) fail('package.json names no entry point under exports["."]');
if ('type' in pkg) fail('package.json carries a `type` — it would make modules of the code other systems keep in the unit');
const HERE = path.dirname(new URL(import.meta.url).pathname);
const source = path.join(decodeURIComponent(HERE), 'plugin', path.basename(entry));
if (!fs.existsSync(source) || !fs.readFileSync(source).equals(fs.readFileSync(path.join(dir, entry)))) fail('its code differs from its source in the tooling');
if (pkg.dependencies && Object.keys(pkg.dependencies).length) fail('package.json declares dependencies — the code of a unit has none');
const unit = JSON.parse(fs.readFileSync(path.join(dir, 'opencode', 'unit.json'), 'utf8'));
if (pkg.name !== unit.unit || pkg.version !== unit.version) fail('package.json and opencode/unit.json disagree on the name or the number');

const skills = [];
const agents = {};
const hooks = {};
const store = {};
const ctx = {
  skill: { transform: async (fn) => fn({ add: (s) => skills.push(s), list: () => skills, get: () => undefined }) },
  agent: { transform: async (fn) => fn({ update: (id, f) => { const a = {}; f(a); agents[id] = a; }, default: () => fail('it takes the default agent'), list: () => [], get: () => undefined, remove: () => {} }) },
  session: {
    hook: async (kind, fn) => { hooks[kind] = fn; },
    get: async ({ sessionID }) => { if (sessionID === 'unreadable') throw new Error('no such session'); return sessionID === 'child' ? { id: 'child', parentID: 'mother' } : { id: sessionID }; },
  },
  storage: { get: async (k) => store[k], set: async (k, v) => { store[k] = v; } },
};

let plugin;
try { plugin = (await import(pathToFileURL(path.join(dir, entry)).href)).default; } catch (e) { fail(`its code does not load — ${e.message}`); }
if (plugin?.id !== unit.unit || typeof plugin.setup !== 'function') fail('its code does not export { id, setup } under the unit\'s name');
try { await plugin.setup(ctx); } catch (e) { fail(`setup throws — ${e.message}`); }

const carried = fs.readdirSync(path.join(dir, 'skills')).filter((n) => fs.existsSync(path.join(dir, 'skills', n, 'SKILL.md'))).sort();
const registered = skills.map((s) => s.id).sort();
const wanted = carried.map((n) => `${unit.unit}:${n}`);
if (JSON.stringify(registered) !== JSON.stringify(wanted)) fail(`it registers ${registered.join(', ') || 'no skill'} where the unit carries ${wanted.join(', ')}`);
for (const s of skills) if (!s.description || !s.content?.trim() || !fs.existsSync(s.path)) fail(`skill ${s.id} is registered without a description, a body or its file`);

if (unit.guardian) {
  const a = agents[unit.guardian];
  if (!a || a.mode !== 'subagent' || !a.system || !a.description) fail(`its guardian ${unit.guardian} is not registered as a subagent with a description and a body`);
} else if (Object.keys(agents).length) fail('it registers an agent the unit does not declare');

if (unit.shape === 'carrier') {
  for (const kind of ['context', 'compaction', 'generate']) {
    if (!hooks[kind]) fail(`a carrier, and no hook on ${kind}`);
    const event = { sessionID: 'mother', system: [{ type: 'text', text: 'base' }] };
    await hooks[kind](event);
    const text = event.system.map((p) => p.text).join('\n');
    if (event.system.length < 2 + (unit.inject || []).length) fail(`on ${kind}, it adds ${event.system.length - 1} parts to the system prompt — the persona and ${(unit.inject || []).length} grammars are expected`);
    if (!text.includes(fs.readFileSync(path.join(dir, 'opencode', 'persona.md'), 'utf8').trim())) fail(`on ${kind}, the persona is not in the system prompt`);
    const before = event.system.length;
    await hooks[kind](event);
    if (event.system.length !== before) fail(`on ${kind}, it adds the persona twice`);
    const child = { sessionID: 'child', system: [] };
    await hooks[kind](child);
    if (child.system.length) fail(`on ${kind}, a delegated session receives the persona`);
    const unknown = { sessionID: 'unreadable', system: [] };
    await hooks[kind](unknown);
    if (unknown.system.length) fail(`on ${kind}, a session whose mother cannot be read receives the persona`);
  }
} else if (Object.keys(hooks).length) fail('it registers a hook, and the unit carries no persona');
