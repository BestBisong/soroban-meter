#!/usr/bin/env bash
# soroban-meter project setup. Run from INSIDE your empty cloned repo folder.
# Usage: OWNER=your-org HOLDER="Your Name" EMAIL=you@example.com bash setup-project.sh
set -euo pipefail
: "${OWNER:?set OWNER to your GitHub org or user}" "${HOLDER:?set HOLDER to your name}" "${EMAIL:?set EMAIL to your contact email}"

mkdir -p '.devcontainer'
cat > '.devcontainer/devcontainer.json' <<'SM_EOF_0'
{
  "name": "soroban-meter",
  "image": "mcr.microsoft.com/devcontainers/javascript-node:22",
  "postCreateCommand": "npm install && npm test"
}
SM_EOF_0

mkdir -p '.github/ISSUE_TEMPLATE'
cat > '.github/ISSUE_TEMPLATE/bug_report.yml' <<'SM_EOF_1'
name: Bug report
description: Something is broken or behaves unexpectedly
labels: ["bug"]
body:
  - type: textarea
    id: problem
    attributes:
      label: Problem
      description: What is wrong today? Name the files or functions involved if you know them.
    validations:
      required: true
  - type: textarea
    id: repro
    attributes:
      label: Steps to reproduce
      description: The exact commands you ran and the output you saw.
    validations:
      required: true
  - type: textarea
    id: expected
    attributes:
      label: Expected behaviour
    validations:
      required: true
  - type: input
    id: version
    attributes:
      label: Version and environment
      description: Project version, Node version, OS.
SM_EOF_1

mkdir -p '.github/ISSUE_TEMPLATE'
cat > '.github/ISSUE_TEMPLATE/config.yml' <<'SM_EOF_2'
blank_issues_enabled: false
contact_links:
  - name: Security vulnerability
    url: https://github.com/__OWNER__/soroban-meter/security/policy
    about: Please report security problems privately, not as a public issue.
SM_EOF_2

mkdir -p '.github/ISSUE_TEMPLATE'
cat > '.github/ISSUE_TEMPLATE/feature_request.yml' <<'SM_EOF_3'
name: Feature request
description: Propose an improvement
labels: ["enhancement"]
body:
  - type: textarea
    id: problem
    attributes:
      label: Problem
      description: What is missing today and who is affected?
    validations:
      required: true
  - type: textarea
    id: change
    attributes:
      label: What to do
      description: The concrete change you propose.
    validations:
      required: true
  - type: textarea
    id: acceptance
    attributes:
      label: Acceptance criteria
      description: A checklist a reviewer can verify, including tests.
      value: |
        - [ ] 
        - [ ] Tests cover the change
    validations:
      required: true
SM_EOF_3

mkdir -p '.github'
cat > '.github/PULL_REQUEST_TEMPLATE.md' <<'SM_EOF_4'
## What does this PR do?

Closes #

## How was it verified?

## Checklist

- [ ] One issue per PR, linked with `Closes #N`
- [ ] Tests added or updated, and `npm test` passes
- [ ] Build and lint pass locally
- [ ] Docs updated if behaviour changed
- [ ] `CHANGELOG.md` updated under `[Unreleased]`
SM_EOF_4

mkdir -p '.github'
cat > '.github/dependabot.yml' <<'SM_EOF_5'
version: 2
updates:
  - package-ecosystem: github-actions
    directory: /
    schedule:
      interval: weekly
SM_EOF_5

mkdir -p '.github'
cat > '.github/labeler.yml' <<'SM_EOF_6'
"module:core":
  - changed-files:
      - any-glob-to-any-file: "packages/core/**"
"module:rpc":
  - changed-files:
      - any-glob-to-any-file: "packages/rpc/**"
"module:report":
  - changed-files:
      - any-glob-to-any-file: "packages/report/**"
"module:cli":
  - changed-files:
      - any-glob-to-any-file: "packages/cli/**"
"module:action":
  - changed-files:
      - any-glob-to-any-file: "packages/action/**"
SM_EOF_6

mkdir -p '.github/workflows'
cat > '.github/workflows/ci.yml' <<'SM_EOF_7'
name: CI
on:
  pull_request:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint
      - run: npm test
      - run: npm run check:docs
      - name: Demo runs from committed fixtures
        run: npm run demo
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
      - run: npm audit --audit-level=high
SM_EOF_7

mkdir -p '.github/workflows'
cat > '.github/workflows/dependency-review.yml' <<'SM_EOF_8'
name: Dependency review
on: pull_request
permissions:
  contents: read
jobs:
  dependency-review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/dependency-review-action@v4
SM_EOF_8

mkdir -p '.github/workflows'
cat > '.github/workflows/labeler.yml' <<'SM_EOF_9'
name: Label module
on: pull_request_target
permissions:
  contents: read
  pull-requests: write
jobs:
  label:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/labeler@v5
SM_EOF_9

cat > '.gitignore' <<'SM_EOF_10'
node_modules/
meter-report.json
base.json
head.json
.env
SM_EOF_10

cat > '.nvmrc' <<'SM_EOF_11'
22
SM_EOF_11

cat > 'CHANGELOG.md' <<'SM_EOF_12'
# Changelog

All notable changes are recorded here. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- `core`: `parseSimulation`, `decodeResourceTail`, report creation and validation, `diffReports`.
- `rpc`: `simulateTransaction` client with timeouts and retries, `testnet` preset.
- `report`: plain-text and Markdown renderers.
- `cli`: `meter run`, `meter show`, `meter diff`.
- `action`: composite GitHub Action.
- Documentation, CI, contributor tooling and 40 scoped issues.
SM_EOF_12

cat > 'CODE_OF_CONDUCT.md' <<'SM_EOF_13'
# Code of Conduct

We want soroban-meter to be a welcoming place for contributors of every background and experience level.

**Expected:** be respectful, assume good intent, give and accept constructive feedback, and credit other people's work.

**Not acceptable:** harassment, insults, discrimination, personal attacks, publishing others' private information, spam, and submitting work you did not write without saying so.

Maintainers may edit, reject or remove comments, issues and pull requests that break these rules, and may ban repeat offenders.

Report problems privately to __EMAIL__. Reports are handled in confidence.
SM_EOF_13

cat > 'CONTRIBUTING.md' <<'SM_EOF_14'
# Contributing to soroban-meter

Thanks for helping! This guide gets you from clone to merged PR.

## Setup

You need **Node 22+**. There are no runtime dependencies.

```bash
git clone https://github.com/__OWNER__/soroban-meter
cd soroban-meter
npm install
npm run lint        # syntax check every .js/.mjs file
npm test            # all suites, offline (uses a local mock RPC server)
npm run check:docs  # every module has a docs page, relative links resolve
```

Work on one module with `node --test packages/core/test`.

## Module map

| Module | Folder | Label |
| --- | --- | --- |
| core | `packages/core` | `module:core` |
| rpc | `packages/rpc` | `module:rpc` |
| report | `packages/report` | `module:report` |
| cli | `packages/cli` | `module:cli` |
| action | `packages/action` | `module:action` |

Modules talk to each other only through their `src/index.js` exports.

## Picking an issue

1. Browse open issues. Labels give the module (`module:*`), effort (`trivial`, `medium`, `high`) and type (`bug`, `enhancement`). `good first issue` marks the easiest starting points. [ISSUES.md](ISSUES.md) lists them all.
2. **Comment on the issue to claim it and wait to be assigned** before you start. If the issue is part of a Drips Wave, also apply through the Drips Wave app.
3. If you go quiet for several days the issue may be reassigned. A short update is always welcome.

## Pull requests

- One issue per PR. Put `Closes #N` in the PR description so the issue is linked and closed on merge.
- Some issues overlap (for example the two `meter diff` output issues). If your change touches the same code as another open issue, say so in the PR.
- Add or update tests, run `npm run lint`, `npm test` and `npm run check:docs`, update the docs page of the module you changed, and add a line to `CHANGELOG.md` under `[Unreleased]`.
- Keep the project dependency-free unless the issue says otherwise. Ask in the issue before adding a dependency.
- Keep PRs small and focused, and explain how you verified the change.
- Write your own code. AI assistance is fine if you understand and can explain every line you submit.

## Reviews

Maintainers aim to respond within a few days. Please respond to review comments promptly.

By contributing you agree to follow our [Code of Conduct](CODE_OF_CONDUCT.md).
SM_EOF_14

cat > 'ISSUES.md' <<'SM_EOF_15'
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
SM_EOF_15

cat > 'LICENSE' <<'SM_EOF_16'
MIT License

Copyright (c) 2026 __HOLDER__

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
SM_EOF_16

cat > 'README.md' <<'SM_EOF_17'
# soroban-meter

