# Module: core

Package `@soroban-meter/core` in `packages/core`. Pure functions, no dependencies, no I/O.

## Public API

| Export | Purpose |
| --- | --- |
| `parseSimulation(result)` | Turn the JSON-RPC `result` of `simulateTransaction` into a `Measurement`: `{ ok, error, cpuInsns, memBytes, readBytes, writeBytes, minResourceFee, latestLedger }`. The JSDoc typedef in `src/parse.js` gives each field's type and when it is `null`. |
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
