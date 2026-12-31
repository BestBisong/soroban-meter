# Module: cli

Package `@soroban-meter/cli` in `packages/cli`. Provides the `meter` command.

```
meter build <spec.json> [--out meter.scenarios.json]
meter run <scenarios.json> [--out report.json] [--network testnet] [--rpc-url URL] [--leeway N] [--json]
meter show <report.json> [--markdown]
meter diff <base.json> <head.json> [--max-increase 5%] [--metrics cpuInsns,minResourceFee] [--markdown]
meter capacity <capacity.json> [--network testnet] [--rpc-url URL] [--json]
```

Full option and exit code reference: [configuration](configuration.md).

## Structure

| File | Role |
| --- | --- |
| `bin/meter.js` | Entry point; sets the exit code from `main()`. |
| `src/main.js` | `main(argv, io)`: dispatch and error to exit code mapping. Takes streams, `fetch` and `cwd` as arguments so it can be tested in-process. |
| `src/commands/run.js` | Simulate each scenario, write the report, print a table. Fails before simulating when the `--out` directory does not exist or `--out` is a directory. |
| `src/commands/show.js` | Print a report. |
| `src/commands/diff.js` | Compare two reports. |
| `src/commands/build.js` | Build each scenario's transaction with `stellar contract invoke --build-only` and write a scenarios file. |
| `src/commands/capacity.js` | Search for the largest input that fits; see [capacity testing](capacity.md). |
| `src/build-transaction.js` | Run a build command, without a shell, and read the transaction it prints. |
| `src/config.js` | Load and validate the scenarios file. |
| `src/io.js`, `src/errors.js` | `readJson` and `UsageError` (exit code 2). |

## Tests

`node --test packages/cli/test` runs the CLI with a fake `fetch` and the committed fixtures.

## Spec file for `meter build`

`meter build spec.json` runs `stellar contract invoke ... --build-only` once per entry and writes the transactions to a scenarios file (`--out`, default `meter.scenarios.json`). Run it again when a contract id changes.

```json
{
  "network": "testnet",
  "source": "alice",
  "scenarios": [
    { "name": "payout.small", "contract": "<CONTRACT_ID>", "function": "payout", "args": { "to": "<G_ADDRESS>", "amount": 10 } },
    { "name": "payout.admin", "contract": "<CONTRACT_ID>", "function": "set_admin", "source": "admin", "args": { "new_admin": "<G_ADDRESS>" } }
  ]
}
```

| Field | Required | Notes |
| --- | --- | --- |
| `network` | yes | A stellar-cli network name, passed as `--network` and copied to the scenarios file. |
| `source` | unless every entry has one | Identity or secret passed as `--source-account`. An entry's own `source` wins. |
| `command` | no | The program and its first arguments; default `["stellar"]`. |
| `scenarios[].name` | yes | Unique; becomes the scenario name. |
| `scenarios[].contract` | yes | Contract id, passed as `--id`. |
| `scenarios[].function` | yes | The function to call. |
| `scenarios[].args` | no | Argument names and values, passed after `--` as `--name value`. Strings are passed as they are, other values as JSON. |

stellar-cli is started with an argument list, never through a shell, so nothing in the spec is expanded. A missing program and a failing build both exit with code 2, and the scenarios file is only written when every entry was built. Tested with stellar-cli 30.0.1.