**Measure what each Soroban contract call costs (CPU, memory, ledger I/O, fees) and fail CI when a change makes it more expensive.** It complements the official [stellar-cli](https://developers.stellar.org/docs/tools/cli/stellar-cli) and Stellar RPC: they build and simulate, soroban-meter records the numbers and compares them over time. It does not replace either.

[![CI](https://github.com/__OWNER__/soroban-meter/actions/workflows/ci.yml/badge.svg)](https://github.com/__OWNER__/soroban-meter/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Soroban contracts run under hard resource limits, and fees follow resource use. A small refactor can push a function over a limit or double its fee, and teams usually find out late. soroban-meter turns the RPC's `simulateTransaction` result into a small JSON report, and `meter diff` compares two reports and exits non-zero on a regression.

> **Status: v0.1.** The core, RPC client, report renderers, CLI and GitHub Action work and are tested. See [what the numbers mean](docs/troubleshooting.md#what-the-numbers-mean) before you trust a threshold.

## Quickstart (2 minutes, no Stellar account needed)

Needs **Node 22+**. There are no runtime dependencies.

```bash
git clone https://github.com/__OWNER__/soroban-meter
cd soroban-meter
npm install
npm test
npm run demo      # shows a sample report and a sample regression, from committed fixtures
```

Or open the repo in a Codespace / dev container: it runs `npm install && npm test` for you ([`.devcontainer/devcontainer.json`](.devcontainer/devcontainer.json)).

### Measure a real contract

1. Build the transaction for one call with stellar-cli (check `stellar contract invoke --help` for your version):

   ```bash
   stellar contract invoke --id <CONTRACT_ID> --source <IDENTITY> --network testnet --build-only -- transfer --from <A> --to <B> --amount 10
   ```

   It prints a base64 transaction envelope.
2. Put it in a scenarios file (see [`examples/scenarios.example.json`](examples/scenarios.example.json)):

   ```json
   { "network": "testnet", "scenarios": [{ "name": "token.transfer", "transaction": "AAAAAgAAAA..." }] }
   ```
3. Measure, then compare after your change:

   ```bash
   npx meter run meter.scenarios.json --out base.json      # on main
   npx meter run meter.scenarios.json --out head.json      # on your branch
   npx meter diff base.json head.json --max-increase 5%    # exit 1 on regression
   ```

## Architecture

```
  scenarios.json ──▶ cli ──▶ rpc ──────────▶ Soroban RPC (simulateTransaction)
                      │       │
                      │       ▼ result
                      │     core: parseSimulation ──▶ report.json
                      │
                      ├──▶ core: diffReports(base, head) ──▶ regressions? exit code
                      └──▶ report: table / Markdown ──▶ terminal, PR summary
                      
  action: runs the cli in GitHub Actions and writes the diff to the job summary
```

## Modules

Each module is a workspace package with its own tests, docs page and `module:<name>` label.

| Module | Package | What it does | Docs |
| --- | --- | --- | --- |
| core | [`packages/core`](packages/core) | Decode simulation results, build and validate reports, diff them | [module-core](docs/module-core.md) |
| rpc | [`packages/rpc`](packages/rpc) | `simulateTransaction` client with timeouts and retries, network presets | [module-rpc](docs/module-rpc.md) |
| report | [`packages/report`](packages/report) | Plain-text tables and Markdown output | [module-report](docs/module-report.md) |
| cli | [`packages/cli`](packages/cli) | The `meter` command: `run`, `show`, `diff` | [module-cli](docs/module-cli.md) |
| action | [`packages/action`](packages/action) | Composite GitHub Action | [module-action](docs/module-action.md) |

## Configuration

Scenarios file fields (full reference: [docs/configuration.md](docs/configuration.md)):

| Field | Default | Notes |
| --- | --- | --- |
| `network` | `testnet` | `testnet` has a built-in public RPC URL. `mainnet` needs `rpcUrl`. |
| `rpcUrl` | network preset | Overridden by `--rpc-url`. |
| `instructionLeeway` | not sent | Sent to the RPC as `resourceConfig.instructionLeeway`. |
| `scenarios[].name` | required | Unique name used to match scenarios between reports. |
| `scenarios[].transaction` | required | Base64 transaction envelope with one `invokeHostFunction` operation. |

CLI exit codes: `0` success, `1` failed scenario or regression, `2` usage or input error, `3` unexpected error.

## Docs

[Install](docs/install.md) · [Configuration](docs/configuration.md) · [Troubleshooting](docs/troubleshooting.md) · [Architecture](docs/architecture.md) · [CONTRIBUTING](CONTRIBUTING.md) · [ISSUES](ISSUES.md) · [CHANGELOG](CHANGELOG.md)

## Contributing

There are 40 scoped issues, labelled by module and effort, with good first issues for newcomers. Start with [CONTRIBUTING.md](CONTRIBUTING.md) and [ISSUES.md](ISSUES.md). Comment on an issue to claim it and wait to be assigned.

## License

[MIT](LICENSE)
SM_EOF_17

cat > 'SECURITY.md' <<'SM_EOF_18'
# Security Policy

## Reporting a vulnerability

Please do **not** open a public issue for security problems. Email __EMAIL__ with a description, reproduction steps and the affected version. You will get a reply within 7 days.

## Supported versions

Only the latest release on `main` receives security fixes.
SM_EOF_18

mkdir -p 'docs'
cat > 'docs/architecture.md' <<'SM_EOF_19'
# Architecture

```
scenarios.json ──▶ cli ──▶ rpc ──▶ Soroban RPC
                    │        │
                    │        ▼
                    │      core.parseSimulation ──▶ report.json
                    ├──▶ core.diffReports(base, head)
                    └──▶ report.renderReportTable / renderDiffMarkdown
```

- **core** has no dependencies and does no I/O. It turns an RPC `result` into a flat measurement, builds and validates reports, and compares two reports.
- **rpc** is the only package that talks to the network. It validates input, sends one JSON-RPC request, and retries network errors, timeouts, HTTP 429 and HTTP 5xx with exponential backoff.
- **report** renders data from core as text and Markdown. It never reads files.
- **cli** wires them together, owns argument parsing, file I/O and exit codes. `main(argv, io)` takes its streams and `fetch` as arguments, so tests run it in-process with a fake RPC.
- **action** is a composite GitHub Action that calls the cli.

Design choices:

- **No runtime dependencies.** The package is small, easy to audit and needs no install step beyond linking workspaces.
- **Reports are plain JSON** with a `version` field so they can be committed as baselines.
- **A failed scenario is data, not a crash.** It is recorded with `ok: false` and the error text, so one broken call does not hide the others.
SM_EOF_19

mkdir -p 'docs'
cat > 'docs/configuration.md' <<'SM_EOF_20'
# Configuration

## Scenarios file

```json
{
  "network": "testnet",
  "rpcUrl": "https://soroban-testnet.stellar.org",
  "instructionLeeway": 0,
  "scenarios": [
    { "name": "token.transfer", "transaction": "<base64 transaction envelope>" }
  ]
}
```

| Field | Required | Default | Notes |
| --- | --- | --- | --- |
| `network` | no | `testnet` | `testnet` or `mainnet`. |
| `rpcUrl` | for mainnet | preset | Any `http(s)` Soroban RPC URL. `--rpc-url` overrides it. |
| `instructionLeeway` | no | not sent | Non-negative integer, sent as `resourceConfig.instructionLeeway`. `--leeway` overrides it. |
| `scenarios` | yes | none | Non-empty array. |
| `scenarios[].name` | yes | none | Unique. Used to match scenarios between two reports. |
| `scenarios[].transaction` | yes | none | Base64 `TransactionEnvelope` with exactly one `invokeHostFunction` operation. |

### Getting a transaction

```bash
stellar contract invoke --id <CONTRACT_ID> --source <IDENTITY> --network testnet --build-only -- <function> <args>
```

`--build-only` writes the base64 transaction to stdout instead of sending it. Check `stellar contract invoke --help` for the flags in your stellar-cli version.

## Commands

| Command | Options |
| --- | --- |
| `meter run <scenarios.json>` | `--out report.json` (default `meter-report.json`), `--network`, `--rpc-url`, `--leeway N`, `--json` |
| `meter show <report.json>` | `--markdown` |
| `meter diff <base.json> <head.json>` | `--max-increase 5%` (default), `--metrics cpuInsns,minResourceFee` (default), `--markdown` |

Valid metrics: `cpuInsns`, `memBytes`, `readBytes`, `writeBytes`, `minResourceFee`.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | Success, no regressions |
| 1 | A scenario failed or a metric increased by more than the threshold |
| 2 | Usage or input error (bad flag, missing file, invalid scenarios file) |
| 3 | Unexpected error |

## Report format

`meter run` writes JSON with `version: 1`, `network`, `rpcUrl`, `generatedAt` and a `scenarios` array. Each scenario has `name`, `ok`, `error`, `cpuInsns`, `memBytes`, `readBytes`, `writeBytes`, `minResourceFee` and `latestLedger`. Values that were not available are `null`.
SM_EOF_20

mkdir -p 'docs'
cat > 'docs/install.md' <<'SM_EOF_21'
# Install

soroban-meter needs **Node 22 or newer** and has no runtime dependencies.

## From source

```bash
git clone https://github.com/__OWNER__/soroban-meter
cd soroban-meter
npm install
npx meter --version
```

`npm install` links the workspace packages together; it downloads nothing else. Use `npx meter ...` inside the repo, or call `node packages/cli/bin/meter.js ...` directly.

## What you also need to measure a real contract

- [stellar-cli](https://developers.stellar.org/docs/tools/cli/stellar-cli) to build the transaction for each call (`stellar contract invoke ... --build-only`).
- A deployed contract and a Soroban RPC endpoint. Testnet has a built-in default; mainnet needs an RPC provider URL.

You do **not** need either to try the demo: `npm run demo` uses committed sample data.

## Dev container

Open the repo in a GitHub Codespace or VS Code "Reopen in Container". It installs and tests automatically.
SM_EOF_21

mkdir -p 'docs'
cat > 'docs/module-action.md' <<'SM_EOF_22'
# Module: action

`packages/action/action.yml` is a composite GitHub Action that runs `meter run`, and, when a baseline is given, `meter diff`, writing the Markdown diff to the job summary.

## Inputs

| Input | Required | Default | Notes |
| --- | --- | --- | --- |
| `scenarios` | yes | none | Path to the scenarios JSON file. |
| `baseline` | no | empty | Path to a baseline report. When set, the job fails on regressions. |
| `max-increase` | no | `5%` | Largest allowed increase per metric. |
| `rpc-url` | no | empty | Required for mainnet; testnet has a built-in default. |

The measured report is written to `meter-report.json` in the workspace.

## Minimal usage

```yaml
- uses: actions/checkout@v4
- uses: __OWNER__/soroban-meter/packages/action@main
  with:
    scenarios: meter.scenarios.json
    baseline: meter.baseline.json
```

## Tests

`node --test packages/action/test` checks the shape of `action.yml`.
SM_EOF_22

mkdir -p 'docs'
cat > 'docs/module-cli.md' <<'SM_EOF_23'
# Module: cli

Package `@soroban-meter/cli` in `packages/cli`. Provides the `meter` command.

```
meter run <scenarios.json> [--out report.json] [--network testnet] [--rpc-url URL] [--leeway N] [--json]
meter show <report.json> [--markdown]
meter diff <base.json> <head.json> [--max-increase 5%] [--metrics cpuInsns,minResourceFee] [--markdown]
```

Full option and exit code reference: [configuration](configuration.md).

## Structure

| File | Role |
| --- | --- |
| `bin/meter.js` | Entry point; sets the exit code from `main()`. |
| `src/main.js` | `main(argv, io)`: dispatch and error to exit code mapping. Takes streams, `fetch` and `cwd` as arguments so it can be tested in-process. |
| `src/commands/run.js` | Simulate each scenario, write the report, print a table. |
| `src/commands/show.js` | Print a report. |
| `src/commands/diff.js` | Compare two reports. |
| `src/config.js` | Load and validate the scenarios file. |
| `src/io.js`, `src/errors.js` | `readJson` and `UsageError` (exit code 2). |

## Tests

`node --test packages/cli/test` runs the CLI with a fake `fetch` and the committed fixtures.
SM_EOF_23

mkdir -p 'docs'
cat > 'docs/module-core.md' <<'SM_EOF_24'
# Module: core

Package `@soroban-meter/core` in `packages/core`. Pure functions, no dependencies, no I/O.

## Public API

| Export | Purpose |
| --- | --- |
| `parseSimulation(result)` | Turn the JSON-RPC `result` of `simulateTransaction` into `{ ok, error, cpuInsns, memBytes, readBytes, writeBytes, minResourceFee, latestLedger }`. |
| `decodeResourceTail(b64)` | Read instructions, read bytes, write bytes and resource fee from base64 `SorobanTransactionData`. |
| `base64ToBytes(b64)` | Base64 to `Uint8Array`, rejecting empty input. |
| `createReport({ network, rpcUrl, scenarios })` | Build a version 1 report. |
| `validateReport(report)` | Throw if a report is malformed or has duplicate scenario names. |
| `diffReports(base, head, { maxIncreasePct, metrics })` | Compare two reports. Returns `rows`, `added`, `removed`, `failed`, `regressions` and `passed`. |
| `parseThreshold(input)` | `"5%"` or `5` to the number 5. |
| `METRICS` | `cpuInsns`, `memBytes`, `readBytes`, `writeBytes`, `minResourceFee`. |

## How resources are decoded

`SorobanTransactionData` is `ext`, then `resources` (footprint, instructions, read bytes, write bytes), then `resourceFee`. Everything after the footprint is fixed width, so the last 20 bytes are always instructions (u32), read bytes (u32), write bytes (u32) and resourceFee (i64), whatever the size of the footprint. `decodeResourceTail` reads exactly those bytes. Counting footprint entries needs a full XDR walk and is not implemented yet.

## Diff statuses

`regression` (increase above the threshold), `increased` (up but within it), `unchanged`, `improved`, `n/a` (a value is missing on either side). A scenario that fails in head fails the whole diff.

## Tests

`node --test packages/core/test`
SM_EOF_24

mkdir -p 'docs'
cat > 'docs/module-report.md' <<'SM_EOF_25'
# Module: report

Package `@soroban-meter/report` in `packages/report`. Renders data; never reads files or the network.

## Public API

| Export | Purpose |
| --- | --- |
| `renderTable(headers, rows)` | Aligned plain-text table. First column left-aligned, others right-aligned. |
| `renderReportTable(report)` | Plain-text table of a report. |
| `renderReportMarkdown(report)` | Markdown table of a report. |
| `renderDiffMarkdown(diff)` | Markdown summary of a `diffReports` result, for PR summaries. |
| `formatNumber(n)` | `1,234,567`, or `-` for missing values. |
| `formatPct(pct)` | `+12.3%`, `-3.2%`, or `n/a`. |

## Tests

`node --test packages/report/test`
SM_EOF_25

mkdir -p 'docs'
cat > 'docs/module-rpc.md' <<'SM_EOF_26'
# Module: rpc

Package `@soroban-meter/rpc` in `packages/rpc`. The only package that uses the network.

## Public API

| Export | Purpose |
| --- | --- |
| `simulateTransaction({ rpcUrl, transaction, instructionLeeway, timeoutMs, retries, retryDelayMs, fetchImpl })` | Send one `simulateTransaction` JSON-RPC request and return its `result`. |
| `RpcError` | Error with `status`, `code` and `retryable`. |
| `NETWORKS` | Network presets (`testnet` has a public RPC URL; `mainnet` does not). |
| `resolveRpcUrl({ network, rpcUrl })` | An explicit URL wins, otherwise the preset, otherwise an error. |

## Behaviour

- Defaults: 15 second timeout, 2 retries, 500 ms base delay doubled after each attempt.
- Retried: network errors, timeouts, HTTP 429, HTTP 5xx.
- Not retried: other HTTP errors, JSON-RPC errors, invalid JSON, missing `result`.
- `instructionLeeway` is sent as `resourceConfig.instructionLeeway` only when you set it.
- `fetchImpl` lets tests inject a fake `fetch`.

## Tests

`node --test packages/rpc/test` starts a local HTTP server; no internet needed.
SM_EOF_26

mkdir -p 'docs'
cat > 'docs/troubleshooting.md' <<'SM_EOF_27'
# Troubleshooting

## What the numbers mean

`simulateTransaction` returns the resources the RPC recommends reserving for a transaction. soroban-meter reads CPU instructions and read/write bytes from the base64 `transactionData` in that response, and `minResourceFee` from the response. These are **recommended reservations from a simulation**, not a precise trace of what the call burns, and the RPC may add a safety margin. Compare like with like: same network, same RPC provider, same `instructionLeeway`, and similar ledger state. A change of a few percent between two runs can be noise, which is why `meter diff` has a threshold.

`memBytes` comes from the response's `cost` field. The RPC docs only show `cost` in example output, not in the response schema, so it may be missing; it then shows as `-` and is never counted as a regression.

How the tail of `transactionData` is read: see [module-core](module-core.md#how-resources-are-decoded).

## Errors

| Message | Cause and fix |
| --- | --- |
| `cannot read <file>` / `is not valid JSON` | Wrong path or a corrupt file. Paths are relative to where you run `meter`. |
| `"scenarios" must be a non-empty array` | The scenarios file has no scenarios. |
| `network "mainnet" has no public RPC preset` | Pass `--rpc-url` or set `rpcUrl`. |
| `RPC returned HTTP 429` | Rate limited. The client retries; use a provider with a higher limit. |
| `network error: ...` | RPC unreachable or timed out (15 s default). Check the URL and your connection. |
| `failed: HostError ...` in the table | The simulation itself failed: wrong arguments, missing auth, or contract error. Fix the transaction and rebuild it. |
| `simulation result contained no resource data` | The RPC replied without `transactionData` or `cost`. Check the provider and the RPC version. |

## Tests fail on my machine

Run `node --version`; you need 22 or newer. Tests start a local HTTP server on a random port and need no internet.
SM_EOF_27

mkdir -p 'examples'
cat > 'examples/scenarios.example.json' <<'SM_EOF_28'
{
  "network": "testnet",
  "scenarios": [
    {
      "name": "token.transfer",
      "transaction": "PASTE_BASE64_TRANSACTION_ENVELOPE_FROM_stellar_contract_invoke_--build-only"
    }
  ]
}
SM_EOF_28

mkdir -p 'fixtures'
cat > 'fixtures/sample-report-head.json' <<'SM_EOF_29'
{
  "version": 1,
  "tool": "soroban-meter",
  "network": "testnet",
  "rpcUrl": "https://soroban-testnet.stellar.org",
  "generatedAt": "2026-01-02T00:00:00.000Z",
  "note": "Synthetic sample data for the demo. It was not measured from a real contract.",
  "scenarios": [
    { "name": "token.transfer", "ok": true, "error": null, "cpuInsns": 1832000, "memBytes": 1301200, "readBytes": 1200, "writeBytes": 300, "minResourceFee": 97100, "latestLedger": 2552200 },
    { "name": "token.mint", "ok": true, "error": null, "cpuInsns": 1350000, "memBytes": 1170000, "readBytes": 980, "writeBytes": 280, "minResourceFee": 79800, "latestLedger": 2552200 },
    { "name": "vault.deposit", "ok": true, "error": null, "cpuInsns": 3150000, "memBytes": 2411000, "readBytes": 2400, "writeBytes": 640, "minResourceFee": 141500, "latestLedger": 2552200 }
  ]
}
SM_EOF_29

mkdir -p 'fixtures'
cat > 'fixtures/sample-report.json' <<'SM_EOF_30'
{
  "version": 1,
  "tool": "soroban-meter",
  "network": "testnet",
  "rpcUrl": "https://soroban-testnet.stellar.org",
  "generatedAt": "2026-01-01T00:00:00.000Z",
  "note": "Synthetic sample data for the demo. It was not measured from a real contract.",
  "scenarios": [
    { "name": "token.transfer", "ok": true, "error": null, "cpuInsns": 1635562, "memBytes": 1295756, "readBytes": 1200, "writeBytes": 300, "minResourceFee": 90353, "latestLedger": 2552139 },
    { "name": "token.mint", "ok": true, "error": null, "cpuInsns": 1402210, "memBytes": 1180044, "readBytes": 980, "writeBytes": 280, "minResourceFee": 81200, "latestLedger": 2552139 },
    { "name": "vault.deposit", "ok": true, "error": null, "cpuInsns": 3120400, "memBytes": 2410880, "readBytes": 2400, "writeBytes": 640, "minResourceFee": 140900, "latestLedger": 2552139 }
  ]
}
SM_EOF_30

mkdir -p 'issues'
cat > 'issues/issues.json' <<'SM_EOF_31'
[
  {
    "number": 1,
    "module": "core",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Add a Measurement typedef for the parseSimulation return value",
    "problem": "`parseSimulation` in `packages/core/src/parse.js` returns a flat object, but its shape is only visible by reading the code, so editors give no autocomplete and callers guess field names.",
    "todo": "Add a JSDoc `@typedef {object} Measurement` describing every field and use it in the `@returns` of `parseSimulation`.",
    "criteria": [
      "Typedef lists ok, error, cpuInsns, memBytes, readBytes, writeBytes, minResourceFee and latestLedger with types and nullability",
      "`npm run lint` and `npm test` pass",
      "No behaviour change"
    ]
  },
  {
    "number": 2,
    "module": "core",
    "effort": "trivial",
    "type": "bug",
    "goodFirstIssue": false,
    "title": "parseThreshold accepts hex and exponent notation",
    "problem": "`parseThreshold` in `packages/core/src/diff.js` uses `Number()`, so `parseThreshold(\"0x10\")` returns 16 and `parseThreshold(\"1e2\")` returns 100. The docs only promise `5` or `5%`, so a typo can silently set a huge threshold.",
    "todo": "Only accept plain decimal numbers with an optional trailing `%` (for example by matching `/^\\d+(\\.\\d+)?%?$/` before converting).",
    "criteria": [
      "`\"0x10\"` and `\"1e2\"` throw `RangeError`",
      "`5`, `\"5\"`, `\"5%\"` and `\"2.5%\"` still work",
      "Tests added in `packages/core/test/diff.test.js`"
    ]
  },
  {
    "number": 3,
    "module": "core",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Surface restorePreamble in parseSimulation",
    "problem": "The simulateTransaction docs say a present `restorePreamble` means archived entries must be restored before the transaction can be submitted. `parseSimulation` in `packages/core/src/parse.js` ignores it, so a measurement can look healthy for a call that would not succeed on-chain.",
    "todo": "Add `needsRestore` (boolean) and `restoreFee` (number or null, from `restorePreamble.minResourceFee`) to the `parseSimulation` result.",
    "criteria": [
      "Both fields are present on every result, `false`/`null` when there is no preamble",
      "Tests cover a result with and without `restorePreamble`",
      "Existing parse tests still pass"
    ]
  },
  {
    "number": 4,
    "module": "core",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add an optional meta object to createReport",
    "problem": "`createReport` in `packages/core/src/report.js` cannot record where a report came from (commit SHA, branch, workflow run), which makes old reports hard to trace.",
    "todo": "Accept an optional plain-object `meta` argument, store it as `report.meta` when provided, and leave `validateReport` accepting reports with or without it.",
    "criteria": [
      "`createReport({ scenarios, meta: { sha: \"abc\" } }).meta.sha === \"abc\"`",
      "No `meta` key is added when the argument is omitted",
      "Tests added in `packages/core/test/`"
    ]
  },
  {
    "number": 5,
    "module": "core",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Test that every shipped fixture passes validateReport",
    "problem": "The files in `fixtures/` feed `npm run demo` and the CLI tests, but nothing in `packages/core/test/` checks they stay valid reports.",
    "todo": "Add a test that reads every `fixtures/*.json` file and asserts `validateReport` accepts it.",
    "criteria": [
      "Test fails if a fixture is edited into an invalid report",
      "`npm test` passes"
    ]
  },
  {
    "number": 6,
    "module": "core",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Validate metric field types in validateReport",
    "problem": "`validateReport` in `packages/core/src/report.js` only checks scenario names. A report with `\"cpuInsns\": \"100\"` (a string) passes validation, and `diffReports` then silently marks it `n/a`.",
    "todo": "Require each scenario to have a boolean `ok` and every key in `METRICS` to be a number or `null`. Throw a `TypeError` naming the scenario and the field.",
    "criteria": [
      "Invalid types throw with a message that names the scenario and field",
      "Both files in `fixtures/` still validate",
      "Tests cover each failure case"
    ]
  },
  {
    "number": 7,
    "module": "core",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Report scenarios that already failed in the baseline",
    "problem": "In `diffReports` (`packages/core/src/diff.js`), a scenario with `ok: false` in the base report and `ok: true` in head produces rows full of `n/a` with no explanation, so a broken baseline looks like a clean pass.",
    "todo": "Add `baselineFailed: string[]` to the `diffReports` result listing those scenario names. Do not change `passed`.",
    "criteria": [
      "Result contains `baselineFailed` (empty array when none)",
      "Rows for those scenarios keep status `n/a`",
      "Tests added in `packages/core/test/diff.test.js`"
    ]
  },
  {
    "number": 8,
    "module": "core",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Allow per-metric thresholds in diffReports",
    "problem": "`diffReports` takes one `maxIncreasePct` for every metric. CPU instructions and fees usually need different tolerances.",
    "todo": "Accept `maxIncreasePct` as either a number (current behaviour) or an object such as `{ default: 5, minResourceFee: 10 }`. Echo the effective value per row.",
    "criteria": [
      "A number still behaves exactly as before",
      "An object applies per-metric values and falls back to `default`",
      "Invalid values throw `RangeError`",
      "Tests cover both forms"
    ]
  },
  {
    "number": 9,
    "module": "core",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add a minimum absolute change (minDelta) to diffReports",
    "problem": "`compareMetric` in `packages/core/src/diff.js` flags `writeBytes` going from 8 to 9 as a +12.5% regression even though the change is meaningless.",
    "todo": "Add a `minDelta` option (default 0). A change whose absolute value is `<= minDelta` is never a `regression`; report it as `increased`.",
    "criteria": [
      "Default behaviour is unchanged",
      "With `minDelta: 10`, a +9 change on a small base is `increased`, not `regression`",
      "Tests added"
    ]
  },
  {
    "number": 10,
    "module": "core",
    "effort": "high",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Count read-only and read-write footprint entries by decoding LedgerFootprint",
    "problem": "`decodeResourceTail` in `packages/core/src/xdr.js` reads only the fixed-width tail of `SorobanTransactionData`, so the number of ledger entries a call reads and writes, which strongly affects fees, is not measured.",
    "todo": "Implement a small dependency-free XDR reader that walks the `ext` union and the `LedgerFootprint` (read-only and read-write `LedgerKey` arrays, including contract data keys with `ScVal`). Expose `readOnlyEntries` and `readWriteEntries` from `parseSimulation` and add them to `METRICS`. Discuss in the issue before adding any dependency.",
    "criteria": [
      "Counts are correct for real XDR captured from a testnet simulation (describe how you captured it in the PR)",
      "Fields are `null` when decoding fails, never a thrown error",
      "Tests include at least one footprint with contract data keys",
      "`docs/module-core.md` documents the new metrics"
    ]
  },
  {
    "number": 11,
    "module": "rpc",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Add a futurenet preset to NETWORKS",
    "problem": "`NETWORKS` in `packages/rpc/src/networks.js` only has `testnet` and `mainnet`, so futurenet users must always pass an explicit RPC URL.",
    "todo": "Add a `futurenet` entry with its public RPC URL and network passphrase, taken from the official Stellar documentation (link the source in your PR).",
    "criteria": [
      "`resolveRpcUrl({ network: \"futurenet\" })` returns the documented URL",
      "Test added in `packages/rpc/test/client.test.js`",
      "`docs/configuration.md` lists the new network"
    ]
  },
  {
    "number": 12,
    "module": "rpc",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Include a response snippet in the invalid JSON error",
    "problem": "`attemptOnce` in `packages/rpc/src/client.js` throws `RPC returned invalid JSON` without any hint, but proxies and gateways often return an HTML error page that would explain the problem.",
    "todo": "Read the body with `response.text()`, parse it yourself, and include the first 200 characters in the `RpcError` message when parsing fails.",
    "criteria": [
      "Test with an HTML body asserts the message contains a snippet",
      "Successful responses behave as before"
    ]
  },
  {
    "number": 13,
    "module": "rpc",
    "effort": "trivial",
    "type": "bug",
    "goodFirstIssue": false,
    "title": "Validate timeoutMs, retries and retryDelayMs in simulateTransaction",
    "problem": "`simulateTransaction` in `packages/rpc/src/client.js` passes its numeric options through unchecked. With `retries: NaN` the check `attempt >= retries` is never true, so a retryable error retries forever. A negative `timeoutMs` makes `AbortSignal.timeout` throw an unclear error.",
    "todo": "Throw a `TypeError` before sending unless `timeoutMs` is a positive integer and `retries` and `retryDelayMs` are non-negative integers.",
    "criteria": [
      "`retries: NaN`, `timeoutMs: -1` and `retryDelayMs: 1.5` each throw `TypeError` immediately",
      "Defaults still work",
      "Tests added in `packages/rpc/test/client.test.js`"
    ]
  },
  {
    "number": 14,
    "module": "rpc",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add jitter to the retry backoff",
    "problem": "The delay in `simulateTransaction` is exactly `retryDelayMs * 2 ** attempt`, so many parallel runs hitting a rate limit all retry at the same moment.",
    "todo": "Multiply each delay by a random factor between 0.5 and 1.5, using an injectable `random` option (default `Math.random`) so tests stay deterministic.",
    "criteria": [
      "Delay stays within 50% to 150% of the base value",
      "Tests inject `random` and assert the computed delay",
      "Existing retry tests still pass"
    ]
  },
  {
    "number": 15,
    "module": "rpc",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Test the timeout path of simulateTransaction",
    "problem": "`packages/rpc/test/client.test.js` covers HTTP errors and retries but not the timeout path that uses `AbortSignal.timeout`.",
    "todo": "Add a test where the mock server never responds, call with `timeoutMs: 50` and `retries: 0`, and assert a retryable `RpcError` is thrown.",
    "criteria": [
      "Test passes reliably (run it 20 times locally)",
      "The mock server is closed cleanly so the test run exits"
    ]
  },
  {
    "number": 16,
    "module": "rpc",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Honor Retry-After on HTTP 429",
    "problem": "`attemptOnce` in `packages/rpc/src/client.js` treats a 429 like any 5xx and ignores the `Retry-After` header, so the client may retry sooner than the provider allows.",
    "todo": "When a 429 includes `Retry-After` (seconds or an HTTP date), wait at least that long, capped at 30 seconds. Add an injectable `sleepImpl` option so tests do not actually wait.",
    "criteria": [
      "Seconds and HTTP-date forms are both handled",
      "The cap is enforced and tested",
      "Tests use `sleepImpl`, not real timers"
    ]
  },
  {
    "number": 17,
    "module": "rpc",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Allow custom HTTP headers for RPC providers",
    "problem": "`simulateTransaction` only sends `content-type`. Several RPC providers authenticate with an API-key header.",
    "todo": "Add a `headers` option merged into the request. `content-type` stays `application/json`. Never include header values in error messages or logs.",
    "criteria": [
      "A custom header reaches the mock server in a test",
      "Attempting to override `content-type` is ignored or rejected (document which)",
      "Error messages never contain header values"
    ]
  },
  {
    "number": 18,
    "module": "rpc",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add a getLatestLedger helper",
    "problem": "There is no cheap way to check that an RPC URL is reachable before running scenarios. The Soroban RPC has a `getLatestLedger` method for this.",
    "todo": "Refactor the shared request and retry code in `packages/rpc/src/client.js` into an internal `rpcCall(method, params, options)`, use it from `simulateTransaction`, and export a new `getLatestLedger`.",
    "criteria": [
      "`simulateTransaction` behaviour and all existing tests are unchanged",
      "`getLatestLedger` returns the JSON-RPC `result`",
      "New tests with the mock server"
    ]
  },
  {
    "number": 19,
    "module": "report",
    "effort": "trivial",
    "type": "bug",
    "goodFirstIssue": true,
    "title": "Escape pipes in scenario names in Markdown tables",
    "problem": "`renderReportMarkdown` and `renderDiffMarkdown` in `packages/report/src/markdown.js` interpolate scenario names directly, so a name containing `|` breaks the table layout.",
    "todo": "Add a small `escapeCell` helper that escapes `|` as `\\|` and replaces newlines with spaces, and use it for every user-supplied cell.",
    "criteria": [
      "A scenario named `a|b` renders as one cell in both renderers",
      "Tests added in `packages/report/test/report.test.js`"
    ]
  },
  {
    "number": 20,
    "module": "report",
    "effort": "trivial",
    "type": "bug",
    "goodFirstIssue": false,
    "title": "formatPct prints -0.0% for tiny decreases",
    "problem": "`formatPct(-0.04)` in `packages/report/src/format.js` returns `-0.0%` because `toFixed(1)` keeps the sign.",
    "todo": "If the rounded value is zero, return `0.0%` regardless of sign.",
    "criteria": [
      "`formatPct(-0.04)` and `formatPct(0.04)` both return `0.0%`",
      "Other outputs are unchanged",
      "Test added"
    ]
  },
  {
    "number": 21,
    "module": "report",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add status icons to the Markdown diff table",
    "problem": "The Status column in `renderDiffMarkdown` (`packages/report/src/markdown.js`) is plain text, which is hard to scan in a pull-request summary.",
    "todo": "Prefix the status text with an icon: ✅ improved or unchanged, ⚠️ increased, ❌ regression, ➖ n/a. Keep the text so it stays searchable.",
    "criteria": [
      "All five statuses have an icon",
      "Existing assertions in the report tests are updated",
      "Docs example in `docs/module-report.md` updated"
    ]
  },
  {
    "number": 22,
    "module": "report",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Truncate long error messages in renderReportTable",
    "problem": "A failed scenario puts the full RPC error into the Status column of `renderReportTable` (`packages/report/src/table.js`). Multi-line host errors make the table unreadable.",
    "todo": "Show only the first line, cut to 80 characters with an ellipsis. The full text stays in the JSON report.",
    "criteria": [
      "A 300-character multi-line error renders as one short line",
      "Short errors are unchanged",
      "Test added"
    ]
  },
  {
    "number": 23,
    "module": "report",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Add golden-file tests for renderReportMarkdown",
    "problem": "`packages/report/test/report.test.js` checks the Markdown output with loose regexes, so layout changes can slip through.",
    "todo": "Add `packages/report/test/golden/report.md` with the expected output for `fixtures/sample-report.json` and a test that compares the renderer output to it exactly.",
    "criteria": [
      "Golden file committed and test passes",
      "Changing the renderer layout makes the test fail",
      "README of the test folder explains how to refresh the golden file"
    ]
  },
  {
    "number": 24,
    "module": "report",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add renderReportCsv",
    "problem": "The report package can render text and Markdown but there is no spreadsheet-friendly export.",
    "todo": "Add `renderReportCsv(report)` with a header row, RFC 4180 quoting, and empty cells for `null`. Export it from `packages/report/src/index.js`.",
    "criteria": [
      "Names with commas, quotes and newlines are quoted correctly",
      "`null` values become empty cells",
      "Tests added",
      "`docs/module-report.md` documents the function"
    ]
  },
  {
    "number": 25,
    "module": "report",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Sort diff rows by severity",
    "problem": "`renderDiffMarkdown` lists rows in scenario order, so a regression can be buried at the bottom of a long table.",
    "todo": "Add and export a `sortRows(rows)` helper that puts regressions first, then by largest percentage change, and use it in `renderDiffMarkdown`.",
    "criteria": [
      "Regressions appear before everything else",
      "Sorting does not mutate the input array",
      "Tests added"
    ]
  },
  {
    "number": 26,
    "module": "report",
    "effort": "high",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Render diffs as a self-contained HTML page",
    "problem": "CI artifacts are easiest to read as a web page, but the report package only produces text and Markdown.",
    "todo": "Add `renderDiffHtml(diff)` returning one HTML string with inline CSS, a table coloured by status, and a bar per row showing the percentage change. No external requests, and every value must be HTML-escaped.",
    "criteria": [
      "Output has no external URLs or scripts",
      "A scenario named `<script>alert(1)</script>` is escaped in a test",
      "Works for diffs with failed, added and removed scenarios",
      "Documented in `docs/module-report.md`"
    ]
  },
  {
    "number": 27,
    "module": "cli",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add --allow-failures to meter run",
    "problem": "`runCommand` in `packages/cli/src/commands/run.js` exits 1 when any scenario fails. For exploratory runs you may still want exit code 0 and the full report.",
    "todo": "Add a boolean `--allow-failures` flag that makes `meter run` exit 0 even when scenarios failed. Failed scenarios still appear with `ok: false` in the report.",
    "criteria": [
      "Without the flag nothing changes",
      "With the flag a failing scenario gives exit code 0 and `ok: false` in the report file",
      "Flag is in the help text and `docs/module-cli.md`",
      "Tests added in `packages/cli/test/cli.test.js`"
    ]
  },
  {
    "number": 28,
    "module": "cli",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Colorize status in text output",
    "problem": "The text output of `meter diff` and `meter show` is plain, so regressions are easy to miss in a terminal.",
    "todo": "Colour regression red and improved green with ANSI codes when `stdout.isTTY` is true and `NO_COLOR` is unset. Add a `--no-color` flag.",
    "criteria": [
      "No ANSI codes are written when output is piped or `NO_COLOR` is set",
      "Tests use a fake stdout with `isTTY`",
      "Flag documented"
    ]
  },
  {
    "number": 29,
    "module": "cli",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Detect the placeholder transaction from the example scenarios file",
    "problem": "`examples/scenarios.example.json` contains a `PASTE_BASE64_...` placeholder. Running `meter run` on it produces a confusing RPC error.",
    "todo": "In `loadScenarios` (`packages/cli/src/config.js`), reject transactions that start with `PASTE_` with a `UsageError` that points to `docs/configuration.md`.",
    "criteria": [
      "Running `meter run examples/scenarios.example.json` exits 2 with the helpful message",
      "Real transactions are unaffected",
      "Test added"
    ]
  },
  {
    "number": 30,
    "module": "cli",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Test the added and removed scenario output of meter diff",
    "problem": "`packages/cli/test/cli.test.js` never exercises the `added:` and `removed:` lines that `renderDiffText` in `packages/cli/src/commands/diff.js` prints.",
    "todo": "Add a test that writes two temporary reports with different scenario names and asserts both lines appear and the exit code is 0.",
    "criteria": [
      "Test passes",
      "Test fails if the lines are removed from `renderDiffText`"
    ]
  },
  {
    "number": 31,
    "module": "cli",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Support per-command help",
    "problem": "`HELP` in `packages/cli/src/main.js` is a single block, so `meter run --help` is treated as an unknown option error.",
    "todo": "Add short help text for `run`, `show` and `diff`, shown for `meter <command> --help` and `meter help <command>`.",
    "criteria": [
      "Each command prints its own help and exits 0",
      "Unknown options still exit 2",
      "Tests added"
    ]
  },
  {
    "number": 32,
    "module": "cli",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add --concurrency to meter run",
    "problem": "`runCommand` simulates scenarios one by one, which is slow for large suites.",
    "todo": "Add `--concurrency N` (default 1, maximum 8). Results must keep the order of the scenarios file.",
    "criteria": [
      "Result order matches the scenarios file",
      "A test with a fake `fetchImpl` proves no more than N requests are in flight",
      "Values outside 1-8 exit 2"
    ]
  },
  {
    "number": 33,
    "module": "cli",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add --json to meter diff",
    "problem": "`diffCommand` can print text or Markdown but CI scripts cannot consume the result easily.",
    "todo": "Add `--json` that prints the full `diffReports` result as JSON. It cannot be combined with `--markdown` (usage error).",
    "criteria": [
      "Output parses as JSON and includes `rows`, `regressions` and `passed`",
      "Exit code logic is unchanged",
      "Tests added"
    ]
  },
  {
    "number": 34,
    "module": "cli",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add a meter init command",
    "problem": "New users must hand-write a scenarios file. There is no command that creates a valid starting point.",
    "todo": "Add `meter init [file]` that writes a skeleton scenarios file (testnet, one placeholder scenario) to `meter.scenarios.json`, and refuses to overwrite an existing file unless `--force` is given.",
    "criteria": [
      "Created file passes the structure checks in `loadScenarios` except for the placeholder transaction",
      "Existing files are never overwritten without `--force`",
      "Tests use a temporary directory"
    ]
  },
  {
    "number": 35,
    "module": "cli",
    "effort": "medium",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Expand ${ENV} variables in rpcUrl",
    "problem": "RPC providers often put the API key in the URL. `loadScenarios` (`packages/cli/src/config.js`) returns `rpcUrl` as written, so users end up committing secrets.",
    "todo": "Expand `${NAME}` placeholders in `rpcUrl` from `process.env` (injectable for tests). Fail with a `UsageError` if a variable is unset. The expanded URL must never be printed.",
    "criteria": [
      "`\"https://rpc.example/${KEY}\"` expands correctly in a test",
      "Unset variables give exit code 2 with the variable name but no URL",
      "Documented in `docs/configuration.md`"
    ]
  },
  {
    "number": 36,
    "module": "cli",
    "effort": "high",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Add meter build to create scenario transactions with stellar-cli",
    "problem": "Today you run `stellar contract invoke ... --build-only` for every scenario by hand and paste the base64 XDR into the scenarios file (see `docs/configuration.md`).",
    "todo": "Add `meter build <spec.json>`. Each spec entry names a contract id, function, arguments and source account. For each entry run `stellar contract invoke ... --build-only` with an arguments array (never a shell string), capture stdout, and write a scenarios file. Verify flags against the installed stellar-cli version.",
    "criteria": [
      "Clear error when `stellar` is not installed",
      "No shell string interpolation anywhere",
      "Tests use a fake `stellar` executable placed on `PATH`",
      "`docs/module-cli.md` documents the spec format"
    ]
  },
  {
    "number": 37,
    "module": "action",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": true,
    "title": "Add a full workflow example to docs/module-action.md",
    "problem": "`docs/module-action.md` only lists inputs. New users do not know how to wire the action into a workflow with a baseline report.",
    "todo": "Add a complete example workflow: check out the repo, build scenarios, run the action, and compare against a baseline report committed to the repo.",
    "criteria": [
      "Example is valid YAML (paste it into a workflow and confirm it parses)",
      "`npm run check:docs` passes"
    ]
  },
  {
    "number": 38,
    "module": "action",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Upload meter-report.json as a workflow artifact",
    "problem": "`packages/action/action.yml` writes `meter-report.json` but never uploads it, so the report disappears when the job ends.",
    "todo": "Add an `actions/upload-artifact@v4` step named `meter-report`, running even when earlier steps fail (`if: always()`).",
    "criteria": [
      "Step added and runs on failure",
      "`packages/action/test/action.test.js` asserts the step exists"
    ]
  },
  {
    "number": 39,
    "module": "action",
    "effort": "trivial",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Forward a metrics input to meter diff",
    "problem": "The diff step in `packages/action/action.yml` always uses the default metrics, even though `meter diff` has `--metrics`.",
    "todo": "Add a `metrics` input (default `cpuInsns,minResourceFee`) and pass it as `--metrics`.",
    "criteria": [
      "Input declared and used",
      "`packages/action/test/action.test.js` asserts both",
      "Documented in `docs/module-action.md`"
    ]
  },
  {
    "number": 40,
    "module": "action",
    "effort": "high",
    "type": "enhancement",
    "goodFirstIssue": false,
    "title": "Post the diff as a pull request comment",
    "problem": "The diff only appears in the step summary, which many reviewers never open.",
    "todo": "Add a `comment` input (boolean) and a script `packages/action/src/comment.js` that creates or updates a single pull request comment, identified by a hidden `<!-- soroban-meter -->` marker, using the GitHub REST API through `fetch` and `GITHUB_TOKEN`. No dependencies. Skip cleanly when the token has no write access (for example on fork PRs).",
    "criteria": [
      "Updates the existing comment instead of adding a new one each run",
      "Unit tests with a mocked `fetch` cover create, update and skip paths",
      "Required `permissions` are documented in `docs/module-action.md`"
    ]
  }
]
SM_EOF_31

cat > 'package.json' <<'SM_EOF_32'
{
  "name": "soroban-meter",
  "version": "0.1.0",
  "private": true,
  "description": "Measure and gate Soroban contract resource usage (CPU, memory, ledger I/O, fees) in CI.",
  "license": "MIT",
  "type": "module",
  "workspaces": [
    "packages/*"
  ],
  "engines": {
    "node": ">=22"
  },
  "scripts": {
    "lint": "node scripts/lint.mjs",
    "test": "node --test",
    "check:docs": "node scripts/check-docs.mjs",
    "demo": "node packages/cli/bin/meter.js show fixtures/sample-report.json && node packages/cli/bin/meter.js diff fixtures/sample-report.json fixtures/sample-report-head.json --max-increase 5% || true",
    "issues:md": "node scripts/gen-issues-md.mjs"
  }
}
SM_EOF_32

mkdir -p 'packages/action'
cat > 'packages/action/action.yml' <<'SM_EOF_33'
name: soroban-meter
description: Measure Soroban contract resource usage with simulateTransaction and fail on regressions.
author: soroban-meter contributors
inputs:
  scenarios:
    description: Path to the scenarios JSON file.
    required: true
  baseline:
    description: Path to a baseline report JSON. When set, the action diffs against it and fails on regressions.
    required: false
    default: ''
  max-increase:
    description: Largest allowed increase per metric, for example 5%.
    required: false
    default: 5%
  rpc-url:
    description: Soroban RPC URL. Required for mainnet; testnet has a built-in default.
    required: false
    default: ''
runs:
  using: composite
  steps:
    - uses: actions/setup-node@v4
      with:
        node-version: '22'
    - name: Measure
      shell: bash
      env:
        SCENARIOS: ${{ inputs.scenarios }}
        RPC_URL: ${{ inputs.rpc-url }}
        METER: ${{ github.action_path }}/../cli/bin/meter.js
      run: |
        args=()
        if [ -n "$RPC_URL" ]; then args+=(--rpc-url "$RPC_URL"); fi
        node "$METER" run "$SCENARIOS" --out meter-report.json "${args[@]}"
    - name: Compare with baseline
      if: ${{ inputs.baseline != '' }}
      shell: bash
      env:
        BASELINE: ${{ inputs.baseline }}
        MAX_INCREASE: ${{ inputs.max-increase }}
        METER: ${{ github.action_path }}/../cli/bin/meter.js
      run: |
        node "$METER" diff "$BASELINE" meter-report.json --max-increase "$MAX_INCREASE" --markdown | tee -a "$GITHUB_STEP_SUMMARY"
SM_EOF_33

mkdir -p 'packages/action'
cat > 'packages/action/package.json' <<'SM_EOF_34'
{
  "name": "@soroban-meter/action",
  "version": "0.1.0",
  "private": true,
  "description": "Composite GitHub Action that runs meter in CI and writes a diff summary.",
  "license": "MIT",
  "type": "module"
}
SM_EOF_34

mkdir -p 'packages/action/test'
cat > 'packages/action/test/action.test.js' <<'SM_EOF_35'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const yml = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../action.yml'), 'utf8');

test('action.yml is a composite action', () => {
  assert.match(yml, /^name: soroban-meter$/m);
  assert.match(yml, /using: composite/);
});

test('action.yml declares the documented inputs', () => {
  for (const input of ['scenarios', 'baseline', 'max-increase', 'rpc-url']) {
    assert.match(yml, new RegExp(`^  ${input}:$`, 'm'), `missing input ${input}`);
  }
});

test('action.yml calls the CLI relative to the action path', () => {
  assert.match(yml, /github\.action_path \}\}\/\.\.\/cli\/bin\/meter\.js/);
});
SM_EOF_35

mkdir -p 'packages/cli/bin'
cat > 'packages/cli/bin/meter.js' <<'SM_EOF_36'
#!/usr/bin/env node
import { main } from '../src/main.js';

process.exitCode = await main(process.argv.slice(2));
SM_EOF_36

mkdir -p 'packages/cli'
cat > 'packages/cli/package.json' <<'SM_EOF_37'
{
  "name": "@soroban-meter/cli",
  "version": "0.1.0",
  "description": "meter: measure Soroban contract resource usage and fail CI on regressions.",
  "license": "MIT",
  "type": "module",
  "bin": {
    "meter": "./bin/meter.js"
  },
  "files": [
    "bin",
    "src"
  ],
  "dependencies": {
    "@soroban-meter/core": "*",
    "@soroban-meter/report": "*",
    "@soroban-meter/rpc": "*"
  },
  "engines": {
    "node": ">=22"
  }
}
SM_EOF_37

mkdir -p 'packages/cli/src/commands'
cat > 'packages/cli/src/commands/diff.js' <<'SM_EOF_38'
import { parseArgs } from 'node:util';
import { resolve } from 'node:path';
import { METRICS, diffReports, parseThreshold, validateReport } from '@soroban-meter/core';
import { formatNumber, formatPct, renderDiffMarkdown, renderTable } from '@soroban-meter/report';
import { UsageError } from '../errors.js';
import { readJson } from '../io.js';

function loadReport(io, file) {
  const path = resolve(io.cwd, file);
  try {
    return validateReport(readJson(path));
  } catch (error) {
    if (error instanceof UsageError) throw error;
    throw new UsageError(`${path}: ${error.message}`);
  }
}

function renderDiffText(diff) {
  const lines = [];
  if (diff.rows.length > 0) {
    lines.push(
      renderTable(
        ['scenario', 'metric', 'base', 'head', 'change', 'status'],
        diff.rows.map((r) => [r.name, r.metric, formatNumber(r.base), formatNumber(r.head), formatPct(r.pct), r.status]),
      ),
    );
  }
  for (const f of diff.failed) lines.push(`FAILED  ${f.name}: ${f.error}`);
  if (diff.added.length > 0) lines.push(`added: ${diff.added.join(', ')}`);
  if (diff.removed.length > 0) lines.push(`removed: ${diff.removed.join(', ')}`);
  lines.push(
    diff.passed
      ? `OK: no regressions above +${diff.maxIncreasePct}%`
      : `REGRESSION: ${diff.regressions.length} metric(s) above +${diff.maxIncreasePct}%, ${diff.failed.length} failed scenario(s)`,
  );
  return `${lines.join('\n')}\n`;
}

export async function diffCommand(args, io) {
  let parsed;
  try {
    parsed = parseArgs({
      args,
      allowPositionals: true,
      options: {
        'max-increase': { type: 'string', default: '5%' },
        metrics: { type: 'string', default: 'cpuInsns,minResourceFee' },
        markdown: { type: 'boolean' },
      },
    });
  } catch (error) {
    throw new UsageError(error.message);
  }
  const { values, positionals } = parsed;
  if (positionals.length !== 2) throw new UsageError('usage: meter diff <base.json> <head.json> [options]');

  let maxIncreasePct;
  try {
    maxIncreasePct = parseThreshold(values['max-increase']);
  } catch (error) {
    throw new UsageError(error.message);
  }
  const metrics = values.metrics.split(',').map((m) => m.trim()).filter(Boolean);
  const unknown = metrics.filter((m) => !METRICS.includes(m));
  if (metrics.length === 0 || unknown.length > 0) {
    throw new UsageError(`--metrics must be a comma-separated list of: ${METRICS.join(', ')}`);
  }

  const diff = diffReports(loadReport(io, positionals[0]), loadReport(io, positionals[1]), { maxIncreasePct, metrics });
  io.stdout.write(values.markdown ? renderDiffMarkdown(diff) : renderDiffText(diff));
  return diff.passed ? 0 : 1;
}
SM_EOF_38

mkdir -p 'packages/cli/src/commands'
cat > 'packages/cli/src/commands/run.js' <<'SM_EOF_39'
import { parseArgs } from 'node:util';
import { writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { createReport, parseSimulation } from '@soroban-meter/core';
import { resolveRpcUrl, simulateTransaction } from '@soroban-meter/rpc';
import { renderReportTable } from '@soroban-meter/report';
import { UsageError } from '../errors.js';
import { loadScenarios } from '../config.js';

function parseLeeway(text) {
  const value = Number(text);
  if (!Number.isInteger(value) || value < 0) throw new UsageError(`--leeway must be a non-negative integer, got "${text}"`);
  return value;
}

export async function runCommand(args, io) {
  let parsed;
  try {
    parsed = parseArgs({
      args,
      allowPositionals: true,
      options: {
        out: { type: 'string' },
        'rpc-url': { type: 'string' },
        network: { type: 'string' },
        leeway: { type: 'string' },
        json: { type: 'boolean' },
      },
    });
  } catch (error) {
    throw new UsageError(error.message);
  }
  const { values, positionals } = parsed;
  if (positionals.length !== 1) throw new UsageError('usage: meter run <scenarios.json> [options]');

  const config = loadScenarios(resolve(io.cwd, positionals[0]));
  const network = values.network ?? config.network ?? 'testnet';
  let rpcUrl;
  try {
    rpcUrl = resolveRpcUrl({ network, rpcUrl: values['rpc-url'] ?? config.rpcUrl });
  } catch (error) {
    throw new UsageError(error.message);
  }
  const instructionLeeway = values.leeway === undefined ? config.instructionLeeway : parseLeeway(values.leeway);

  const results = [];
  for (const scenario of config.scenarios) {
    try {
      const simulation = await simulateTransaction({
        rpcUrl,
        transaction: scenario.transaction,
        instructionLeeway,
        fetchImpl: io.fetchImpl,
        retryDelayMs: io.retryDelayMs,
      });
      results.push({ name: scenario.name, ...parseSimulation(simulation) });
    } catch (error) {
      results.push({ name: scenario.name, ...parseSimulation({ error: error.message }) });
    }
  }

  const report = createReport({ network, rpcUrl, scenarios: results });
  const outPath = resolve(io.cwd, values.out ?? 'meter-report.json');
  writeFileSync(outPath, `${JSON.stringify(report, null, 2)}\n`);

  io.stdout.write(values.json ? `${JSON.stringify(report, null, 2)}\n` : `${renderReportTable(report)}\n`);
  io.stderr.write(`report written to ${outPath}\n`);
  return results.every((result) => result.ok) ? 0 : 1;
}
SM_EOF_39

mkdir -p 'packages/cli/src/commands'
cat > 'packages/cli/src/commands/show.js' <<'SM_EOF_40'
import { parseArgs } from 'node:util';
import { resolve } from 'node:path';
import { validateReport } from '@soroban-meter/core';
import { renderReportMarkdown, renderReportTable } from '@soroban-meter/report';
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
  io.stdout.write(parsed.values.markdown ? renderReportMarkdown(report) : `${renderReportTable(report)}\n`);
  return 0;
}
SM_EOF_40

mkdir -p 'packages/cli/src'
cat > 'packages/cli/src/config.js' <<'SM_EOF_41'
import { UsageError } from './errors.js';
import { readJson } from './io.js';

/**
 * Load and validate a scenarios file:
 * { "network"?, "rpcUrl"?, "instructionLeeway"?, "scenarios": [{ "name", "transaction" }] }
 */
export function loadScenarios(path) {
  const config = readJson(path);
  if (config === null || typeof config !== 'object' || !Array.isArray(config.scenarios) || config.scenarios.length === 0) {
    throw new UsageError(`${path}: "scenarios" must be a non-empty array`);
  }
  const seen = new Set();
  config.scenarios.forEach((scenario, index) => {
    if (typeof scenario?.name !== 'string' || scenario.name === '') {
      throw new UsageError(`${path}: scenarios[${index}] needs a "name"`);
    }
    if (typeof scenario.transaction !== 'string' || scenario.transaction === '') {
      throw new UsageError(`${path}: scenario "${scenario.name}" needs a base64 "transaction"`);
    }
    if (seen.has(scenario.name)) {
      throw new UsageError(`${path}: duplicate scenario name "${scenario.name}"`);
    }
    seen.add(scenario.name);
  });
  return config;
}
SM_EOF_41

mkdir -p 'packages/cli/src'
cat > 'packages/cli/src/errors.js' <<'SM_EOF_42'
/** Thrown for bad arguments or bad input files. The CLI exits with code 2. */
export class UsageError extends Error {
  constructor(message) {
    super(message);
    this.name = 'UsageError';
  }
}
SM_EOF_42

mkdir -p 'packages/cli/src'
cat > 'packages/cli/src/io.js' <<'SM_EOF_43'
import { readFileSync } from 'node:fs';
import { UsageError } from './errors.js';

/** Read and parse a JSON file, turning failures into a UsageError that names the file. */
export function readJson(path) {
  let text;
  try {
    text = readFileSync(path, 'utf8');
  } catch (error) {
    throw new UsageError(`cannot read ${path}: ${error.message}`);
  }
  try {
    return JSON.parse(text);
  } catch (error) {
    throw new UsageError(`${path} is not valid JSON: ${error.message}`);
  }
}
SM_EOF_43

mkdir -p 'packages/cli/src'
cat > 'packages/cli/src/main.js' <<'SM_EOF_44'
import { readFileSync } from 'node:fs';
import { UsageError } from './errors.js';
import { runCommand } from './commands/run.js';
import { showCommand } from './commands/show.js';
import { diffCommand } from './commands/diff.js';

export const HELP = `meter — measure Soroban contract resource usage and fail CI on regressions

Usage:
  meter run <scenarios.json> [--out report.json] [--network testnet] [--rpc-url URL] [--leeway N] [--json]
  meter show <report.json> [--markdown]
  meter diff <base.json> <head.json> [--max-increase 5%] [--metrics cpuInsns,minResourceFee] [--markdown]
  meter --help | --version

Exit codes: 0 success, 1 failed scenario or regression, 2 usage or input error, 3 unexpected error.
`;

const COMMANDS = { run: runCommand, show: showCommand, diff: diffCommand };

function readVersion() {
  const url = new URL('../package.json', import.meta.url);
  return JSON.parse(readFileSync(url, 'utf8')).version;
}

/**
 * Run the CLI and return its exit code. Nothing here calls process.exit, so it can be tested in-process.
 *
 * @param {string[]} argv arguments after the program name
 * @param {{ stdout?: { write(s: string): unknown }, stderr?: { write(s: string): unknown }, fetchImpl?: typeof fetch, cwd?: string, retryDelayMs?: number }} [io]
 */
export async function main(argv, io = {}) {
  const context = {
    stdout: io.stdout ?? process.stdout,
    stderr: io.stderr ?? process.stderr,
    fetchImpl: io.fetchImpl ?? globalThis.fetch,
    cwd: io.cwd ?? process.cwd(),
    retryDelayMs: io.retryDelayMs,
  };
  const [command, ...rest] = argv;
  try {
    if (command === undefined || command === '--help' || command === '-h' || command === 'help') {
      context.stdout.write(HELP);
      return command === undefined ? 2 : 0;
    }
    if (command === '--version' || command === '-v') {
      context.stdout.write(`${readVersion()}\n`);
      return 0;
    }
    const handler = COMMANDS[command];
    if (!handler) throw new UsageError(`unknown command "${command}" (try: meter --help)`);
    return await handler(rest, context);
  } catch (error) {
    context.stderr.write(`meter: ${error.message}\n`);
    return error instanceof UsageError ? 2 : 3;
  }
}
SM_EOF_44

mkdir -p 'packages/cli/test'
cat > 'packages/cli/test/cli.test.js' <<'SM_EOF_45'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { main } from '../src/main.js';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../../..');

function sink() {
  let text = '';
  return { write: (s) => { text += s; }, get text() { return text; } };
}

async function run(argv, extra = {}) {
  const stdout = sink();
  const stderr = sink();
  const code = await main(argv, { stdout, stderr, cwd: root, retryDelayMs: 1, ...extra });
  return { code, out: stdout.text, err: stderr.text };
}

function transactionData(instructions, readBytes, writeBytes) {
  const buf = Buffer.alloc(32);
  buf.writeUInt32BE(instructions, 12);
  buf.writeUInt32BE(readBytes, 16);
  buf.writeUInt32BE(writeBytes, 20);
  return buf.toString('base64');
}

const okFetch = async () => ({
  status: 200,
  ok: true,
  json: async () => ({
    result: { transactionData: transactionData(2000, 40, 8), minResourceFee: '1234', latestLedger: 7 },
  }),
});

test('show prints the sample report', async () => {
  const { code, out } = await run(['show', 'fixtures/sample-report.json']);
  assert.equal(code, 0);
  assert.match(out, /token\.transfer/);
  assert.match(out, /1,635,562/);
});

test('show --markdown prints a Markdown table', async () => {
  const { code, out } = await run(['show', 'fixtures/sample-report.json', '--markdown']);
  assert.equal(code, 0);
  assert.match(out, /^## soroban-meter report/);
});

test('diff exits 1 when a metric regresses past the threshold', async () => {
  const { code, out } = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json']);
  assert.equal(code, 1);
  assert.match(out, /REGRESSION/);
  assert.match(out, /token\.transfer/);
});

test('diff exits 0 when the threshold is loose enough', async () => {
  const { code, out } = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--max-increase', '50%']);
  assert.equal(code, 0);
  assert.match(out, /OK: no regressions/);
});

test('diff --markdown renders Markdown', async () => {
  const { out } = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--markdown']);
  assert.match(out, /^## soroban-meter: regressions found/);
});

test('diff rejects unknown metrics and bad thresholds with exit code 2', async () => {
  const bad = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--metrics', 'bogus']);
  assert.equal(bad.code, 2);
  const badPct = await run(['diff', 'fixtures/sample-report.json', 'fixtures/sample-report-head.json', '--max-increase', 'x']);
  assert.equal(badPct.code, 2);
});

test('run simulates every scenario and writes a report', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(
    join(dir, 'scenarios.json'),
    JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }, { name: 'b', transaction: 'BBBB' }] }),
  );
  const { code, out } = await run(['run', 'scenarios.json', '--out', 'report.json', '--rpc-url', 'http://rpc.test'], {
    cwd: dir,
    fetchImpl: okFetch,
  });
  assert.equal(code, 0);
  assert.match(out, /2,000/);
  const report = JSON.parse(readFileSync(join(dir, 'report.json'), 'utf8'));
  assert.equal(report.version, 1);
  assert.deepEqual(report.scenarios.map((s) => s.name), ['a', 'b']);
  assert.equal(report.scenarios[0].cpuInsns, 2000);
  assert.equal(report.scenarios[0].minResourceFee, 1234);
});

test('run exits 1 and records the error when a scenario fails', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  const failing = async () => ({
    status: 200,
    ok: true,
    json: async () => ({ result: { error: 'HostError: Error(Contract, #3)' } }),
  });
  const { code, out } = await run(['run', 's.json', '--rpc-url', 'http://rpc.test'], { cwd: dir, fetchImpl: failing });
  assert.equal(code, 1);
  assert.match(out, /failed: HostError/);
});

