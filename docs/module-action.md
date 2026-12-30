# Module: action

`packages/action/action.yml` is a composite GitHub Action that runs `meter run`, and, when a baseline is given, `meter diff`, writing the Markdown diff to the job summary.

## Inputs

| Input | Required | Default | Notes |
| --- | --- | --- | --- |
| `scenarios` | yes | none | Path to the scenarios JSON file. |
| `baseline` | no | empty | Path to a baseline report. When set, the job fails on regressions. |
| `max-increase` | no | `5%` | Largest allowed increase per metric. |
| `rpc-url` | no | empty | Required for mainnet; testnet has a built-in default. |
| `capacity` | no | empty | Path to a [capacity file](capacity.md). When set, the job fails if `meter capacity` exits with a code other than 0, and the result is added to the job summary. |

The measured report is written to `meter-report.json` in the workspace.

## Minimal usage

```yaml
- uses: actions/checkout@v4
- uses: soroban-meter-labs/soroban-meter/packages/action@v0.1.0
  with:
    scenarios: meter.scenarios.json
    baseline: meter.baseline.json
```

Use a released version as shown, so that a later change cannot break your workflow. `@main` gives you the newest code.

## Checking capacity

```yaml
- uses: soroban-meter-labs/soroban-meter/packages/action@main
  with:
    scenarios: meter.scenarios.json
    capacity: meter.capacity.json
```

Each entry's `build` command runs on the runner, so it usually needs stellar-cli installed in an earlier step, and an identity it can build with. A capacity file is a list of commands: do not run one that comes from an untrusted pull request in a job that has secrets, for example on `pull_request_target`.

## Tests

`node --test packages/action/test` checks the shape of `action.yml`, that its actions are on the same major versions as the workflows, and that Dependabot watches the folder.

## Requirements

- The action runs `npm install` in its own checkout to link the workspace packages. This downloads nothing else because the project has no runtime dependencies, but the runner needs access to the npm registry configuration it normally has.
- The Action installs Node.js 22 with `actions/setup-node@v7`, the same major version the project's own workflows use.
- `permissions: contents: read` is enough. The action does not write to the repository or call the GitHub API.
- `rpc-url` is required for mainnet. Do not put an API key in a public workflow file; store the URL in a repository secret and pass it as `rpc-url: ${{ secrets.SOROBAN_RPC_URL }}`.

## Keeping the Action up to date

Dependabot checks the `uses:` lines of `packages/action/action.yml` every week, separately from the workflows in `.github/workflows`, and opens pull requests prefixed `chore(action)`. A test fails when an action is on an older major version in `action.yml` than in the workflows, so the two cannot drift apart unnoticed.
