import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseSimulation } from '../src/index.js';
import { makeTransactionData } from './helpers.js';

test('parses CPU, read/write bytes and fee from transactionData, memory from cost', () => {
  const parsed = parseSimulation({
    transactionData: makeTransactionData({ instructions: 1635562, readBytes: 1200, writeBytes: 300 }),
    minResourceFee: '90353',
    cost: { cpuInsns: '1', memBytes: '1295756' },
    latestLedger: 2552139,
  });
  assert.deepEqual(parsed, {
    ok: true,
    error: null,
    cpuInsns: 1635562,
    memBytes: 1295756,
    readBytes: 1200,
    writeBytes: 300,
    minResourceFee: 90353,
    latestLedger: 2552139,
  });
});

test('falls back to cost.cpuInsns when transactionData is absent', () => {
  const parsed = parseSimulation({ cost: { cpuInsns: '500', memBytes: '600' }, minResourceFee: '7' });
  assert.equal(parsed.ok, true);
  assert.equal(parsed.cpuInsns, 500);
  assert.equal(parsed.readBytes, null);
});

test('falls back to cost when transactionData cannot be decoded', () => {
  const parsed = parseSimulation({ transactionData: 'AAAA', cost: { cpuInsns: '42' } });
  assert.equal(parsed.ok, true);
  assert.equal(parsed.cpuInsns, 42);
});

test('a failed simulation is reported as not ok with the RPC error text', () => {
  const parsed = parseSimulation({ error: 'HostError: Error(Contract, #1)', latestLedger: 5 });
  assert.equal(parsed.ok, false);
  assert.equal(parsed.error, 'HostError: Error(Contract, #1)');
  assert.equal(parsed.cpuInsns, null);
});

test('a result with no resource data is not ok', () => {
  const parsed = parseSimulation({ latestLedger: 1 });
  assert.equal(parsed.ok, false);
  assert.match(parsed.error, /no resource data/);
});

test('rejects non-object input', () => {
  assert.throws(() => parseSimulation(null), TypeError);
  assert.throws(() => parseSimulation('x'), TypeError);
});
