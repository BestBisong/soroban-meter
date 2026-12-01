import { validateReport } from './report.js';

/**
 * Parse a threshold such as "5%" or "5" into a number of percent.
 * @param {string|number} input
 */
export function parseThreshold(input) {
  const text = String(input).trim().replace(/%$/, '');
  const value = Number(text);
  if (text === '' || !Number.isFinite(value) || value < 0) {
    throw new RangeError(`invalid threshold: ${input}`);
  }
  return value;
}

/**
 * Compare two reports scenario by scenario.
 *
 * Row status is one of: regression, increased (up, but within the threshold),
 * unchanged, improved, n/a (a value is missing on either side).
 *
 * @param {object} base report from the baseline (for example main)
 * @param {object} head report from the change under review
 * @param {{ maxIncreasePct?: number, metrics?: string[] }} [options]
 */
export function diffReports(base, head, { maxIncreasePct = 5, metrics = ['cpuInsns', 'minResourceFee'] } = {}) {
  validateReport(base);
  validateReport(head);

  const baseByName = new Map(base.scenarios.map((s) => [s.name, s]));
  const headByName = new Map(head.scenarios.map((s) => [s.name, s]));

  const rows = [];
  const added = [];
  const failed = [];
  const removed = [...baseByName.keys()].filter((name) => !headByName.has(name));

  for (const [name, headScenario] of headByName) {
    const baseScenario = baseByName.get(name);
    if (!baseScenario) {
      added.push(name);
      continue;
    }
    if (!headScenario.ok) {
      failed.push({ name, error: headScenario.error });
      continue;
    }
    for (const metric of metrics) {
      rows.push(compareMetric(name, metric, baseScenario[metric], headScenario[metric], maxIncreasePct));
    }
  }

  const regressions = rows.filter((row) => row.status === 'regression');
  return {
    rows,
    added,
    removed,
    failed,
    regressions,
    passed: regressions.length === 0 && failed.length === 0,
    maxIncreasePct,
    metrics,
  };
}

function compareMetric(name, metric, base, head, maxIncreasePct) {
  const row = { name, metric, base, head, delta: null, pct: null, status: 'n/a' };
  if (typeof base !== 'number' || typeof head !== 'number') return row;

  row.delta = head - base;
  if (base === 0) {
    row.status = head > 0 ? 'regression' : 'unchanged';
    return row;
  }
  row.pct = (row.delta / base) * 100;
  if (row.pct > maxIncreasePct) row.status = 'regression';
  else if (row.pct > 0) row.status = 'increased';
  else if (row.pct < 0) row.status = 'improved';
  else row.status = 'unchanged';
  return row;
}
