import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createReport, diffReports } from '../src/index.js';
import { scenario } from './helpers.js';

const report = (...scenarios) => createReport({ network: 'testnet', scenarios });

test('a metric given twice is compared once', () => {
  const diff = diffReports(
    report(scenario('a', { cpuInsns: 1000 })),
    report(scenario('a', { cpuInsns: 1100 })),
    { maxIncreasePct: 5, metrics: ['cpuInsns', 'cpuInsns'] },
  );
  assert.equal(diff.rows.length, 1);
  assert.equal(diff.regressions.length, 1);
  assert.deepEqual(diff.metrics, ['cpuInsns']);
});

test('metrics keep the order of their first appearance', () => {
  const diff = diffReports(report(scenario('a')), report(scenario('a')), {
    metrics: ['minResourceFee', 'cpuInsns', 'minResourceFee'],
  });
  assert.deepEqual(diff.metrics, ['minResourceFee', 'cpuInsns']);
  assert.deepEqual(diff.rows.map((row) => row.metric), ['minResourceFee', 'cpuInsns']);
});
