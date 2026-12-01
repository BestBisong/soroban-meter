# Issues

40 scoped issues, grouped by module and effort. They are filed on GitHub with the same number and title (`node scripts/file-issues.mjs OWNER/REPO`).

Claim an issue by commenting on it and wait to be assigned. See [CONTRIBUTING.md](CONTRIBUTING.md).

## module:core

### trivial

- **#1** Add a Measurement typedef for the parseSimulation return value _(enhancement, good first issue)_
- **#2** parseThreshold accepts hex and exponent notation _(bug)_
- **#3** Surface restorePreamble in parseSimulation _(enhancement)_
- **#4** Add an optional meta object to createReport _(enhancement)_
- **#5** Test that every shipped fixture passes validateReport _(enhancement, good first issue)_

### medium

- **#6** Validate metric field types in validateReport _(enhancement)_
- **#7** Report scenarios that already failed in the baseline _(enhancement)_
- **#8** Allow per-metric thresholds in diffReports _(enhancement)_
- **#9** Add a minimum absolute change (minDelta) to diffReports _(enhancement)_

### high

- **#10** Count read-only and read-write footprint entries by decoding LedgerFootprint _(enhancement)_

## module:rpc

### trivial

- **#11** Add a futurenet preset to NETWORKS _(enhancement, good first issue)_
- **#12** Include a response snippet in the invalid JSON error _(enhancement)_
- **#13** Validate timeoutMs, retries and retryDelayMs in simulateTransaction _(bug)_
- **#14** Add jitter to the retry backoff _(enhancement)_
- **#15** Test the timeout path of simulateTransaction _(enhancement, good first issue)_

### medium

- **#16** Honor Retry-After on HTTP 429 _(enhancement)_
- **#17** Allow custom HTTP headers for RPC providers _(enhancement)_
- **#18** Add a getLatestLedger helper _(enhancement)_

## module:report

### trivial

- **#19** Escape pipes in scenario names in Markdown tables _(bug, good first issue)_
- **#20** formatPct prints -0.0% for tiny decreases _(bug)_
- **#21** Add status icons to the Markdown diff table _(enhancement)_
- **#22** Truncate long error messages in renderReportTable _(enhancement)_
- **#23** Add golden-file tests for renderReportMarkdown _(enhancement, good first issue)_

### medium

- **#24** Add renderReportCsv _(enhancement)_
- **#25** Sort diff rows by severity _(enhancement)_

### high

- **#26** Render diffs as a self-contained HTML page _(enhancement)_

## module:cli

### trivial

- **#27** Add --allow-failures to meter run _(enhancement)_
- **#28** Colorize status in text output _(enhancement)_
- **#29** Detect the placeholder transaction from the example scenarios file _(enhancement, good first issue)_
- **#30** Test the added and removed scenario output of meter diff _(enhancement, good first issue)_

### medium

- **#31** Support per-command help _(enhancement)_
- **#32** Add --concurrency to meter run _(enhancement)_
- **#33** Add --json to meter diff _(enhancement)_
- **#34** Add a meter init command _(enhancement)_
- **#35** Expand ${ENV} variables in rpcUrl _(enhancement)_

### high

- **#36** Add meter build to create scenario transactions with stellar-cli _(enhancement)_

## module:action

### trivial

- **#37** Add a full workflow example to docs/module-action.md _(enhancement, good first issue)_
- **#38** Upload meter-report.json as a workflow artifact _(enhancement)_
- **#39** Forward a metrics input to meter diff _(enhancement)_

### high

- **#40** Post the diff as a pull request comment _(enhancement)_