test('run records a network failure as a failed scenario', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  const down = async () => { throw new Error('connect ECONNREFUSED'); };
  const { code, out } = await run(['run', 's.json', '--rpc-url', 'http://rpc.test'], { cwd: dir, fetchImpl: down });
  assert.equal(code, 1);
  assert.match(out, /network error/);
});

test('run validates the scenarios file', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ scenarios: [] }));
  const { code, err } = await run(['run', 's.json'], { cwd: dir });
  assert.equal(code, 2);
  assert.match(err, /non-empty array/);
});

test('mainnet without an RPC URL is a usage error', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'meter-'));
  writeFileSync(join(dir, 's.json'), JSON.stringify({ network: 'mainnet', scenarios: [{ name: 'a', transaction: 'AAAA' }] }));
  const { code, err } = await run(['run', 's.json'], { cwd: dir });
  assert.equal(code, 2);
  assert.match(err, /no public RPC preset/);
});

test('--version, --help and unknown commands', async () => {
  const version = await run(['--version']);
  assert.equal(version.code, 0);
  assert.match(version.out, /^\d+\.\d+\.\d+\n$/);
  const help = await run(['--help']);
  assert.equal(help.code, 0);
  assert.match(help.out, /meter run/);
  const none = await run([]);
  assert.equal(none.code, 2);
  const unknown = await run(['frobnicate']);
  assert.equal(unknown.code, 2);
  assert.match(unknown.err, /unknown command/);
});

