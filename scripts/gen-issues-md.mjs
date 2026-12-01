// Generates ISSUES.md from issues/issues.json. Run: npm run issues:md
import { readFileSync, writeFileSync } from 'node:fs';

const issues = JSON.parse(readFileSync('issues/issues.json', 'utf8'));
const efforts = ['trivial', 'medium', 'high'];
const modules = [...new Set(issues.map((i) => i.module))];

const lines = [
  '# Issues',
  '',
  `${issues.length} scoped issues, grouped by module and effort. They are filed on GitHub with the same number and title (\`node scripts/file-issues.mjs OWNER/REPO\`).`,
  '',
  'Claim an issue by commenting on it and wait to be assigned. See [CONTRIBUTING.md](CONTRIBUTING.md).',
  '',
];

for (const module of modules) {
  lines.push(`## module:${module}`, '');
  for (const effort of efforts) {
    const group = issues.filter((i) => i.module === module && i.effort === effort);
    if (group.length === 0) continue;
    lines.push(`### ${effort}`, '');
    for (const issue of group) {
      const tags = [issue.type, ...(issue.goodFirstIssue ? ['good first issue'] : [])].join(', ');
      lines.push(`- **#${issue.number}** ${issue.title} _(${tags})_`);
    }
    lines.push('');
  }
}

writeFileSync('ISSUES.md', `${lines.join('\n').trimEnd()}\n`);
console.log(`wrote ISSUES.md (${issues.length} issues)`);
