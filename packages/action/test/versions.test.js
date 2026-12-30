import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '../../..');
const read = (path) => readFileSync(join(root, path), 'utf8');

/** Map of action name to the major version it is used at, for `uses: owner/name@vN` lines. */
function majors(text) {
  const found = new Map();
  for (const [, name, major] of text.matchAll(/uses:\s*([\w.-]+\/[\w./-]+)@v(\d+)\b/g)) {
    found.set(name, Math.max(found.get(name) ?? 0, Number(major)));
  }
  return found;
}

const action = majors(read('packages/action/action.yml'));

test('the Action uses the same setup-node major version as CI', () => {
  const ci = majors(read('.github/workflows/ci.yml'));
  assert.equal(action.get('actions/setup-node'), ci.get('actions/setup-node'));
});

test('no action is older in the Action than in the workflows', () => {
  const workflows = ['ci.yml', 'smoke.yml'].map((file) => majors(read(`.github/workflows/${file}`)));
  for (const [name, major] of action) {
    const newest = Math.max(0, ...workflows.map((w) => w.get(name) ?? 0));
    if (newest === 0) continue;
    assert.equal(major, newest, `${name} is @v${major} in action.yml but @v${newest} in the workflows`);
  }
});

test('Dependabot checks the github-actions used by packages/action', () => {
  const entries = read('.github/dependabot.yml').split(/^\s*- package-ecosystem:/m).slice(1);
  const entry = entries.find((text) => /^\s*directory:\s*\/packages\/action\s*$/m.test(text));
  assert.ok(entry, 'no Dependabot entry for /packages/action');
  assert.match(entry, /^\s*github-actions\s*$/m);
  assert.match(entry, /interval:\s*weekly/);
});