test('a missing report file is a usage error that names the file', async () => {
  const { code, err } = await run(['show', 'nope.json']);
  assert.equal(code, 2);
  assert.match(err, /nope\.json/);
});
SM_EOF_45

mkdir -p 'packages/core'
cat > 'packages/core/package.json' <<'SM_EOF_46'
{
  "name": "@soroban-meter/core",
  "version": "0.1.0",
  "description": "Parse Soroban simulateTransaction results into resource measurements and diff reports.",
  "license": "MIT",
  "type": "module",
  "main": "./src/index.js",
  "exports": {
    ".": "./src/index.js"
  },
  "files": [
    "src"
  ],
  "engines": {
    "node": ">=22"
  }
}
SM_EOF_46

mkdir -p 'packages/core/src'
cat > 'packages/core/src/diff.js' <<'SM_EOF_47'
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
SM_EOF_47

mkdir -p 'packages/core/src'
cat > 'packages/core/src/index.js' <<'SM_EOF_48'
export { base64ToBytes, decodeResourceTail } from './xdr.js';
export { parseSimulation } from './parse.js';
export { METRICS, createReport, validateReport } from './report.js';
export { diffReports, parseThreshold } from './diff.js';
SM_EOF_48

mkdir -p 'packages/core/src'
cat > 'packages/core/src/parse.js' <<'SM_EOF_49'
import { decodeResourceTail } from './xdr.js';

