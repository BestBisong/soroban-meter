// Files every entry of issues/issues.json as a GitHub issue using the gh CLI.
// Usage: node scripts/file-issues.mjs OWNER/REPO [--dry-run] [--wave] [--start N]
//
// File issues BEFORE opening any pull request: GitHub numbers issues and PRs from one counter,
// and ISSUES.md assumes issue N gets number N. The script warns if a number does not match.
// --wave also adds the "Stellar Wave" label. Only use it once the repo is approved for the Wave Program;
// the label adds issues to the Program (100 points each by default) and per-repo points budgets apply.
import { readFileSync, writeFileSync, mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';

const args = process.argv.slice(2);
const repo = args.find((a) => /^[\w.-]+\/[\w.-]+$/.test(a));
const dryRun = args.includes('--dry-run');
const wave = args.includes('--wave');
const startIndex = args.indexOf('--start');
const start = startIndex === -1 ? 1 : Number(args[startIndex + 1]);

if (!repo || !Number.isInteger(start) || start < 1) {
  console.error('usage: node scripts/file-issues.mjs OWNER/REPO [--dry-run] [--wave] [--start N]');
  process.exit(2);
}

const issues = JSON.parse(readFileSync('issues/issues.json', 'utf8'));
const dir = mkdtempSync(join(tmpdir(), 'meter-issues-'));

for (const issue of issues.filter((i) => i.number >= start)) {
  const labels = [issue.type, `module:${issue.module}`, issue.effort];
  if (issue.goodFirstIssue) labels.push('good first issue');
  if (wave) labels.push('Stellar Wave');

  const body = [
    '## Problem',
    '',
    issue.problem,
    '',
    '## What to do',
    '',
    issue.todo,
    '',
    '## Acceptance criteria',
    '',
    ...issue.criteria.map((c) => `- [ ] ${c}`),
    '',
  ].join('\n');

  if (dryRun) {
    console.log(`#${issue.number} ${issue.title} [${labels.join(', ')}]`);
    continue;
  }

  const bodyFile = join(dir, `${issue.number}.md`);
  writeFileSync(bodyFile, body);
  const result = spawnSync(
    'gh',
    ['issue', 'create', '--repo', repo, '--title', issue.title, '--body-file', bodyFile, ...labels.flatMap((l) => ['--label', l])],
    { encoding: 'utf8' },
  );
  if (result.status !== 0) {
    console.error(`failed on #${issue.number}: ${result.stderr}\nResume with: --start ${issue.number}`);
    process.exit(1);
  }
  const url = result.stdout.trim();
  const created = Number(url.split('/').pop());
  console.log(`${url}${created === issue.number ? '' : `  (WARNING: expected #${issue.number})`}`);
}
