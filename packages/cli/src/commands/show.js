import { parseArgs } from 'node:util';
import { resolve } from 'node:path';
import { validateReport } from '@soroban-meter/core';
import { renderReportHeader, renderReportMarkdown, renderReportTable } from '@soroban-meter/report';
import { UsageError } from '../errors.js';
import { readJson } from '../io.js';

export async function showCommand(args, io) {
  let parsed;
  try {
    parsed = parseArgs({ args, allowPositionals: true, options: { markdown: { type: 'boolean' } } });
  } catch (error) {
    throw new UsageError(error.message);
  }
  if (parsed.positionals.length !== 1) throw new UsageError('usage: meter show <report.json> [--markdown]');

  const path = resolve(io.cwd, parsed.positionals[0]);
  let report;
  try {
    report = validateReport(readJson(path));
  } catch (error) {
    if (error instanceof UsageError) throw error;
    throw new UsageError(`${path}: ${error.message}`);
  }
  if (parsed.values.markdown) {
    io.stdout.write(renderReportMarkdown(report));
  } else {
    const header = renderReportHeader(report);
    const table = renderReportTable(report);
    io.stdout.write(header ? `${header}\n${table}\n` : `${table}\n`);
  }
  return 0;
}