function toNumberOrNull(value) {
  if (value === undefined || value === null || value === '') return null;
  const n = Number(value);
  return Number.isFinite(n) ? n : null;
}

const NO_METRICS = {
  cpuInsns: null,
  memBytes: null,
  readBytes: null,
  writeBytes: null,
  minResourceFee: null,
};

/**
 * Turn the `result` object of a simulateTransaction response into a flat measurement.
 *
 * CPU instructions and read/write bytes come from `transactionData`. `cost` is not in the
 * documented response schema, so it is only used for memory and as a CPU fallback.
 *
 * @param {object} result the JSON-RPC `result` field
 */
export function parseSimulation(result) {
  if (result === null || typeof result !== 'object') {
    throw new TypeError('simulation result must be an object');
  }
  const latestLedger = toNumberOrNull(result.latestLedger);

  if (typeof result.error === 'string' && result.error !== '') {
    return { ok: false, error: result.error, ...NO_METRICS, latestLedger };
  }

  let tail = null;
  if (typeof result.transactionData === 'string' && result.transactionData !== '') {
    try {
      tail = decodeResourceTail(result.transactionData);
    } catch {
      tail = null;
    }
  }

  const cost = result.cost !== null && typeof result.cost === 'object' ? result.cost : {};
  const cpuInsns = tail ? tail.instructions : toNumberOrNull(cost.cpuInsns);
  if (cpuInsns === null) {
    return {
      ok: false,
      error: 'simulation result contained no resource data',
      ...NO_METRICS,
      latestLedger,
    };
  }

  return {
    ok: true,
    error: null,
    cpuInsns,
    memBytes: toNumberOrNull(cost.memBytes),
    readBytes: tail ? tail.readBytes : null,
    writeBytes: tail ? tail.writeBytes : null,
    minResourceFee: toNumberOrNull(result.minResourceFee),
    latestLedger,
  };
}
SM_EOF_49

