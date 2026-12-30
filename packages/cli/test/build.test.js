import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { run, tempDirWith } from './helpers.js';

// A stand-in for stellar-cli: prints its arguments as base64 JSON, or fails when asked to.
const FAKE = `
const args = process.argv.slice(2);
if (args.includes('fail_me')) {
  console.error('error: transaction simulation failed');
  process.exit(1);
}
process.stdout.write(Buffer.from(JSON.stringify(args)).toString('base64'));
`;

const decode = (base64) => JSON.parse(Buffer.from(base64, 'base64').toString('utf8'));

function setup(scenarios, extra = {}) {
  const dir = tempDirWith({ 'fake-stellar.cjs': FAKE });
  const spec = { network: 'testnet', source: 'alice', command: [process.execPath, join(dir, 'fake-stellar.cjs')], scenarios, ...extra };
  const files = tempDirWith({ 'spec.json': spec });
  return { spec: join(files, 'spec.json'), out: join(files, 'meter.scenarios.json') };
}

test('meter build writes a scenarios file with one transaction per entry', async () => {
  const { spec, out } = setup([
    { name: 'payout.small', contract: 'CABC', function: 'payout', args: { to: 'GDEST', amount: 10, memo: { id: 1 } } },
    { name: 'payout.other', contract: 'CDEF', function: 'payout', source: 'bob' },
  ]);
  const { code, out: stdout, err } = await run(['build', spec, '--out', out]);
  assert.equal(code, 0, err);
  assert.match(stdout, /wrote 2 scenario\(s\)/);
  const written = JSON.parse(readFileSync(out, 'utf8'));
  assert.equal(written.network, 'testnet');
  assert.deepEqual(written.scenarios.map((s) => s.name), ['payout.small', 'payout.other']);
  assert.deepEqual(decode(written.scenarios[0].transaction), [
    'contract', 'invoke', '--id', 'CABC', '--source-account', 'alice', '--network', 'testnet', '--build-only',
    '--', 'payout', '--to', 'GDEST', '--amount', '10', '--memo', '{"id":1}',
  ]);
  assert.equal(decode(written.scenarios[1].transaction)[5], 'bob');
});

test('an argument is passed as one value, never through a shell', async () => {
  const { spec, out } = setup([{ name: 'x', contract: 'C', function: 'f', args: { note: 'a b; echo $HOME > /tmp/x' } }]);
  assert.equal((await run(['build', spec, '--out', out])).code, 0);
  const args = decode(JSON.parse(readFileSync(out, 'utf8')).scenarios[0].transaction);
  assert.equal(args.at(-1), 'a b; echo $HOME > /tmp/x');
});

test('a missing stellar program exits 2 with a clear message', async () => {
  const { spec, out } = setup([{ name: 'x', contract: 'C', function: 'f' }], { command: ['meter-no-such-program'] });
  const { code, err } = await run(['build', spec, '--out', out]);
  assert.equal(code, 2);
  assert.match(err, /"meter-no-such-program" was not found/);
});

test('a failing build exits 2, names the scenario and writes nothing', async () => {
  const { spec, out } = setup([{ name: 'broken', contract: 'C', function: 'fail_me' }]);
  const { code, err } = await run(['build', spec, '--out', out]);
  assert.equal(code, 2);
  assert.match(err, /failed for "broken": error: transaction simulation failed/);
  assert.throws(() => readFileSync(out));
});

test('an invalid spec exits 2', async () => {
  for (const [scenarios, message] of [
    [[{ name: 'x', function: 'f' }], /needs a "contract" id/],
    [[{ name: 'x', contract: 'C', function: 'f', args: ['a'] }], /"args" must be an object/],
    [[{ name: 'x', contract: 'C', function: 'f' }, { name: 'x', contract: 'C', function: 'f' }], /duplicate scenario name/],
  ]) {
    const { spec, out } = setup(scenarios);
    const { code, err } = await run(['build', spec, '--out', out]);
    assert.equal(code, 2);
    assert.match(err, message);
  }
});
