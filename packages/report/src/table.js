import { formatNumber } from './format.js';

/**
 * Render an aligned plain-text table. The first column is left-aligned, the rest right-aligned.
 * @param {string[]} headers
 * @param {Array<Array<string|number|null|undefined>>} rows
 */
export function renderTable(headers, rows) {
  const cells = [headers, ...rows].map((row) => row.map((cell) => String(cell ?? '')));
  const widths = headers.map((_, col) => Math.max(...cells.map((row) => row[col].length)));
  const line = (row) =>
    row.map((cell, col) => (col === 0 ? cell.padEnd(widths[col]) : cell.padStart(widths[col]))).join('  ');
  return [line(cells[0]), widths.map((w) => '-'.repeat(w)).join('  '), ...cells.slice(1).map(line)].join('\n');
}

/**
 * Render a one-line header with the report's network and generation time.
 * Missing fields are omitted, and `rpcUrl` is never included.
 * @param {{ network?: string|null, generatedAt?: string|null }} report
 */
export function renderReportHeader(report) {
  const parts = [];
  if (typeof report?.network === 'string' && report.network.trim() !== '') {
    parts.push(`network: ${report.network}`);
  }
  if (typeof report?.generatedAt === 'string' && report.generatedAt.trim() !== '') {
    parts.push(`generated: ${report.generatedAt}`);
  }
  return parts.join(' | ');
}

/** @param {{ scenarios: object[] }} report */
export function renderReportTable(report) {
  const headers = ['scenario', 'cpu insns', 'mem bytes', 'read bytes', 'write bytes', 'min fee (stroops)', 'status'];
  const rows = report.scenarios.map((s) => [
    s.name,
    formatNumber(s.cpuInsns),
    formatNumber(s.memBytes),
    formatNumber(s.readBytes),
    formatNumber(s.writeBytes),
    formatNumber(s.minResourceFee),
    s.ok ? 'ok' : `failed: ${s.error}`,
  ]);
  return renderTable(headers, rows);
}