mkdir -p 'packages/core/src'
cat > 'packages/core/src/report.js' <<'SM_EOF_50'
export const METRICS = ['cpuInsns', 'memBytes', 'readBytes', 'writeBytes', 'minResourceFee'];

/**
 * @param {{ network?: string|null, rpcUrl?: string|null, scenarios: object[], generatedAt?: Date }} input
 */
export function createReport({ network = null, rpcUrl = null, scenarios, generatedAt = new Date() }) {
  if (!Array.isArray(scenarios)) throw new TypeError('scenarios must be an array');
  return {
    version: 1,
    tool: 'soroban-meter',
    network,
    rpcUrl,
    generatedAt: generatedAt.toISOString(),
    scenarios,
  };
}

/**
 * Throws if `report` is not a version 1 soroban-meter report. Returns it unchanged.
 * @param {unknown} report
 */
export function validateReport(report) {
  if (report === null || typeof report !== 'object') {
    throw new TypeError('report must be an object');
  }
  if (report.version !== 1) {
    throw new RangeError(`unsupported report version: ${report.version}`);
  }
  if (!Array.isArray(report.scenarios)) {
    throw new TypeError('report.scenarios must be an array');
  }
  const seen = new Set();
  for (const scenario of report.scenarios) {
    if (typeof scenario?.name !== 'string' || scenario.name === '') {
      throw new TypeError('every scenario needs a name');
    }
    if (seen.has(scenario.name)) {
      throw new RangeError(`duplicate scenario name: ${scenario.name}`);
    }
    seen.add(scenario.name);
  }
  return report;
}
SM_EOF_50

