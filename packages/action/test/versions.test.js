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
