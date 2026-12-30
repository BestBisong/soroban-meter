import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { root, run, tempDirWith } from './helpers.js';

const sample = JSON.parse(readFileSync(join(root, 'fixtures/sample-report.json'), 'utf8'));
const dir = tempDirWith({ 'testnet.json': sample, 'mainnet.json': { ...sample, network: 'mainnet' } });
const file = (name) => join(dir, name);

test('meter diff warns when the reports come from different networks', async () => {
  const same = await run(['diff', file('testnet.json'), file('testnet.json')]);
  const mixed = await run(['diff', file('testnet.json'), file('mainnet.json')]);
  assert.match(mixed.out, /different networks \(testnet and mainnet\)/);
  assert.doesNotMatch(same.out, /different networks/);
  assert.equal(mixed.code, same.code);
});

test('meter diff --markdown shows the network warning', async () => {
  const { out } = await run(['diff', file('testnet.json'), file('mainnet.json'), '--markdown']);
  assert.match(out, /\*\*Warning:\*\*/);
});