mkdir -p 'packages/core/src'
cat > 'packages/core/src/xdr.js' <<'SM_EOF_51'
// Minimal reader for the base64 SorobanTransactionData that simulateTransaction returns.
//
// SorobanTransactionData is: ext, resources { footprint, instructions, diskReadBytes,
// writeBytes }, resourceFee. Everything after the footprint is fixed width, so the last
// 20 bytes are always: instructions (u32), read bytes (u32), write bytes (u32),
// resourceFee (i64) — regardless of the ext variant or how large the footprint is.
// Counting footprint entries needs a full XDR walk and is not implemented here.

const TAIL_BYTES = 20;
// ext (4) + readOnly length (4) + readWrite length (4) + the fixed-width tail.
const MIN_BYTES = 12 + TAIL_BYTES;

/**
 * @param {string} b64
 * @returns {Uint8Array}
 */
export function base64ToBytes(b64) {
  if (typeof b64 !== 'string' || b64.length === 0) {
    throw new TypeError('expected a non-empty base64 string');
  }
  return Uint8Array.from(Buffer.from(b64, 'base64'));
}

/**
 * @param {string} transactionDataB64 base64 SorobanTransactionData
 * @returns {{ instructions: number, readBytes: number, writeBytes: number, resourceFee: bigint }}
 */
export function decodeResourceTail(transactionDataB64) {
  const bytes = base64ToBytes(transactionDataB64);
  if (bytes.length < MIN_BYTES) {
    throw new RangeError(
      `SorobanTransactionData is too short: ${bytes.length} bytes, need at least ${MIN_BYTES}`,
    );
  }
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const start = bytes.length - TAIL_BYTES;
  return {
    instructions: view.getUint32(start),
    readBytes: view.getUint32(start + 4),
    writeBytes: view.getUint32(start + 8),
    resourceFee: view.getBigInt64(start + 12),
  };
}
SM_EOF_51

mkdir -p 'packages/core/test'
cat > 'packages/core/test/diff.test.js' <<'SM_EOF_52'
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
SM_EOF_52

mkdir -p 'packages/core/test'
cat > 'packages/core/test/helpers.js' <<'SM_EOF_53'
// Builds a base64 SorobanTransactionData with an empty footprint, following the XDR layout:
// ext (0), readOnly length (0), readWrite length (0), instructions, readBytes, writeBytes, resourceFee.
export function makeTransactionData({ instructions, readBytes, writeBytes, resourceFee = 0n, prefix = [] }) {
  const buf = Buffer.alloc(prefix.length * 4 + 12 + 20);
  let o = 0;
  for (const word of prefix) {
    buf.writeUInt32BE(word, o);
    o += 4;
  }
  buf.writeUInt32BE(0, o); // ext (or placeholder when a prefix is given)
  buf.writeUInt32BE(0, o + 4); // readOnly length
  buf.writeUInt32BE(0, o + 8); // readWrite length
  buf.writeUInt32BE(instructions, o + 12);
  buf.writeUInt32BE(readBytes, o + 16);
  buf.writeUInt32BE(writeBytes, o + 20);
  buf.writeBigInt64BE(resourceFee, o + 24);
  return buf.toString('base64');
}

export function scenario(name, overrides = {}) {
  return {
    name,
    ok: true,
    error: null,
    cpuInsns: 1000,
    memBytes: 2000,
    readBytes: 100,
    writeBytes: 50,
    minResourceFee: 90000,
    latestLedger: 1,
    ...overrides,
  };
}
SM_EOF_53

mkdir -p 'packages/core/test'
cat > 'packages/core/test/parse.test.js' <<'SM_EOF_54'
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
SM_EOF_54

mkdir -p 'packages/core/test'
cat > 'packages/core/test/xdr.test.js' <<'SM_EOF_55'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { base64ToBytes, decodeResourceTail } from '../src/index.js';
import { makeTransactionData } from './helpers.js';

test('decodeResourceTail reads the fixed-width tail', () => {
  const b64 = makeTransactionData({
    instructions: 1635562,
    readBytes: 1200,
    writeBytes: 300,
    resourceFee: 90353n,
  });
  assert.deepEqual(decodeResourceTail(b64), {
    instructions: 1635562,
    readBytes: 1200,
    writeBytes: 300,
    resourceFee: 90353n,
  });
});

test('decodeResourceTail ignores bytes before the tail (larger footprint or ext)', () => {
  const b64 = makeTransactionData({
    instructions: 7,
    readBytes: 8,
    writeBytes: 9,
    resourceFee: 10n,
    prefix: [1, 2, 3, 4, 5],
  });
  const tail = decodeResourceTail(b64);
  assert.equal(tail.instructions, 7);
  assert.equal(tail.readBytes, 8);
  assert.equal(tail.writeBytes, 9);
  assert.equal(tail.resourceFee, 10n);
});

test('decodeResourceTail rejects data that is too short', () => {
  assert.throws(() => decodeResourceTail(Buffer.alloc(10).toString('base64')), RangeError);
});

test('base64ToBytes rejects empty or non-string input', () => {
  assert.throws(() => base64ToBytes(''), TypeError);
  assert.throws(() => base64ToBytes(undefined), TypeError);
});
SM_EOF_55

mkdir -p 'packages/report'
cat > 'packages/report/package.json' <<'SM_EOF_56'
{
  "name": "@soroban-meter/report",
  "version": "0.1.0",
  "description": "Render soroban-meter reports and diffs as plain-text tables and Markdown.",
  "license": "MIT",
  "type": "module",
  "main": "./src/index.js",
  "exports": {
    ".": "./src/index.js"
  },
  "files": [
    "src"
  ],
  "engines": {
    "node": ">=22"
  }
}
SM_EOF_56

mkdir -p 'packages/report/src'
cat > 'packages/report/src/format.js' <<'SM_EOF_57'
/** @param {number|null|undefined} value */
export function formatNumber(value) {
  if (value === null || value === undefined) return '-';
  return value.toLocaleString('en-US');
}

/** @param {number|null|undefined} pct percent change, null when it cannot be computed */
export function formatPct(pct) {
  if (pct === null || pct === undefined) return 'n/a';
  const sign = pct > 0 ? '+' : '';
  return `${sign}${pct.toFixed(1)}%`;
}
SM_EOF_57

mkdir -p 'packages/report/src'
cat > 'packages/report/src/index.js' <<'SM_EOF_58'
export { formatNumber, formatPct } from './format.js';
export { renderTable, renderReportTable } from './table.js';
export { renderDiffMarkdown, renderReportMarkdown } from './markdown.js';
SM_EOF_58

mkdir -p 'packages/report/src'
cat > 'packages/report/src/markdown.js' <<'SM_EOF_59'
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
SM_EOF_59

mkdir -p 'packages/report/src'
cat > 'packages/report/src/table.js' <<'SM_EOF_60'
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
SM_EOF_60

mkdir -p 'packages/report/test'
cat > 'packages/report/test/report.test.js' <<'SM_EOF_61'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  formatNumber,
  formatPct,
  renderDiffMarkdown,
  renderReportMarkdown,
  renderReportTable,
  renderTable,
} from '../src/index.js';

const scenario = (name, extra = {}) => ({
  name,
  ok: true,
  error: null,
  cpuInsns: 1234567,
  memBytes: null,
  readBytes: 10,
  writeBytes: 5,
  minResourceFee: 90353,
  ...extra,
});

test('formatNumber groups digits and shows a dash for missing values', () => {
  assert.equal(formatNumber(1234567), '1,234,567');
  assert.equal(formatNumber(null), '-');
  assert.equal(formatNumber(undefined), '-');
});

test('formatPct shows a sign, one decimal and n/a when unknown', () => {
  assert.equal(formatPct(12.34), '+12.3%');
  assert.equal(formatPct(-3.21), '-3.2%');
  assert.equal(formatPct(0), '0.0%');
  assert.equal(formatPct(null), 'n/a');
});

test('renderTable aligns columns', () => {
  const out = renderTable(['name', 'n'], [['a', 1], ['bbb', 22]]).split('\n');
  assert.equal(out[0], 'name   n');
  assert.equal(out[1], '----  --');
  assert.equal(out[2], 'a      1');
  assert.equal(out[3], 'bbb   22');
});

test('renderReportTable lists every scenario and failures', () => {
  const out = renderReportTable({
    scenarios: [scenario('ok.case'), scenario('bad.case', { ok: false, error: 'boom' })],
  });
  assert.match(out, /ok\.case/);
  assert.match(out, /1,234,567/);
  assert.match(out, /failed: boom/);
});

