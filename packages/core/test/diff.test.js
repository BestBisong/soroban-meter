import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createReport, diffReports, parseThreshold, validateReport } from '../src/index.js';
import { scenario } from './helpers.js';

const report = (...scenarios) => createReport({ network: 'testnet', scenarios });

test('flags a regression above the threshold', () => {
  const diff = diffReports(
    report(scenario('a', { cpuInsns: 1000 })),
    report(scenario('a', { cpuInsns: 1100 })),
    { maxIncreasePct: 5, metrics: ['cpuInsns'] },
  );
  assert.equal(diff.passed, false);
  assert.equal(diff.regressions.length, 1);
  assert.equal(diff.rows[0].status, 'regression');
  assert.equal(diff.rows[0].delta, 100);
  assert.ok(Math.abs(diff.rows[0].pct - 10) < 1e-9);
});

test('an increase within the threshold is allowed', () => {
  const diff = diffReports(
    report(scenario('a', { cpuInsns: 1000 })),
    report(scenario('a', { cpuInsns: 1040 })),
    { maxIncreasePct: 5, metrics: ['cpuInsns'] },
  );
  assert.equal(diff.passed, true);
  assert.equal(diff.rows[0].status, 'increased');
});

test('reports improvements and unchanged values', () => {
  const diff = diffReports(
    report(scenario('a', { cpuInsns: 1000 }), scenario('b', { cpuInsns: 500 })),
    report(scenario('a', { cpuInsns: 900 }), scenario('b', { cpuInsns: 500 })),
    { metrics: ['cpuInsns'] },
  );
  assert.deepEqual(diff.rows.map((r) => r.status), ['improved', 'unchanged']);
});

test('tracks added and removed scenarios without failing', () => {
  const diff = diffReports(report(scenario('old')), report(scenario('new')));
  assert.deepEqual(diff.added, ['new']);
  assert.deepEqual(diff.removed, ['old']);
  assert.equal(diff.passed, true);
});

test('a scenario that failed in head fails the diff', () => {
  const diff = diffReports(
    report(scenario('a')),
    report(scenario('a', { ok: false, error: 'boom', cpuInsns: null })),
  );
  assert.equal(diff.passed, false);
  assert.deepEqual(diff.failed, [{ name: 'a', error: 'boom' }]);
});

test('missing values are n/a and never regress', () => {
  const diff = diffReports(
    report(scenario('a', { memBytes: null })),
    report(scenario('a', { memBytes: 10 })),
    { metrics: ['memBytes'] },
  );
  assert.equal(diff.rows[0].status, 'n/a');
  assert.equal(diff.passed, true);
});

test('a metric going from zero to non-zero is a regression', () => {
  const diff = diffReports(
    report(scenario('a', { writeBytes: 0 })),
    report(scenario('a', { writeBytes: 8 })),
    { metrics: ['writeBytes'] },
  );
  assert.equal(diff.rows[0].status, 'regression');
  assert.equal(diff.rows[0].pct, null);
});

test('parseThreshold accepts 5, "5" and "5%" and rejects bad input', () => {
  assert.equal(parseThreshold(5), 5);
  assert.equal(parseThreshold('5'), 5);
  assert.equal(parseThreshold('2.5%'), 2.5);
  assert.throws(() => parseThreshold('abc'), RangeError);
  assert.throws(() => parseThreshold('-1%'), RangeError);
  assert.throws(() => parseThreshold(''), RangeError);
});

test('validateReport rejects unsupported versions and duplicate names', () => {
  assert.throws(() => validateReport({ version: 2, scenarios: [] }), RangeError);
  assert.throws(() => validateReport({ version: 1, scenarios: [{ name: 'a' }, { name: 'a' }] }), RangeError);
  assert.throws(() => validateReport({ version: 1, scenarios: [{}] }), TypeError);
  assert.throws(() => validateReport(null), TypeError);
});
