import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const yml = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../action.yml'), 'utf8');

test('action.yml is a composite action', () => {
  assert.match(yml, /^name: soroban-meter$/m);
  assert.match(yml, /using: composite/);
});

test('action.yml declares the documented inputs', () => {
  for (const input of ['scenarios', 'baseline', 'max-increase', 'rpc-url', 'capacity']) {
    assert.match(yml, new RegExp(`^  ${input}:$`, 'm'), `missing input ${input}`);
  }
});

test('action.yml calls the CLI relative to the action path', () => {
  assert.match(yml, /github\.action_path \}\}\/\.\.\/cli\/bin\/meter\.js/);
});

test('action.yml runs meter capacity only when a capacity file is given', () => {
  const step = yml.slice(yml.indexOf('- name: Check capacity'));
  assert.match(step, /if: \$\{\{ !cancelled\(\) && inputs\.capacity != '' \}\}/);
  assert.match(step, /capacity "\$CAPACITY"/);
  assert.match(step, /GITHUB_STEP_SUMMARY/);
  assert.match(step, /exit "\$status"/);
});
