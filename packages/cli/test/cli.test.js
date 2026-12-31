import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { main } from '../src/main.js';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../../..');

function sink() {
  let text = '';
  return { write: (s) => { text += s; }, get text() { return text; } };
}

async function run(argv, extra = {}) {
  const stdout = sink();
  const stderr = sink();
  const code = await main(argv, { stdout, stderr, cwd: root, retryDelayMs: 1, ...extra });
  return { code, out: stdout.text, err: stderr.text };
}

function transactionData(instructions, readBytes, writeBytes) {
  const buf = Buffer.alloc(32);
  buf.writeUInt32BE(instructions, 12);
  buf.writeUInt32BE(readBytes, 16);
  buf.writeUInt32BE(writeBytes, 20);
  return buf.toString('base64');
}

const okFetch = async () => ({
  status: 200,
  ok: true,
  text: async () => JSON.stringify({
    result: { transactionData: transactionData(2000, 40, 8), minResourceFee: '1234', latestLedger: 7 },
  }),
});

test('show prints the sample report', async () => {
  const { code, out } = await run(['show', 'fixtures/sample-report.json']);
  assert.equal(code, 0);
  const firstLine = out.split('\n')[0];
  assert.equal(firstLine, 'network: testnet | generated: 2026-01-01T00:00:00.000Z');
  assert.doesNotMatch(out, /soroban-testnet\.stellar\.org/);
  assert.match(out, /token\.transfer/);
  assert.match(out, /1,635,562/);
});

test('show omits missing header fields and never prints rpcUrl', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  const baseScenario = { name: 'a', ok: true, error: null, cpuInsns: 100, memBytes: null, readBytes: 1, writeBytes: 2, minResourceFee: 50 };

  writeFileSync(
    join(dir, 'network-only.json'),
    JSON.stringify({ version: 1, network: 'testnet', rpcUrl: 'https://rpc.test/?api_key=SECRET123', scenarios: [baseScenario] }),
  );
  const netOnly = await run(['show', 'network-only.json'], { cwd: dir });
  assert.equal(netOnly.code, 0);
  assert.equal(netOnly.out.split('\n')[0], 'network: testnet');
  assert.doesNotMatch(netOnly.out, /undefined|null|SECRET123|rpc\.test/);

  writeFileSync(
    join(dir, 'neither.json'),
    JSON.stringify({ version: 1, network: null, rpcUrl: 'https://rpc.test/?api_key=SECRET123', scenarios: [baseScenario] }),
  );
  const neither = await run(['show', 'neither.json'], { cwd: dir });
  assert.equal(neither.code, 0);
  assert.match(neither.out, /^scenario\s+/);
  assert.doesNotMatch(neither.out, /undefined|null|SECRET123|rpc\.test/);
});

test('show --markdown prints a Markdown table', async () => {
  const { code, out } = await run(['show', 'fixtures/sample-report.json', '--markdown']);
  assert.equal(code, 0);
  assert.match(out, /^## soroban-meter report/);
  assert.doesNotMatch(out, /network: testnet/);
});

test('diff exits 1 when a metric regresses past the threshold', async () => {
  const { code, out } = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json']);
  assert.equal(code, 1);
  assert.match(out, /REGRESSION/);
  assert.match(out, /token\.transfer/);
});

test('diff exits 0 when the threshold is loose enough', async () => {
  const { code, out } = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--max-increase', '50%']);
  assert.equal(code, 0);
  assert.match(out, /OK: no regressions/);
});

test('diff --markdown renders Markdown', async () => {
  const { out } = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--markdown']);
  assert.match(out, /^## soroban-meter: regressions found/);
});

test('diff rejects unknown metrics and bad thresholds with exit code 2', async () => {
  const bad = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--metrics', 'bogus']);
  assert.equal(bad.code, 2);
  const badPct = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--max-increase', 'x']);
  assert.equal(badPct.code, 2);
});

test('run simulates every scenario and writes a report', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(
    join(dir, 'scenarios.json'),
    JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }, { name: 'b', transaction: 'BBBB' }] }),
  );
  const { code, out } = await run(['run', 'scenarios.json', '--out', 'report.json', '--rpc-url', 'http://rpc.test'], {
    cwd: dir,
    fetchImpl: okFetch,
  });
  assert.equal(code, 0);
  assert.match(out, /2,000/);
  const report = JSON.parse(readFileSync(join(dir, 'report.json'), 'utf8'));
  assert.equal(report.version, 1);
  assert.deepEqual(report.scenarios.map((s) => s.name), ['a', 'b']);
  assert.equal(report.scenarios[0].cpuInsns, 2000);
  assert.equal(report.scenarios[0].minResourceFee, 1234);
});

test('run exits 1 and records the error when a scenario fails', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  const failing = async () => ({
    status: 200,
    ok: true,
    text: async () => JSON.stringify({ result: { error: 'HostError: Error(Contract, #3)' } }),
  });
  const { code, out } = await run(['run', 's.json', '--rpc-url', 'http://rpc.test'], { cwd: dir, fetchImpl: failing });
  assert.equal(code, 1);
  assert.match(out, /failed: HostError/);
});

test('run records a network failure as a failed scenario', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  const down = async () => { throw new Error('connect ECONNREFUSED'); };
  const { code, out } = await run(['run', 's.json', '--rpc-url', 'http://rpc.test'], { cwd: dir, fetchImpl: down });
  assert.equal(code, 1);
  assert.match(out, /network error/);
});

test('run validates the scenarios file', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [] }));
  const { code, err } = await run(['run', 's.json'], { cwd: dir });
  assert.equal(code, 2);
  assert.match(err, /non-empty array/);
});

