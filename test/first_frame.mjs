// Runs the first frame's patches (backend/first_frame.lua) on the installed Steam's code. From the plugin's
// folder: node test/first_frame.mjs [steamui folder]
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import vm from 'node:vm';

const steamui = process.argv[2] ?? '../../../steamui';
const parts = execFileSync('luajit', ['test/first_frame.lua', 'print'], { encoding: 'utf8' }).split('\0');
const chunks = fs.readdirSync(steamui).filter((name) => /chunk~[0-9a-f]+\.js$/.test(name))
  .map((name) => fs.readFileSync(path.join(steamui, name), 'utf8'));

function patched(find, match, replace) {
  const hits = chunks.filter((code) => new RegExp(find).test(code));
  assert.equal(hits.length, 1);
  const from = hits[0].search(new RegExp(find));
  const code = hits[0].slice(from);
  const out = code.replace(new RegExp(match), (...groups) => replace.replace(/\\(\d)/g, (_, n) => groups[n]));
  assert.notEqual(out, code);
  // The whole file still parses: one that doesn't loses every plugin's patches
  const file = path.join(os.tmpdir(), `se-first-frame-${process.pid}.mjs`);
  fs.writeFileSync(file, hits[0].slice(0, from) + out);
  try { execFileSync(process.execPath, ['--check', file]); } finally { fs.rmSync(file); }
  return out;
}
const [popup, friends] = [parts.slice(0, 3), parts.slice(3, 6)].map((part) => patched(...part));

const SESSION = '?CLIENT_SESSION=7';
const storage = (values) => ({
  getItem: (key) => values[key] ?? null,
  setItem: (key, value) => { values[key] = value; },
});

// Steam's CreatePopup, up to the page it writes
const body = popup.slice(popup.indexOf('{') + 1, popup.indexOf('.document.write('));
const page = body.match(/let ([\w$]+)=`<!DOCTYPE/)[1];
const names = popup.match(/CreatePopup\(([^)]*)\)/)[1];
function open(name, values, themed = false) {
  let later;
  const window = { open: () => ({ closed: false, document: { querySelector: () => (themed ? {} : null) } }) };
  const run = vm.runInNewContext(`(${names})=>{${body.slice(0, body.lastIndexOf(';'))};return ${page}}`,
    { window, localStorage: storage(values), setTimeout: (fn) => { later = fn; }, console });
  const html = run(name, { title: '' });
  later?.();
  return html;
}
assert.match(open('SP Desktop_uid0', {}), /#0a0e16/); // the fallback
for (const name of ['SP DesktopLoginWindow_uid0', 'friendslist_uid0'])
  assert.match(open(name, { 'se-first-frame': '1' }), /#171a20/);
for (const name of ['friendslist_uid64516', 'contextmenu_1_uid0', undefined])
  assert.doesNotMatch(open(name, { 'se-first-frame': '1' }), /<style>/);
const values = { 'se-first-frame': '1' };
open('SP Desktop_uid0', values); // another theme
assert.doesNotMatch(open('SP Desktop_uid0', values, true), /<style>/); // back to this one
assert.match(open('SP Desktop_uid0', values, true), /<style>/);

// Steam's opening of the Friends window at a start
const guard = friends.slice(friends.indexOf('{') + 1, friends.indexOf(')return;') + 8);
const opens = (values, restored = false) => vm.runInNewContext(`(()=>{${guard}return true})()`,
  { localStorage: storage(values), location: { search: SESSION }, URLSearchParams, UIStore: { m_bRestoredPopupState: restored } }) === true;
assert.equal(opens({ 'se-first-frame': '1', 'se-friends-reopened': '7' }), false); // Reload UI
assert.equal(opens({ 'se-first-frame': '1', 'se-friends-reopened': '6' }), true); // Steam's own start
assert.equal(opens({ 'se-first-frame': '1', 'se-friends-reopened': '7' }, true), true); // the theme's reopen, after Steam's restore
assert.equal(opens({ 'se-first-frame': '0', 'se-friends-reopened': '7' }), true); // another theme
console.log('first frame in Steam passed');
