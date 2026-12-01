import { formatNumber, formatPct } from './format.js';

/** @param {{ scenarios: object[] }} report */
export function renderReportMarkdown(report) {
  const lines = [
    '## soroban-meter report',
    '',
    '| Scenario | CPU insns | Mem bytes | Read bytes | Write bytes | Min fee (stroops) | Status |',
    '| --- | ---: | ---: | ---: | ---: | ---: | --- |',
  ];
  for (const s of report.scenarios) {
    lines.push(
      `| ${s.name} | ${formatNumber(s.cpuInsns)} | ${formatNumber(s.memBytes)} | ${formatNumber(s.readBytes)} | ${formatNumber(s.writeBytes)} | ${formatNumber(s.minResourceFee)} | ${s.ok ? 'ok' : `failed: ${s.error}`} |`,
    );
  }
  return `${lines.join('\n')}\n`;
}

/** @param {ReturnType<import('@soroban-meter/core').diffReports>} diff */
export function renderDiffMarkdown(diff) {
  const lines = [
    `## soroban-meter: ${diff.passed ? 'no regressions' : 'regressions found'}`,
    '',
    `Threshold: +${diff.maxIncreasePct}% on ${diff.metrics.join(', ')}`,
    '',
  ];
  if (diff.rows.length > 0) {
    lines.push('| Scenario | Metric | Base | Head | Change | Status |', '| --- | --- | ---: | ---: | ---: | --- |');
    for (const row of diff.rows) {
      lines.push(
        `| ${row.name} | ${row.metric} | ${formatNumber(row.base)} | ${formatNumber(row.head)} | ${formatPct(row.pct)} | ${row.status} |`,
      );
    }
    lines.push('');
  }
  if (diff.failed.length > 0) {
    lines.push('**Failed scenarios**', '');
    for (const f of diff.failed) lines.push(`- ${f.name}: ${f.error}`);
    lines.push('');
  }
  if (diff.added.length > 0) lines.push(`Added scenarios: ${diff.added.join(', ')}`, '');
  if (diff.removed.length > 0) lines.push(`Removed scenarios: ${diff.removed.join(', ')}`, '');
  return `${lines.join('\n').trimEnd()}\n`;
}