test('mainnet without an RPC URL is a usage error', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ network: 'mainnet', scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  const { code, err } = await run(['run', 's.json'], { cwd: dir });
  assert.equal(code, 2);
  assert.match(err, /no public RPC preset/);
});

test('--version, --help and unknown commands', async () => {
  const version = await run(['--version']);
  assert.equal(version.code, 0);
  assert.match(version.out, /^\d+\.\d+\.\d+\n$/);
  const help = await run(['--help']);
  assert.equal(help.code, 0);
  assert.match(help.out, /meter run/);
  const none = await run([]);
  assert.equal(none.code, 2);
  const unknown = await run(['frobnicate']);
  assert.equal(unknown.code, 2);
  assert.match(unknown.err, /unknown command/);
});

test('a missing report file is a usage error that names the file', async () => {
  const { code, err } = await run(['show', 'nope.json']);
  assert.equal(code, 2);
  assert.match(err, /nope\.json/);
});

test('run fails with exit code 2 before any RPC call when the --out directory does not exist', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  let calls = 0;
  const recording = async () => { calls++; return okFetch(); };
  const { code, err } = await run(['run', 's.json', '--out', 'missing/dir/r.json', '--rpc-url', 'http://rpc.test'], {
    cwd: dir,
    fetchImpl: recording,
  });
  assert.equal(code, 2);
  assert.match(err, /missing[\\/]dir/);
  assert.equal(calls, 0);
});

test('run fails with exit code 2 before any RPC call when --out is an existing directory', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  mkdirSync(join(dir, 'out-dir'));
  let calls = 0;
  const recording = async () => { calls++; return okFetch(); };
  const { code, err } = await run(['run', 's.json', '--out', 'out-dir', '--rpc-url', 'http://rpc.test'], {
    cwd: dir,
    fetchImpl: recording,
  });
  assert.equal(code, 2);
  assert.match(err, /out-dir/);
  assert.equal(calls, 0);
});

test('run overwrites an existing --out file', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  writeFileSync(join(dir, 'report.json'), 'old content');
  const { code } = await run(['run', 's.json', '--out', 'report.json', '--rpc-url', 'http://rpc.test'], {
    cwd: dir,
    fetchImpl: okFetch,
  });
  assert.equal(code, 0);
  const report = JSON.parse(readFileSync(join(dir, 'report.json'), 'utf8'));
  assert.equal(report.version, 1);
  assert.equal(report.scenarios[0].name, 'a');
});

test('diff compares a repeated metric once', async () => {
  const args = ['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json'];
  const once = await run([...args, '--metrics', 'cpuInsns']);
  const twice = await run([...args, '--metrics', 'cpuInsns,cpuInsns']);
  assert.equal(twice.code, once.code);
  assert.equal(twice.out, once.out);
});

test('diff --markdown does not double a repeated metric', async () => {
  const args = ['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--markdown', '--max-increase', '0%'];
  const once = await run([...args, '--metrics', 'cpuInsns,minResourceFee']);
  const twice = await run([...args, '--metrics', 'cpuInsns, minResourceFee,cpuInsns']);
  assert.equal(twice.out, once.out);
});

test('diff rejects an unknown metric even when it is repeated', async () => {
  for (const metrics of ['bogus,bogus', 'cpuInsns,bogus,cpuInsns']) {
    const { code, err } = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--metrics', metrics]);
    assert.equal(code, 2, metrics);
    assert.match(err, /--metrics must be a comma-separated list/);
  }
});

/** Run a scenarios file with these top-level fields and record the RPC requests it leads to. */
async function runWithFields(fields) {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ ...fields, scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  const requests = [];
  const recording = async (url, init) => { requests.push(JSON.parse(init.body)); return okFetch(); };
  return { ...(await run(['run', 's.json'], { cwd: dir, fetchImpl: recording })), requests };
}

test('run rejects a wrong instructionLeeway in the scenarios file before any RPC call', async () => {
  for (const instructionLeeway of ['abc', '5', '', -1, 1.5, null, true, [1]]) {
    const { code, err, requests } = await runWithFields({ instructionLeeway });
    const label = JSON.stringify(instructionLeeway);
    assert.equal(code, 2, label);
    assert.match(err, /s\.json: "instructionLeeway" must be a non-negative integer/, label);
    assert.equal(requests.length, 0, label);
  }
});

test('run rejects a wrong network in the scenarios file before any RPC call', async () => {
  for (const network of ['', ' ', 5, null, ['testnet']]) {
    const { code, err, requests } = await runWithFields({ network });
    const label = JSON.stringify(network);
    assert.equal(code, 2, label);
    assert.match(err, /s\.json: "network" must be a non-empty string/, label);
    assert.equal(requests.length, 0, label);
  }
});

test('run rejects a wrong rpcUrl before any RPC call and never prints its value', async () => {
  const url = 'https://rpc.example/v1/SECRETKEY';
  for (const rpcUrl of ['', ' ', 5, null, [url], { url }]) {
    const { code, out, err, requests } = await runWithFields({ rpcUrl });
    const label = JSON.stringify(rpcUrl);
    assert.equal(code, 2, label);
    assert.match(err, /s\.json: "rpcUrl" must be a non-empty string/, label);
    assert.doesNotMatch(out + err, /SECRETKEY|rpc\.example/, label);
    assert.equal(requests.length, 0, label);
  }
});

test('run accepts valid optional fields, and an instructionLeeway of zero', async () => {
  for (const instructionLeeway of [0, 5000]) {
    const { code, requests } = await runWithFields({ network: 'testnet', rpcUrl: 'http://rpc.test', instructionLeeway });
    assert.equal(code, 0);
    assert.equal(requests[0].params.resourceConfig.instructionLeeway, instructionLeeway);
  }
});