test('renderReportMarkdown emits a Markdown table', () => {
  const out = renderReportMarkdown({ scenarios: [scenario('a')] });
  assert.match(out, /^## soroban-meter report/);
  assert.match(out, /\| a \| 1,234,567 \| - \|/);
});

test('renderDiffMarkdown states the verdict, rows, failures and added/removed scenarios', () => {
  const out = renderDiffMarkdown({
    passed: false,
    maxIncreasePct: 5,
    metrics: ['cpuInsns'],
    rows: [{ name: 'a', metric: 'cpuInsns', base: 100, head: 120, pct: 20, status: 'regression' }],
    failed: [{ name: 'b', error: 'boom' }],
    added: ['c'],
    removed: ['d'],
  });
  assert.match(out, /regressions found/);
  assert.match(out, /\| a \| cpuInsns \| 100 \| 120 \| \+20\.0% \| regression \|/);
  assert.match(out, /- b: boom/);
  assert.match(out, /Added scenarios: c/);
  assert.match(out, /Removed scenarios: d/);
});

test('renderDiffMarkdown says no regressions when the diff passed', () => {
  const out = renderDiffMarkdown({ passed: true, maxIncreasePct: 5, metrics: ['cpuInsns'], rows: [], failed: [], added: [], removed: [] });
  assert.match(out, /no regressions/);
});
SM_EOF_61

mkdir -p 'packages/rpc'
cat > 'packages/rpc/package.json' <<'SM_EOF_62'
{
  "name": "@soroban-meter/rpc",
  "version": "0.1.0",
  "description": "Minimal Soroban RPC client for simulateTransaction, with retries and timeouts.",
  "license": "MIT",
  "type": "module",
  "main": "./src/index.js",
  "exports": {
    ".": "./src/index.js"
  },
  "files": [
    "src"
  ],
  "engines": {
    "node": ">=22"
  }
}
SM_EOF_62

mkdir -p 'packages/rpc/src'
cat > 'packages/rpc/src/client.js' <<'SM_EOF_63'
export class RpcError extends Error {
  /**
   * @param {string} message
   * @param {{ status?: number|null, code?: number|null, retryable?: boolean }} [details]
   */
  constructor(message, { status = null, code = null, retryable = false } = {}) {
    super(message);
    this.name = 'RpcError';
    this.status = status;
    this.code = code;
    this.retryable = retryable;
  }
}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function parseRpcUrl(rpcUrl) {
  let url;
  try {
    url = new URL(rpcUrl);
  } catch {
    throw new TypeError(`invalid RPC URL: ${rpcUrl}`);
  }
  if (url.protocol !== 'http:' && url.protocol !== 'https:') {
    throw new TypeError(`RPC URL must be http(s): ${rpcUrl}`);
  }
  return url;
}

async function attemptOnce({ url, body, timeoutMs, fetchImpl }) {
  let response;
  try {
    response = await fetchImpl(url, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body,
      signal: AbortSignal.timeout(timeoutMs),
    });
  } catch (cause) {
    throw new RpcError(`network error: ${cause.message}`, { retryable: true });
  }
  if (response.status === 429 || response.status >= 500) {
    throw new RpcError(`RPC returned HTTP ${response.status}`, { status: response.status, retryable: true });
  }
  if (!response.ok) {
    throw new RpcError(`RPC returned HTTP ${response.status}`, { status: response.status });
  }
  let payload;
  try {
    payload = await response.json();
  } catch {
    throw new RpcError('RPC returned invalid JSON');
  }
  if (payload.error) {
    throw new RpcError(`RPC error ${payload.error.code}: ${payload.error.message}`, {
      code: payload.error.code ?? null,
    });
  }
  if (!payload.result) throw new RpcError('RPC response had no result');
  return payload.result;
}

/**
 * Call the Soroban RPC simulateTransaction method and return the JSON-RPC `result`.
 * Network errors, timeouts, HTTP 429 and HTTP 5xx are retried with exponential backoff.
 *
 * @param {object} options
 * @param {string} options.rpcUrl
 * @param {string} options.transaction base64 TransactionEnvelope with one invokeHostFunction operation
 * @param {number} [options.instructionLeeway] sent as resourceConfig.instructionLeeway when set
 * @param {number} [options.timeoutMs]
 * @param {number} [options.retries] extra attempts after the first
 * @param {number} [options.retryDelayMs] base delay, doubled after each failed attempt
 * @param {typeof fetch} [options.fetchImpl]
 */
export async function simulateTransaction({
  rpcUrl,
  transaction,
  instructionLeeway,
  timeoutMs = 15000,
  retries = 2,
  retryDelayMs = 500,
  fetchImpl = globalThis.fetch,
}) {
  const url = parseRpcUrl(rpcUrl);
  if (typeof transaction !== 'string' || transaction === '') {
    throw new TypeError('transaction must be a non-empty base64 string');
  }
  const params = { transaction };
  if (instructionLeeway !== undefined) params.resourceConfig = { instructionLeeway };
  const body = JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'simulateTransaction', params });

  for (let attempt = 0; ; attempt += 1) {
    try {
      return await attemptOnce({ url, body, timeoutMs, fetchImpl });
    } catch (error) {
      if (!error.retryable || attempt >= retries) throw error;
      await sleep(retryDelayMs * 2 ** attempt);
    }
  }
}
SM_EOF_63

mkdir -p 'packages/rpc/src'
cat > 'packages/rpc/src/index.js' <<'SM_EOF_64'
export { RpcError, simulateTransaction } from './client.js';
export { NETWORKS, resolveRpcUrl } from './networks.js';
SM_EOF_64

mkdir -p 'packages/rpc/src'
cat > 'packages/rpc/src/networks.js' <<'SM_EOF_65'
// Only networks with a free public RPC endpoint get a preset. Mainnet needs an RPC provider,
// so `rpcUrl` must be given explicitly.
export const NETWORKS = {
  testnet: {
    rpcUrl: 'https://soroban-testnet.stellar.org',
    passphrase: 'Test SDF Network ; September 2015',
  },
  mainnet: {
    rpcUrl: null,
    passphrase: 'Public Global Stellar Network ; September 2015',
  },
};

/**
 * @param {{ network?: string, rpcUrl?: string|null }} options an explicit rpcUrl always wins
 * @returns {string}
 */
export function resolveRpcUrl({ network = 'testnet', rpcUrl = null } = {}) {
  if (rpcUrl) return rpcUrl;
  const preset = NETWORKS[network];
  if (!preset) {
    throw new RangeError(`unknown network "${network}" (known: ${Object.keys(NETWORKS).join(', ')})`);
  }
  if (!preset.rpcUrl) {
    throw new RangeError(`network "${network}" has no public RPC preset; pass an RPC URL explicitly`);
  }
  return preset.rpcUrl;
}
SM_EOF_65

mkdir -p 'packages/rpc/test'
cat > 'packages/rpc/test/client.test.js' <<'SM_EOF_66'
import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { RpcError, resolveRpcUrl, simulateTransaction } from '../src/index.js';

let server;
let rpcUrl;
let handler = (_req, res) => res.end('{}');
const requests = [];

before(async () => {
  server = http.createServer((req, res) => {
    let raw = '';
    req.on('data', (chunk) => (raw += chunk));
    req.on('end', () => {
      requests.push(JSON.parse(raw));
      handler(req, res);
    });
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  rpcUrl = `http://127.0.0.1:${server.address().port}`;
});

after(() => server.close());

const reply = (res, status, payload) => {
  res.writeHead(status, { 'content-type': 'application/json' });
  res.end(JSON.stringify(payload));
};

test('sends a JSON-RPC simulateTransaction request and returns result', async () => {
  requests.length = 0;
  handler = (_req, res) => reply(res, 200, { jsonrpc: '2.0', id: 1, result: { latestLedger: 9 } });
  const result = await simulateTransaction({ rpcUrl, transaction: 'AAAA', retryDelayMs: 1 });
  assert.deepEqual(result, { latestLedger: 9 });
  assert.equal(requests[0].method, 'simulateTransaction');
  assert.deepEqual(requests[0].params, { transaction: 'AAAA' });
});

test('sends resourceConfig.instructionLeeway only when given', async () => {
  requests.length = 0;
  handler = (_req, res) => reply(res, 200, { result: {} });
  await simulateTransaction({ rpcUrl, transaction: 'AAAA', instructionLeeway: 0, retryDelayMs: 1 });
  assert.deepEqual(requests[0].params.resourceConfig, { instructionLeeway: 0 });
});

test('retries HTTP 503 and then succeeds', async () => {
  requests.length = 0;
  let calls = 0;
  handler = (_req, res) => {
    calls += 1;
    if (calls < 3) return reply(res, 503, {});
    return reply(res, 200, { result: { latestLedger: 1 } });
  };
  const result = await simulateTransaction({ rpcUrl, transaction: 'AAAA', retries: 2, retryDelayMs: 1 });
  assert.equal(result.latestLedger, 1);
  assert.equal(calls, 3);
});

test('gives up after the configured number of retries', async () => {
  handler = (_req, res) => reply(res, 500, {});
  await assert.rejects(
    simulateTransaction({ rpcUrl, transaction: 'AAAA', retries: 1, retryDelayMs: 1 }),
    (err) => err instanceof RpcError && err.status === 500 && err.retryable,
  );
});

test('does not retry a JSON-RPC error', async () => {
  requests.length = 0;
  handler = (_req, res) => reply(res, 200, { error: { code: -32602, message: 'invalid params' } });
  await assert.rejects(
    simulateTransaction({ rpcUrl, transaction: 'AAAA', retries: 3, retryDelayMs: 1 }),
    (err) => err instanceof RpcError && err.code === -32602 && !err.retryable,
  );
  assert.equal(requests.length, 1);
});

test('does not retry HTTP 400', async () => {
  requests.length = 0;
  handler = (_req, res) => reply(res, 400, {});
  await assert.rejects(simulateTransaction({ rpcUrl, transaction: 'AAAA', retries: 3, retryDelayMs: 1 }), RpcError);
  assert.equal(requests.length, 1);
});

test('validates the URL and transaction before sending', async () => {
  await assert.rejects(simulateTransaction({ rpcUrl: 'not a url', transaction: 'AAAA' }), TypeError);
  await assert.rejects(simulateTransaction({ rpcUrl: 'ftp://x.test', transaction: 'AAAA' }), TypeError);
  await assert.rejects(simulateTransaction({ rpcUrl, transaction: '' }), TypeError);
});

test('resolveRpcUrl prefers an explicit URL and requires one for mainnet', () => {
  assert.equal(resolveRpcUrl({ network: 'testnet' }), 'https://soroban-testnet.stellar.org');
  assert.equal(resolveRpcUrl({ network: 'mainnet', rpcUrl: 'https://rpc.example' }), 'https://rpc.example');
  assert.throws(() => resolveRpcUrl({ network: 'mainnet' }), RangeError);
  assert.throws(() => resolveRpcUrl({ network: 'nope' }), RangeError);
});
SM_EOF_66

mkdir -p 'scripts'
cat > 'scripts/check-docs.mjs' <<'SM_EOF_67'
// Docs check: every package has docs/module-<name>.md and relative Markdown links resolve.
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';

const problems = [];

for (const name of readdirSync('packages')) {
  if (!statSync(join('packages', name)).isDirectory()) continue;
  if (!existsSync(join('docs', `module-${name}.md`))) problems.push(`missing docs/module-${name}.md`);
}

const markdownFiles = ['README.md', 'CONTRIBUTING.md', 'ISSUES.md', ...readdirSync('docs').map((f) => join('docs', f))].filter(
  (f) => f.endsWith('.md') && existsSync(f),
);

for (const file of markdownFiles) {
  const text = readFileSync(file, 'utf8');
  for (const match of text.matchAll(/\]\(([^)\s]+)\)/g)) {
    const target = match[1].split('#')[0];
    if (target === '' || /^[a-z]+:/i.test(target)) continue;
    if (!existsSync(resolve(dirname(file), target))) problems.push(`${file}: broken link ${match[1]}`);
  }
}

if (problems.length > 0) {
  console.error(problems.join('\n'));
  process.exit(1);
}
console.log(`docs ok (${markdownFiles.length} files checked)`);
SM_EOF_67

mkdir -p 'scripts'
cat > 'scripts/file-issues.mjs' <<'SM_EOF_68'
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
SM_EOF_68

mkdir -p 'scripts'
cat > 'scripts/gen-issues-md.mjs' <<'SM_EOF_69'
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
SM_EOF_69

mkdir -p 'scripts'
cat > 'scripts/lint.mjs' <<'SM_EOF_70'
// Dependency-free lint: syntax-check every .js and .mjs file with `node --check`.
import { readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';

const SKIP = new Set(['node_modules', '.git']);

function* walk(dir) {
  for (const name of readdirSync(dir)) {
    if (SKIP.has(name)) continue;
    const path = join(dir, name);
    if (statSync(path).isDirectory()) yield* walk(path);
    else if (path.endsWith('.js') || path.endsWith('.mjs')) yield path;
  }
}

let failures = 0;
let checked = 0;
for (const file of walk('.')) {
  checked += 1;
  const result = spawnSync(process.execPath, ['--check', file], { encoding: 'utf8' });
  if (result.status !== 0) {
    failures += 1;
    console.error(`${file}\n${result.stderr}`);
  }
}
console.log(`checked ${checked} files, ${failures} failed`);
process.exit(failures === 0 ? 0 : 1);
SM_EOF_70

chmod +x packages/cli/bin/meter.js
node -e "const fs=require('fs'),p=require('path'),e=process.env;const w=d=>{for(const n of fs.readdirSync(d)){if(n==='node_modules'||n==='.git')continue;const f=p.join(d,n);if(fs.statSync(f).isDirectory())w(f);else if(/\.(md|yml|json|js|mjs)$|^LICENSE$/.test(n)||f.includes('.github')){const t=fs.readFileSync(f,'utf8');if(t.includes('__OWNER__')||t.includes('__HOLDER__')||t.includes('__EMAIL__'))fs.writeFileSync(f,t.replaceAll('__OWNER__',e.OWNER).replaceAll('__HOLDER__',e.HOLDER).replaceAll('__EMAIL__',e.EMAIL))}}};w('.')"
echo "Files written. Next: npm install && npm test"
