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
- uses: soroban-meter-labs/soroban-meter/packages/action@main
  with:
    scenarios: meter.scenarios.json
    baseline: meter.baseline.json
```

## Tests

`node --test packages/action/test` checks the shape of `action.yml`.
